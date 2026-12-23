require 'fileutils'
require 'json'
require_relative '../lib/arabic_utils'
require_relative '../lib/text_units'
require_relative '../lib/books'

# Generate a URL-safe slug for a word (use word directly as slug)
def word_to_slug(word)
  word
end

# Highlight occurrences of target_slug word within verse text HTML
# Wraps matching anchor tags (same root) with a highlight span; with target_form, only the words of
# that form (the word without prefixes/postfixes, e.g. أحكم under حكم) are highlighted
def highlight_word_in_verse(verse_html, target_slug, target_form = nil)
  verse_html.gsub(/<a href='([^']*)'>(.*?)<\/a>/) do
    href = $1
    original_word = $2
    cleaned = remove_arabic_diacritics(original_word)
    if cleaned == target_slug && (target_form.nil? || arabic_word_stem(original_word) == target_form)
      "<a href='#{href}'><span class=\"word-highlight\">#{original_word}</span></a>"
    else
      "<a href='#{href}'>#{original_word}</a>"
    end
  end
end


# The word forms of a root as filter links: "All" leads back to the root page and each form to the
# list of its own occurrences (/words/<root>/<form>/); the list being shown is marked active
# The form chips of a root: "All" and each form with its number of occurrences in the Quran and the books
# together. A chip leads to the form's page (/words/<root>/<form>/); from Nahj al-Balagha's list, to the form's
# Nahj al-Balagha lines on it (#nahj) when it occurs there. A form found only once has no page
# and leads to its line (single_paths: form => address of the line)
def word_forms_filter_html(root_slug, word_forms, total_occurrences, active_form, nahj_forms: nil, single_paths: {})
  if word_forms.length < 2
    only_form, only_form_count = word_forms.first
    return "<p class=\"word-forms\" lang=\"ar\"><span class=\"word-form active\">#{only_form} <small>#{only_form_count}</small></span></p>"
  end

  nahj_suffix = ->(form) { nahj_forms && form.nil? ? 'nahj/' : (nahj_forms&.include?(form) ? '#nahj' : '') }
  all_forms_link = "<a href=\"/words/#{root_slug}/#{nahj_suffix.call(nil)}\" class=\"word-form all#{' active' if active_form.nil?}\">All <small>#{total_occurrences}</small></a>"
  form_links = word_forms.map do |form, form_count|
    href = single_paths[form] || "/words/#{root_slug}/#{form}/#{nahj_suffix.call(form)}"
    "<a href=\"#{href}\" class=\"word-form#{' active' if form == active_form}\">#{form} <small>#{form_count}</small></a>"
  end
  "<p class=\"word-forms\" lang=\"ar\">#{([all_forms_link] + form_links).join(' ')}</p>"
end

OCCURRENCES_PER_PAGE = 20

# Tabs above a root's occurrences: the Quran and each book with its number of occurrences. The Quran and Nahj
# al-Balagha have lists of their own (/words/<root>/ and /words/<root>/nahj/); the hadith books show samples
# at the end of the root's first page (/words/<root>/#kafi).
def source_tabs_html(root_slug, quran_count, book_entry, active_key)
  tabs = [['quran', 'Quran', quran_count, "/words/#{root_slug}/"]]
  INDEX_BOOKS.each do |book|
    occurrences = book_entry && book_entry[book[:key]]
    # a full list (Nahj al-Balagha on a root's page) has a page of its own; samples are at the end of the page
    full_list = occurrences.is_a?(Array)
    count = full_list ? occurrences.length : occurrences&.dig(:count).to_i
    url = full_list ? "/words/#{root_slug}/#{book[:key]}/" : "/words/#{root_slug}/##{book[:key]}"
    tabs << [book[:key], book[:name], count, url]
  end
  links = tabs.map do |key, name, count, url|
    css_class = "source-tab#{' active' if key == active_key}"
    count.zero? ? "<span class=\"#{css_class} empty\">#{name} <small>0</small></span>" : "<a href=\"#{url}\" class=\"#{css_class}\">#{name} <small>#{count}</small></a>"
  end
  "<p class=\"source-tabs\">#{links.join(' ')}</p>"
end

# Words shown on each side of the root in a hadith sample; the caption links to the whole line
HADITH_SAMPLE_RADIUS = 10

# The samples of a root (or of one of its forms) in the books without a full list on the page, shown at the end
# of its first page
def hadith_samples_html(root_slug, book_entry, form = nil)
  return '' unless book_entry

  INDEX_BOOKS.map do |book|
    counts = book_entry[book[:key]]
    next '' unless counts.is_a?(Hash) # a full list has a page of its own

    items = counts[:samples].map do |sample|
      "  <li><span lang=\"ar\" dir=\"rtl\">#{html_word_window(highlight_word_in_verse(sample[:word_text], root_slug, form), HADITH_SAMPLE_RADIUS)}</span>\n    <a href=\"#{sample[:path]}\" class=\"surah-caption\">#{sample[:label]}</a>\n  </li>"
    end.join("\n")
    shown = counts[:samples].length
    note = counts[:count] > shown ? "The first #{shown} of #{counts[:count]} occurrences." : "#{counts[:count]} occurrence#{'s' if counts[:count] != 1}."
    "<h2 id=\"#{book[:key]}\">#{book[:name]}</h2>\n\n<p class=\"samples-note\">#{note}</p>\n\n<ul>\n#{items}\n</ul>"
  end.join("\n\n")
end

# Write occurrences as paginated word pages: page 1 at /words/<url_slug>/ (file _words/<url_slug>.md),
# later pages at /words/<url_slug>/page/N/ (file _words/<url_slug>/page/N/index.md).
# Each occurrence is { word_text:, path:, label: }, listed once per path; its words of highlight_slug are highlighted (only those of
# highlight_form, when given). first_page_footer is added at the end of page 1. A root without occurrences in
# this list still gets its page 1 (header and footer only). Returns the number of pages written.
def write_occurrence_pages(words_dir, url_slug, occurrences, title:, word:, root:, form:, header:, highlight_slug:,
                           highlight_form: nil, first_page_footer: '', heading: 'Occurrences', url_root: 'words',
                           in_sitemap: true)
  # a line (verse, sentence, chain) holding the word more than once is listed once, every occurrence highlighted
  # in it; the counts in the headers stay counts of words
  word_occurrence_count = occurrences.length
  occurrences = occurrences.uniq { |occurrence| occurrence[:path] }
  total_pages = [(occurrences.length.to_f / OCCURRENCES_PER_PAGE).ceil, 1].max

  (1..total_pages).each do |page_num|
    page_occurrences = occurrences.slice((page_num - 1) * OCCURRENCES_PER_PAGE, OCCURRENCES_PER_PAGE) || []

    occurrences_html = page_occurrences.empty? ? '' : "## #{heading}\n\n<ul>\n" + page_occurrences.map do |occ|
      highlighted_verse = highlight_slug ? highlight_word_in_verse(occ[:word_text], highlight_slug, highlight_form) : occ[:word_text]
      "  <li>#{highlighted_verse}\n    <a href=\"#{occ[:path]}\" class=\"surah-caption\">#{occ[:label]}</a>\n  </li>"
    end.join("\n") + "\n</ul>"

    # Build pagination HTML
    pagination_html = if total_pages > 1
      prev_url = page_num > 1 ? (page_num == 2 ? "/#{url_root}/#{url_slug}/" : "/#{url_root}/#{url_slug}/page/#{page_num - 1}/") : nil
      next_url = page_num < total_pages ? "/#{url_root}/#{url_slug}/page/#{page_num + 1}/" : nil
      prev_link = prev_url ? "<a href=\"#{prev_url}\" class=\"page-link prev\">← Previous</a>" : '<span class="page-link disabled">← Previous</span>'
      next_link = next_url ? "<a href=\"#{next_url}\" class=\"page-link next\">Next →</a>" : '<span class="page-link disabled">Next →</span>'
      "<div class=\"pagination\">#{prev_link}<span class=\"page-info\">Page #{page_num} of #{total_pages}</span>#{next_link}</div>"
    else
      ''
    end

    permalink = page_num == 1 ? "/#{url_root}/#{url_slug}/" : "/#{url_root}/#{url_slug}/page/#{page_num}/"

    markdown = <<~MARKDOWN
      ---
      title: "#{title.gsub('"', '\\"')}"
      word: "#{word.gsub('"', '\\"')}"
      root: "#{root.gsub('"', '\\"')}"
      form: "#{form.gsub('"', '\\"')}"
      occurrences: #{word_occurrence_count}
      layout: word
      permalink: #{permalink}
      pagination_html: "#{pagination_html.gsub('"', '\\"')}"
      sitemap: #{in_sitemap && page_num == 1}
      ---

      #{header}

      #{pagination_html}

      #{occurrences_html}

      #{pagination_html}

      #{page_num == 1 ? first_page_footer : ''}
    MARKDOWN

    file_path = if page_num == 1
      File.join(words_dir, "#{url_slug}.md")
    else
      File.join(words_dir, url_slug, 'page', page_num.to_s, 'index.md')
    end
    FileUtils.mkdir_p(File.dirname(file_path))
    File.write(file_path, markdown, encoding: 'utf-8')
  end

  total_pages
end

# Surah data: [name, number of lines in quran-uthmani.txt] (the Bismillah opening a surah has no line of its own
# there, except in Al-Fatihah; it is numbered as verse 1 by number_surah_verses)
surah_data = [
  ["Al-Fatihah", 7], ["Al-Baqarah", 286], ["Aal-E-Imran", 200], ["An-Nisa", 176], ["Al-Ma'idah", 120],
  ["Al-An'am", 165], ["Al-A'raf", 206], ["Al-Anfal", 75], ["At-Tawbah", 129], ["Yunus", 109],
  ["Hud", 123], ["Yusuf", 111], ["Ar-Ra'd", 43], ["Ibrahim", 52], ["Al-Hijr", 99],
  ["An-Nahl", 128], ["Al-Isra", 111], ["Al-Kahf", 110], ["Maryam", 98], ["Ta-Ha", 135],
  ["Al-Anbiya", 112], ["Al-Hajj", 78], ["Al-Mu'minun", 118], ["An-Nur", 64], ["Al-Furqan", 77],
  ["Ash-Shu'ara", 227], ["An-Naml", 93], ["Al-Qasas", 88], ["Al-Ankabut", 69], ["Ar-Rum", 60],
  ["Luqman", 34], ["As-Sajdah", 30], ["Al-Ahzab", 73], ["Saba", 54], ["Fatir", 45],
  ["Ya-Sin", 83], ["As-Saffat", 182], ["Sad", 88], ["Az-Zumar", 75], ["Ghafir", 85],
  ["Fussilat", 54], ["Ash-Shura", 53], ["Az-Zukhruf", 89], ["Ad-Dukhan", 59], ["Al-Jathiyah", 37],
  ["Al-Ahqaf", 35], ["Muhammad", 38], ["Al-Fath", 29], ["Al-Hujurat", 18], ["Qaf", 45],
  ["Adh-Dhariyat", 60], ["At-Tur", 49], ["An-Najm", 62], ["Al-Qamar", 55], ["Ar-Rahman", 78],
  ["Al-Waqi'ah", 96], ["Al-Hadid", 29], ["Al-Mujadila", 22], ["Al-Hashr", 24], ["Al-Mumtahanah", 13],
  ["As-Saff", 14], ["Al-Jumu'ah", 11], ["Al-Munafiqun", 11], ["At-Taghabun", 18], ["At-Talaq", 12],
  ["At-Tahrim", 12], ["Al-Mulk", 30], ["Al-Qalam", 52], ["Al-Haqqah", 52], ["Al-Ma'arij", 44],
  ["Nuh", 28], ["Al-Jinn", 28], ["Al-Muzzammil", 20], ["Al-Muddaththir", 56], ["Al-Qiyamah", 40],
  ["Al-Insan", 31], ["Al-Mursalat", 50], ["An-Naba", 40], ["An-Nazi'at", 46], ["Abasa", 42],
  ["At-Takwir", 29], ["Al-Infitar", 19], ["Al-Mutafficin", 36], ["Al-Inshiqaq", 25], ["Al-Buruj", 22],
  ["At-Tariq", 17], ["Al-A'la", 19], ["Al-Ghashiyah", 26], ["Al-Fajr", 30], ["Al-Balad", 20],
  ["Ash-Shams", 15], ["Al-Layl", 21], ["Ad-Dhuha", 11], ["Ash-Sharh", 8], ["At-Tin", 8],
  ["Al-Alaq", 19], ["Al-Qadr", 5], ["Al-Bayyinah", 8], ["Az-Zalzalah", 8], ["Al-Adiyat", 11],
  ["Al-Qari'ah", 11], ["At-Takathur", 8], ["Al-Asr", 3], ["Al-Humazah", 9], ["Al-Fil", 5],
  ["Quraysh", 4], ["Al-Ma'un", 7], ["Al-Kawthar", 3], ["Al-Kafirun", 6], ["An-Nasr", 3],
  ["Al-Masad", 5], ["Al-Ikhlas", 4], ["Al-Falaq", 5], ["An-Nas", 6]
]

# Ensure verses directory exists; remove the verses of earlier runs
verses_dir = "_verses"
FileUtils.mkdir_p(verses_dir)
FileUtils.rm_f(Dir.glob(File.join(verses_dir, 'verse-*.md')))

# Read the Quran file
quran_file = "quran-uthmani.txt"
content = File.read(quran_file, encoding: 'utf-8')
lines = content.split("\n").map(&:strip).reject(&:empty?)
expected_line_count = surah_data.sum { |_, line_count| line_count }
abort "Expected #{expected_line_count} lines in #{quran_file}, found #{lines.length}" unless lines.length == expected_line_count

surahs = number_surah_verses(surah_data, lines)
total_verses = surahs.last[:end_verse]
puts "Processing #{total_verses} verses..."

# Surah numbering for the pages that look up verses (home page search, random verse)
data_dir = File.join(__dir__, '..', '_data')
FileUtils.mkdir_p(data_dir)
surah_numbering = surahs.map do |surah|
  { number: surah[:number], name: surah[:name], startVerse: surah[:start_verse], endVerse: surah[:end_verse], verseCount: surah[:verse_count] }
end
File.write(File.join(data_dir, 'surahs.json'), JSON.pretty_generate(surah_numbering), encoding: 'utf-8')

word_index = {}
name_index = NameIndex.new
created = 0

numbered_verses = surahs.flat_map do |surah|
  surah[:verses].each_with_index.map { |verse_text, verse_index| [surah, verse_index + 1, verse_text] }
end
numbered_verses.each do |surah, verse_in_surah, verse_text|
  verse_number = surah[:start_verse] + verse_in_surah - 1
  previous_surah = surah[:number] > 1 ? surahs[surah[:number] - 2] : nil

  # Calculate next surah start verse
  next_surah_start = surah[:number] < surahs.length ? surahs[surah[:number]][:start_verse] : nil

  # Escape special characters for YAML
  escaped_text = verse_text.gsub('"', '\\"').gsub("\n", ' ')


  words = verse_text.split(' ')

  # Build word links first (needed for both verse page and word index);
  # remove_arabic_diacritics strips prefixes/postfixes and gives the word's root, so pages are per root
  # names of several words (رَسُولُ ٱللَّهِ، بَنِیۤ إِسۡرَ ٰ⁠ۤءِیلَ) link to their own page and are not counted under roots
  name_matches = find_name_matches(words)
  verse_names = []
  word_links = []
  word_position = 0
  while word_position < words.length
    if (name_match = name_matches[word_position])
      name_length, name = name_match
      phrase = words[word_position, name_length].join(' ')
      word_links << [nil, "<a href='#{name_url(name)}'>#{phrase}</a>", phrase]
      verse_names << name
      word_position += name_length
      next
    end
    original_word = words[word_position]
    word_position += 1
    word = remove_arabic_diacritics(original_word)
    next if word.strip.empty?
    url = "/words/#{word_to_slug(word)}/"
    word_links << [word, "<a href='#{url}'>#{original_word}</a>", original_word]
  end

  # a verse with pause marks (ۚ ۗ ۘ) is shown in lines, one under the other (split_verse_lines)
  verse_lines = split_verse_lines(word_links.map { |_, link, _| link })
  word_text = if verse_lines.length > 1
    verse_lines.map { |line_links| "<span class='text-line'>#{line_links.join(' ')}</span>" }.join(' ')
  else
    word_links.map { |_, link, _| link }.join(' ')
  end

  verse_names.uniq.each do |name|
    name_index.add(name, word_text, "/surah/#{surah[:number]}/#{verse_in_surah}/", "#{surah[:name]} #{surah[:number]}:#{verse_in_surah}", 'quran')
  end

  # Collect all words for index
  word_links.each do |cleaned_word, _link, original_word|
    next if cleaned_word.nil? # a name

    word_index[cleaned_word] ||= []
    word_index[cleaned_word] << {
      original_word: original_word,
      stem: arabic_word_stem(original_word),
      verse_number: verse_number,
      escaped_text: escaped_text,
      word_text: word_text,
      verse_in_surah: verse_in_surah,
      surah_number: surah[:number],
      surah_name: surah[:name],
      path: "/surah/#{surah[:number]}/#{verse_in_surah}/",
      label: "#{surah[:name]} #{surah[:number]}:#{verse_in_surah}"
    }
  end

  # Create markdown file with frontmatter
  slug = "verse-#{verse_number.to_s.rjust(4, '0')}"
  markdown = <<~MARKDOWN
    ---
    title: "Surah #{surah[:name]} - Verse #{verse_in_surah}"
    verseNumber: #{verse_number}
    surahNumber: #{surah[:number]}
    surahName: "#{surah[:name]}"
    verseInSurah: #{verse_in_surah}
    surahStartVerse: #{surah[:start_verse]}
    surahEndVerse: #{surah[:end_verse]}
    surahVerseCount: #{surah[:verse_count]}
    nextSurahStart: #{next_surah_start || 'null'}
    previousSurahVerseCount: #{previous_surah ? previous_surah[:verse_count] : 'null'}
    verseText: "#{escaped_text}"
    word_text: "#{word_text}"
    layout: verse
    permalink: /surah/#{surah[:number]}/#{verse_in_surah}/
    ---

    #{word_text}
  MARKDOWN

  file_path = File.join(verses_dir, "#{slug}.md")
  File.write(file_path, markdown, encoding: 'utf-8')
  created += 1

  puts "Verse #{verse_number}: #{words.length} words"
end

puts "Generated #{created} verse files in #{verses_dir}"


# Roots are not merged any more with a form without ال: the analysis already strips the article, and the old
# merge sent الذی into ذی while the verses still linked to /words/الذی/, a page that was then missing.

# Nahj al-Balagha, al-Kafi and al-Faqih: their pages, and the occurrences of their words for the root pages
puts "\nGenerating book pages..."
book_word_index, book_page_count = generate_books(name_index)
book_roots = book_word_index.roots

# Save word index to JSON file
word_index_path = File.join(__dir__, '..', '_data', 'words.json')
FileUtils.mkdir_p(File.dirname(word_index_path))
File.write(word_index_path, JSON.pretty_generate(word_index), encoding: 'utf-8')

# Create word pages
words_dir = File.join(__dir__, '..', '_words')
FileUtils.mkdir_p(words_dir)
# remove pages left by earlier runs, so a word no longer in the index (e.g. بأحكم, now under حكم) disappears
FileUtils.rm_rf(Dir.glob(File.join(words_dir, '*')))

puts "\nGenerating word pages..."
word_count = 0
form_list_count = 0

nahj_list_count = 0
# every root of the Quran or of a book has a page; the Quran's occurrences come first
all_roots = (word_index.keys + book_roots.keys).uniq
all_roots.each do |word|
  occurrences = word_index[word] || []
  book_entry = book_roots.key?(word) ? book_roots[word] : nil
  slug = word_to_slug(word)
  total_occurrences = occurrences.length
  original_word = occurrences.first ? occurrences.first[:original_word] : book_entry[:first_word]
  # a root page (ح ك م) lists the word forms built on the root; particles keep their own page
  root_page = analyze_arabic_word(original_word)[:kind] == :root
  page_heading = root_page ? word.scan(/\p{L}\p{M}*/).join(' ') : word # a shadda stays on its letter: أ مّ
  page_title = "#{root_page ? 'Root' : 'Word'}: #{page_heading}"
  # the forms of the root in the Quran and the books together, most frequent first
  quran_form_counts = occurrences.map { |occurrence| occurrence[:stem] }.tally
  all_form_counts = quran_form_counts.merge(book_form_counts(book_entry)) { |_, quran_count, book_count| quran_count + book_count }
  word_forms = all_form_counts.sort_by { |stem, count| [-count, stem] }
  all_count = all_form_counts.values.sum
  nahj_occurrences = book_entry && book_entry['nahj']
  nahj_forms = nahj_occurrences ? nahj_occurrences.map { |occurrence| occurrence[:stem] }.uniq : []
  # a form found once in all the books leads straight to its line
  single_paths = {}
  word_forms.each do |form, form_count|
    next unless form_count == 1

    quran_occurrence = occurrences.find { |occurrence| occurrence[:stem] == form }
    single_paths[form] = if quran_occurrence then quran_occurrence[:path]
                         else
                           form_entry = book_entry_for_form(book_entry, form)
                           INDEX_BOOKS.filter_map { |book| form_entry[book[:key]]&.dig(:samples, 0, :path) }.first
                         end
  end
  single_paths.compact!
  kind_name = root_page ? 'root' : 'word'

  quran_sentence = if total_occurrences.zero?
    "This #{kind_name} does not appear in the Quran."
  else
    "This #{kind_name} appears **#{total_occurrences} time#{'s' if total_occurrences != 1}** in the Quran."
  end
  root_header = <<~MARKDOWN
    # #{page_heading}

    #{source_tabs_html(slug, total_occurrences, book_entry, 'quran')}

    #{root_page && word_forms.any? ? word_forms_filter_html(slug, word_forms, all_count, nil, single_paths: single_paths) : ''}

    #{quran_sentence}
  MARKDOWN
  write_occurrence_pages(words_dir, slug, occurrences,
                         title: page_title, word: word, root: root_page ? word : '', form: '',
                         header: root_header, highlight_slug: word,
                         first_page_footer: hadith_samples_html(slug, book_entry), heading: 'In the Quran')

  # every occurrence in Nahj al-Balagha, on its own list
  if nahj_occurrences
    nahj_header = <<~MARKDOWN
      # #{page_heading}

      #{source_tabs_html(slug, total_occurrences, book_entry, 'nahj')}

      #{root_page && word_forms.length > 1 ? word_forms_filter_html(slug, word_forms, all_count, nil, nahj_forms: nahj_forms, single_paths: single_paths) : ''}

      This #{kind_name} appears **#{nahj_occurrences.length} time#{'s' if nahj_occurrences.length != 1}** in Nahj al-Balagha.
    MARKDOWN
    write_occurrence_pages(words_dir, "#{slug}/nahj", nahj_occurrences,
                           title: "#{page_title} · Nahj al-Balagha", word: word, root: root_page ? word : '', form: '',
                           header: nahj_header, highlight_slug: word, heading: 'In Nahj al-Balagha')
    nahj_list_count += 1
  end

  # clicking a form filters the root's occurrences in the Quran and in the books: each form gets its own page at
  # /words/<root>/<form>/ with its Quran verses, then its first lines in Nahj al-Balagha, al-Kafi and al-Faqih.
  # These filtered views stay out of the sitemap, which keeps the root pages.
  if root_page && word_forms.length > 1
    quran_by_form = occurrences.group_by { |occurrence| occurrence[:stem] }
    word_forms.each do |form, _form_count|
      next if single_paths[form] # found once: its chip leads to the line itself

      form_quran = quran_by_form.fetch(form, [])
      form_book_entry = book_entry_for_form(book_entry, form)
      form_slug = "#{slug}/#{form}"
      form_sentence = ->(count, place) { "The form <strong><bdi lang=\"ar\" class=\"word-form-name\">#{form}</bdi></strong> #{count.zero? ? 'does not appear' : "appears **#{count} time#{'s' if count != 1}**"} in #{place}." }
      form_header = <<~MARKDOWN
        # #{page_heading}

        #{source_tabs_html(form_slug, form_quran.length, form_book_entry, 'quran')}

        #{word_forms_filter_html(slug, word_forms, all_count, form, single_paths: single_paths)}

        #{form_sentence.call(form_quran.length, 'the Quran')}
      MARKDOWN

      write_occurrence_pages(words_dir, form_slug, form_quran,
                             title: "#{page_title} · #{form}", word: word, root: word, form: form,
                             header: form_header, highlight_slug: word, highlight_form: form, heading: 'In the Quran',
                             first_page_footer: hadith_samples_html(slug, form_book_entry, form), in_sitemap: false)
      form_list_count += 1
    end
  end

  word_count += 1
end

puts "Generated #{word_count} word pages, #{form_list_count} word-form lists and #{nahj_list_count} Nahj al-Balagha lists in #{words_dir}"

# Names of several words (أمير المؤمنين، أبو عبد الله …) and the narrators of the chains of narrators: every
# occurrence on their own page, /names/<name>/; the names at /names/, the narrators at /narrators/
puts "\nGenerating name and narrator pages..."
# narrators found in fewer chains stay out of the sitemap, which must keep under 50,000 addresses; they are
# still linked from /narrators/ and from every hadith they are in
NARRATOR_SITEMAP_MIN_CHAINS = 3
NAME_BOOK_LABELS = { 'quran' => 'Quran', 'nahj' => 'Nahj al-Balagha', 'kafi' => 'Al-Kafi', 'faqih' => 'Al-Faqih' }.freeze
names_dir = File.join(words_dir, 'names')
named = name_index.names.sort_by { |name, occurrences| [-occurrences.length, name] }
named.each do |name, occurrences|
  counts = occurrences.map { |occurrence| occurrence[:book] }.tally
  counts_html = NAME_BOOK_LABELS.map do |book, label|
    count = counts.fetch(book, 0)
    "<span class=\"source-tab#{' empty' if count.zero?}\">#{label} <small>#{count}</small></span>"
  end.join(' ')
  chain_count = occurrences.count { |occurrence| occurrence[:chain] }
  text_count = occurrences.length - chain_count
  times = ->(count) { "#{count} time#{'s' if count != 1}" }
  summary = if text_count.zero?
    "This narrator appears in **#{chain_count} chain#{'s' if chain_count != 1} of narrators** of al-Kafi and al-Faqih. <a class=\"ui-link\" href=\"/narrators/\">All narrators</a>"
  elsif chain_count.zero?
    "This name appears **#{times.call(text_count)}**. Its words are not counted under their roots. <a class=\"ui-link\" href=\"/names/\">All names</a>"
  else
    "This name appears **#{times.call(text_count)}** in the texts and in **#{chain_count} chain#{'s' if chain_count != 1} of narrators**. Its words are not counted under their roots. <a class=\"ui-link\" href=\"/names/\">All names</a> · <a class=\"ui-link\" href=\"/narrators/\">All narrators</a>"
  end
  name_header = <<~MARKDOWN
    # #{name}

    <p class="source-tabs">#{counts_html}</p>

    #{summary}
  MARKDOWN
  highlighted = occurrences.map { |occurrence| occurrence.merge(word_text: highlight_name_in_html(occurrence[:word_text], name)) }
  write_occurrence_pages(names_dir, name_slug(name), highlighted,
                         title: "#{text_count.zero? ? 'Narrator' : 'Name'}: #{name}", word: name, root: '', form: '', header: name_header,
                         highlight_slug: nil, heading: 'Occurrences', url_root: 'names',
                         in_sitemap: text_count.positive? || chain_count >= NARRATOR_SITEMAP_MIN_CHAINS)
end

# names found in the texts (not only in chains of narrators), as cards
text_names = named.select { |_, occurrences| occurrences.any? { |occurrence| !occurrence[:chain] } }
name_cards = text_names.map do |name, occurrences|
  <<~HTML
    <div class="word-card">
      <a href="#{name_url(name)}">
        <div class="word-arabic">#{name}</div>
        <div class="word-count">#{occurrences.length} occurrence#{'s' if occurrences.length != 1}</div>
      </a>
    </div>
  HTML
end.join("\n")
File.write(File.join(names_dir, 'index.md'), <<~MARKDOWN, encoding: 'utf-8')
  ---
  title: "Names"
  description: "Names and titles of several words in the Quran, Nahj al-Balagha, al-Kafi and al-Faqih, each with all its occurrences."
  layout: default
  permalink: /names/
  ---

  <div class="letter-page">

  <div class="letter-header">
    <a href="/words/" class="back-link">← Word Index</a>
    <h1>Names</h1>
    <p class="letter-info">#{text_names.length} names and titles of several words, most frequent first. Their words link to these pages instead of their roots. The narrators of the chains of narrators are listed under <a href="/narrators/">Narrators</a>.</p>
  </div>

  <div class="word-grid">

  #{name_cards}
  </div>

  </div>
MARKDOWN

# everyone named in a chain of narrators, most frequent first, as a compact list (thousands of names)
narrators = named.filter_map do |name, occurrences|
  chain_count = occurrences.count { |occurrence| occurrence[:chain] }
  [name, chain_count] if chain_count.positive?
end.sort_by { |name, chain_count| [-chain_count, name] }
# the narrators index works like the word index: a card per first letter, then each letter's narrators in
# alphabetical order, NARRATORS_PER_PAGE to a page; the most frequent narrators are shown under the letters
NARRATORS_PER_PAGE = 96
NARRATORS_MOST_FREQUENT = 24
narrator_card_html = lambda do |name, chain_count|
  <<~HTML
    <div class="word-card">
      <a href="#{name_url(name)}">
        <div class="word-arabic">#{name}</div>
        <div class="word-count">#{chain_count} chain#{'s' if chain_count != 1}</div>
      </a>
    </div>
  HTML
end
narrator_letter_groups = narrators.group_by { |name, _| name[0] }.sort.to_h
narrator_letter_cards = narrator_letter_groups.map do |letter, letter_narrators|
  <<~HTML
    <div class="alphabet-card">
      <a href="/narrators/#{letter.ord}/">
        <div class="alphabet-letter">#{letter}</div>
        <div class="alphabet-count">#{letter_narrators.length} narrator#{'s' if letter_narrators.length != 1}</div>
      </a>
    </div>
  HTML
end.join("\n")
most_frequent_cards = narrators.first(NARRATORS_MOST_FREQUENT).map { |name, chain_count| narrator_card_html.call(name, chain_count) }.join("\n")
File.write(File.join(names_dir, 'narrators.md'), <<~MARKDOWN, encoding: 'utf-8')
  ---
  title: "Narrators"
  description: "The #{narrators.length} narrators named in the chains of narrators of al-Kafi and Man La Yahduruhu al-Faqih by letter, each with every chain they appear in."
  layout: default
  permalink: /narrators/
  ---

  <div class="alphabet-index">

  <h1>Narrators</h1>

  <p>Browse the #{narrators.length} narrators named in the chains of narrators of al-Kafi and al-Faqih by letter. Every spelling and case of a name joins one page (<bdi lang="ar">أبو / أبي / أبا، ابن / بن</bdi>). Someone named only by a relation (<bdi lang="ar">أبيه، عن رجل، عدة من أصحابنا</bdi>) has no page. Names and titles in the texts are under <a href="/names/">Names</a>, roots under <a href="/words/">Words</a>.</p>

  <div class="alphabet-grid">

  #{narrator_letter_cards}
  </div>

  <h2>Most frequent</h2>

  <div class="word-grid narrator-grid">

  #{most_frequent_cards}
  </div>

  </div>
MARKDOWN

narrator_letters_dir = File.join(names_dir, 'narrator-letters')
FileUtils.rm_rf(narrator_letters_dir)
FileUtils.mkdir_p(narrator_letters_dir)
narrator_letter_page_count = 0
narrator_letter_groups.each do |letter, letter_narrators|
  letter_url = "/narrators/#{letter.ord}/"
  page_url = ->(page_number) { page_number == 1 ? letter_url : "#{letter_url}page/#{page_number}/" }
  sorted_narrators = letter_narrators.sort_by { |name, _| name }
  total_pages = (sorted_narrators.length.to_f / NARRATORS_PER_PAGE).ceil
  sorted_narrators.each_slice(NARRATORS_PER_PAGE).with_index(1) do |page_narrators, page_number|
    previous_link = page_number > 1 ? "<a href=\"#{page_url.call(page_number - 1)}\" class=\"page-link prev\">← Previous</a>" : '<span class="page-link disabled">← Previous</span>'
    next_link = page_number < total_pages ? "<a href=\"#{page_url.call(page_number + 1)}\" class=\"page-link next\">Next →</a>" : '<span class="page-link disabled">Next →</span>'
    pagination_html = "<div class=\"pagination\">#{previous_link}<span class=\"page-info\">Page #{page_number} of #{total_pages}</span>#{next_link}</div>"
    cards = page_narrators.map { |name, chain_count| narrator_card_html.call(name, chain_count) }.join("\n")
    File.write(File.join(narrator_letters_dir, "#{letter.ord}-#{page_number}.md"), <<~MARKDOWN, encoding: 'utf-8')
      ---
      title: "Narrators Starting with #{letter}#{" - Page #{page_number}" if page_number > 1}"
      description: "Narrators of the chains of narrators of al-Kafi and al-Faqih whose names start with #{letter}."
      layout: default
      permalink: #{page_url.call(page_number)}
      ---

      <div class="letter-page">

      <div class="letter-header">
        <a href="/narrators/" class="back-link">← Narrators</a>
        <h1>#{letter}</h1>
        <p class="letter-info">#{sorted_narrators.length} narrator#{'s' if sorted_narrators.length != 1} whose names start with this letter, with the number of chains each appears in</p>
      </div>

      #{pagination_html}

      <div class="word-grid narrator-grid">

      #{cards}
      </div>

      #{pagination_html}

      </div>
    MARKDOWN
    narrator_letter_page_count += 1
  end
end
puts "Generated #{named.length} name and narrator pages in #{names_dir} (#{narrators.length} narrators, #{narrator_letter_page_count} narrator letter pages)"

# Create alphabet index
puts "\nGenerating alphabet index..."

# Group words by first letter
alphabet_groups = {}
all_roots.sort.each do |word|
  first_letter = word[0]
  alphabet_groups[first_letter] ||= []
  alphabet_groups[first_letter] << word
end

# Create main index page (just alphabet)
index_content = <<~MARKDOWN
  ---
  title: "Word Index"
  layout: default
  permalink: /words/
  ---

  <div class="alphabet-index">

  # Word Index

  Browse all #{word_count} roots and particles of the Quran, Nahj al-Balagha, al-Kafi and al-Faqih by letter. Names of several words (أمير المؤمنين، أبو عبد الله …) have their own pages: [Names](/names/), and so does every narrator of the chains of narrators of al-Kafi and al-Faqih: [Narrators](/narrators/).

  <div class="alphabet-grid">

MARKDOWN

# Add alphabet cards
alphabet_groups.keys.sort.each do |letter|
  letter_code = letter.ord
  word_count_for_letter = alphabet_groups[letter].length
  index_content += <<~HTML
    <div class="alphabet-card">
      <a href="/words/#{letter_code}/">
        <div class="alphabet-letter">#{letter}</div>
        <div class="alphabet-count">#{word_count_for_letter} root#{'s' if word_count_for_letter != 1}</div>
      </a>
    </div>

  HTML
end

index_content += "</div>\n\n</div>\n"

index_path = File.join(__dir__, '..', 'words.html')
File.write(index_path, index_content, encoding: 'utf-8')

puts "Generated main word index at #{index_path}"

# Create paginated letter pages
puts "Generating letter pages..."
words_letter_dir = File.join(__dir__, '..', 'words')
FileUtils.mkdir_p(words_letter_dir)
# remove letter pages left by earlier runs (one folder per letter code)
Dir.glob(File.join(words_letter_dir, '*')).each do |letter_page_dir|
  FileUtils.rm_rf(letter_page_dir) if File.basename(letter_page_dir).match?(/\A\d+\z/)
end

per_page = 24*4
letter_pages_created = 0

alphabet_groups.keys.sort.each do |letter|
  letter_code = letter.ord
  letter_dir = File.join(words_letter_dir, letter_code.to_s)
  FileUtils.mkdir_p(letter_dir)

  words_for_letter = alphabet_groups[letter].sort
  total_words = words_for_letter.length
  total_pages = (total_words.to_f / per_page).ceil

  # Create pages for this letter
  (1..total_pages).each do |page_num|
    start_idx = (page_num - 1) * per_page
    end_idx = [start_idx + per_page - 1, total_words - 1].min
    page_words = words_for_letter[start_idx..end_idx]

    # Build the word grid
    words_html = ""
    page_words.each do |word|
      slug = word_to_slug(word)
      occurrences_count = word_index.key?(word) ? word_index[word].length : 0
      book_entry = book_roots.key?(word) ? book_roots[word] : nil
      other_count = book_entry ? book_entry['nahj'].to_a.length + book_entry['kafi']&.dig(:count).to_i + book_entry['faqih']&.dig(:count).to_i : 0
      other_count_html = other_count.positive? ? "<div class=\"word-count other\">+#{other_count} in other books</div>" : ''
      words_html += <<~HTML
        <div class="word-card">
          <a href="/words/#{slug}/">
            <div class="word-arabic">#{word}</div>
            <div class="word-count">#{occurrences_count} in the Quran</div>
            #{other_count_html}
          </a>
        </div>

      HTML
    end

    # Build pagination
    pagination_html = '<div class="pagination">'

    if page_num > 1
      prev_page = page_num - 1
      prev_url = prev_page == 1 ? "/words/#{letter_code}/" : "/words/#{letter_code}/page/#{prev_page}/"
      pagination_html += "<a href=\"#{prev_url}\" class=\"page-link prev\">← Previous</a>"
    else
      pagination_html += '<span class="page-link disabled">← Previous</span>'
    end

    pagination_html += "<span class=\"page-info\">Page #{page_num} of #{total_pages}</span>"

    if page_num < total_pages
      next_url = "/words/#{letter_code}/page/#{page_num + 1}/"
      pagination_html += "<a href=\"#{next_url}\" class=\"page-link next\">Next →</a>"
    else
      pagination_html += '<span class="page-link disabled">Next →</span>'
    end

    pagination_html += '</div>'

    # Create page content
    page_content = <<~MARKDOWN
      ---
      title: "Words Starting with #{letter}"
      layout: default
      permalink: #{page_num == 1 ? "/words/#{letter_code}/" : "/words/#{letter_code}/page/#{page_num}/"}
      ---

      <div class="letter-page">

      <div class="letter-header">
        <a href="/words/" class="back-link">← Back to Alphabet</a>
        <h1>#{letter}</h1>
        <p class="letter-info">#{total_words} root#{'s' if total_words != 1} and particles starting with this letter</p>
      </div>

      #{pagination_html}

      <div class="word-grid">

      #{words_html}
      </div>

      #{pagination_html}

      </div>
    MARKDOWN

    # Write the file
    if page_num == 1
      file_path = File.join(letter_dir, 'index.html')
    else
      page_dir = File.join(letter_dir, 'page', page_num.to_s)
      FileUtils.mkdir_p(page_dir)
      file_path = File.join(page_dir, 'index.html')
    end

    File.write(file_path, page_content, encoding: 'utf-8')
    letter_pages_created += 1
  end
end

puts "Generated #{letter_pages_created} letter pages"
puts "\nDone! Summary:"
puts "  - #{created} verse pages"
puts "  - #{book_page_count} book pages (Nahj al-Balagha, al-Kafi, al-Faqih)"
puts "  - #{word_count} unique word pages (#{form_list_count} word-form lists, #{nahj_list_count} Nahj al-Balagha lists)"
puts "  - #{alphabet_groups.keys.length} alphabet letters"
puts "  - #{letter_pages_created} paginated letter pages (24 words per page)"
