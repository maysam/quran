# Pages of the books shown beside the Quran (Nahj al-Balagha, al-Kafi, Man La Yahduruhu al-Faqih) and the
# occurrences of their words for the root index.
#
# The texts come from sources/*.json.gz (see scripts/fetch-sources.rb). Pages are written to _books/, a Jekyll
# collection; every page sets its own permalink.
#
#   Nahj al-Balagha   /nahj/                              contents
#                     /nahj/<sermon|letter|saying>/<n>/      a whole sermon, letter or saying, its sentences listed
#                     /nahj/<sermon|letter|saying>/<n>/<m>/  one sentence, its words linked to their roots
#   al-Kafi           /kafi/ and /kafi/<volume>/          contents
#                     /kafi/<volume>/<id>/                one hadith: chain of narrators, then its lines
#   al-Faqih          /faqih/… as al-Kafi

require 'cgi'
require 'fileutils'
require 'json'
require 'yaml'
require 'zlib'
require_relative 'arabic_utils'
require_relative 'text_units'
require_relative 'names'
require_relative 'narrators'
require_relative 'source_repairs'

BOOKS_DIR = File.join(__dir__, '..', '_books')
SOURCES_DIR = File.join(__dir__, '..', 'sources')

# Occurrences of a root shown on its page for each hadith book (the full lists would not fit the site)
HADITH_SAMPLES_PER_ROOT = 20
# Lines of each book shown on the page of a form of a root (fewer than on the root's page, for the size of the
# site: there are some 17,000 form pages)
BOOK_SAMPLES_PER_FORM = 5

NAHJ_KINDS = [
  { key: 'sermons', slug: 'sermon', label: 'Sermon', plural: 'Sermons', arabic: 'الخطب' },
  { key: 'letters', slug: 'letter', label: 'Letter', plural: 'Letters', arabic: 'الرسائل' },
  { key: 'sayings', slug: 'saying', label: 'Saying', plural: 'Sayings', arabic: 'الحكم' }
].freeze

HADITH_BOOKS = [
  { key: 'kafi', file: 'kafi.json.gz', name: 'Al-Kafi', full_name: 'Al-Kafi', arabic: 'الكافي',
    author: 'Shaykh Muhammad ibn Ya‘qub al-Kulayni (d. 329 AH)' },
  { key: 'faqih', file: 'faqih.json.gz', name: 'Al-Faqih', full_name: 'Man La Yahduruhu al-Faqih', arabic: 'من لا يحضره الفقيه',
    author: 'Shaykh Muhammad ibn ‘Ali al-Saduq (d. 381 AH)' }
].freeze

# The books of the root index besides the Quran, in the order of their tabs on a root page
INDEX_BOOKS = [
  { key: 'nahj', name: 'Nahj al-Balagha', full_list: true },
  { key: 'kafi', name: 'Al-Kafi', full_list: false },
  { key: 'faqih', name: 'Al-Faqih', full_list: false }
].freeze

# A downloaded text; the hadiths of al-Kafi and al-Faqih come with the repairs of lib/source_repairs.rb applied
def load_source(file_name)
  data = JSON.parse(Zlib::GzipReader.open(File.join(SOURCES_DIR, file_name), &:read))
  book_key = File.basename(file_name, '.json.gz')
  data['volumes']&.each do |volume|
    volume['hadiths'].each do |hadith|
      hadith['arabicText'] = repair_source_text(book_key, volume['volume'], hadith['id'], hadith['arabicText'])
    end
  end
  data
end

def escape_html(text)
  CGI.escapeHTML(text.to_s)
end

# A page of the _books collection: front matter, then the HTML body (Liquid is not run on these pages)
def write_book_page(relative_path, front_matter, body)
  path = File.join(BOOKS_DIR, relative_path)
  FileUtils.mkdir_p(File.dirname(path))
  File.write(path, front_matter.merge('render_with_liquid' => false).to_yaml + "---\n\n" + body + "\n", encoding: 'utf-8')
end

# The tokens of a line (words with their punctuation) as segments: [:name, name, tokens] for a name of
# several words (lib/names.rb), [:word, [leading, word, trailing]] for any other token
def line_segments(line)
  tokens = line.split(/\s+/).reject(&:empty?)
  parts = tokens.map { |token| split_word_punctuation(token) }
  matches = find_name_matches(parts.map { |_, word, _| word })
  segments = []
  index = 0
  while index < tokens.length
    if (match = matches[index])
      length, name = match
      segments << [:name, name, parts[index, length]]
      index += length
    else
      segments << [:word, parts[index]]
      index += 1
    end
  end
  segments
end

# A name's words as one link; the punctuation before its first word and after its last stays outside
def name_link_html(name, name_parts)
  inner = name_parts.each_with_index.map do |(leading, word, trailing), part_index|
    (part_index.zero? ? '' : leading) + word + (part_index == name_parts.length - 1 ? '' : trailing)
  end.join(' ')
  "#{escape_html(name_parts.first[0])}<a href='#{name_url(name)}'>#{escape_html(inner)}</a>#{escape_html(name_parts.last[2])}"
end

# A line of text with its names linked to their pages and, when link_roots, every other word to its root page;
# punctuation stays outside the links. Returns [html, words, names]: words are [root, written word] of the
# words linked to roots, names the names found.
def link_text_words(line, link_roots: true)
  linked_words = []
  names = []
  html = line_segments(line).map do |kind, *segment|
    if kind == :name
      name, name_parts = segment
      names << name
      next name_link_html(name, name_parts)
    end

    leading, word, trailing = segment.first
    token = leading + word + trailing
    root = link_roots && !word.empty? ? remove_arabic_diacritics(word) : ''
    next escape_html(token) if root.empty?

    linked_words << [root, word]
    "#{escape_html(leading)}<a href='/words/#{root}/'>#{escape_html(word)}</a>#{escape_html(trailing)}"
  end.join(' ')
  [html, linked_words, names]
end

# The first words of a text, for the lists of contents
def first_words(text, count)
  words = text.split(/\s+/).reject(&:empty?)
  words.length > count ? words.first(count).join(' ') + ' …' : words.join(' ')
end

def navigation_html(previous_url, indicator, next_url)
  previous_link = previous_url ? "<a href=\"#{previous_url}\" class=\"nav-link prev\">← Previous</a>" : '<span class="nav-link disabled">← Previous</span>'
  next_link = next_url ? "<a href=\"#{next_url}\" class=\"nav-link next\">Next →</a>" : '<span class="nav-link disabled">Next →</span>'
  "<div class=\"verse-navigation\">#{previous_link}<span class=\"verse-indicator\">#{indicator}</span>#{next_link}</div>"
end

# Collects, per root, the occurrences of its words in the books, for the root pages, with the form (stem) of
# each word so that a root's form pages (/words/<root>/<form>/) can show the books' occurrences of that form
class BookWordIndex
  attr_reader :roots

  def initialize
    # root => { first_word:, 'nahj' => [occurrences with :stem],
    #           'kafi' => { count:, samples: [], forms: { stem => { count:, samples: [] } } }, … }
    @roots = Hash.new { |roots, root| roots[root] = { first_word: nil } }
  end

  # every word of a Nahj al-Balagha sentence is listed on its root's page, with its form
  def add_full(book_key, linked_words, occurrence)
    linked_words.each do |root, word|
      entry = @roots[root]
      entry[:first_word] ||= word
      (entry[book_key] ||= []) << occurrence.merge(stem: arabic_word_stem(word))
    end
  end

  # hadith words are counted per root and per form; the first lines are kept as samples, their words linked as
  # on the page (a line once per root and once per form, however often the word is in it)
  def add_counted(book_key, linked_words, linked_html, path, label)
    sample = { word_text: linked_html, path: path, label: label }
    linked_words.group_by(&:first).each do |root, root_words|
      entry = @roots[root]
      entry[:first_word] ||= root_words.first.last
      counts = (entry[book_key] ||= { count: 0, samples: [], forms: {} })
      counts[:count] += root_words.length
      counts[:samples] << sample if counts[:samples].length < HADITH_SAMPLES_PER_ROOT
      root_words.map { |_, word| arabic_word_stem(word) }.tally.each do |stem, count|
        form_counts = (counts[:forms][stem] ||= { count: 0, samples: [] })
        form_counts[:count] += count
        form_counts[:samples] << sample if form_counts[:samples].length < BOOK_SAMPLES_PER_FORM
      end
    end
  end
end

# The book occurrences of one form of a root, for the form's page: every book as { count:, samples: }, the
# first lines holding the form (Nahj al-Balagha too: its full lists are kept for the root pages)
def book_entry_for_form(book_entry, form)
  return nil unless book_entry

  filtered = { first_word: book_entry[:first_word] }
  INDEX_BOOKS.each do |book|
    occurrences = book_entry[book[:key]]
    next unless occurrences

    if book[:full_list]
      form_occurrences = occurrences.select { |occurrence| occurrence[:stem] == form }
      next if form_occurrences.empty?

      samples = form_occurrences.uniq { |occurrence| occurrence[:path] }.first(BOOK_SAMPLES_PER_FORM)
      filtered[book[:key]] = { count: form_occurrences.length, samples: samples }
    elsif (form_counts = occurrences[:forms][form])
      filtered[book[:key]] = form_counts
    end
  end
  filtered
end

# The forms of a root in the books with their counts: { stem => count }
def book_form_counts(book_entry)
  return {} unless book_entry

  INDEX_BOOKS.each_with_object(Hash.new(0)) do |book, counts|
    occurrences = book_entry[book[:key]]
    next unless occurrences

    if book[:full_list]
      occurrences.each { |occurrence| counts[occurrence[:stem]] += 1 }
    else
      occurrences[:forms].each { |stem, form_counts| counts[stem] += form_counts[:count] }
    end
  end
end

# --- Nahj al-Balagha -------------------------------------------------------------------------------

def nahj_source_note(sources, item)
  source = sources[item['source']]
  "Text: <a href=\"#{source['url']}\" target=\"_blank\" rel=\"noopener\">#{escape_html(source['name'])}</a> · Subhi al-Salih numbering"
end

def generate_nahj(word_index, name_index)
  nahj = load_source('nahj.json.gz')
  sources = nahj['sources']
  page_count = 0

  # every item of the book in reading order: sermons, then letters, then sayings
  items = NAHJ_KINDS.flat_map do |kind|
    nahj[kind[:key]].map do |item|
      { kind: kind, number: item['number'], title: item['title'], item: item, sentences: split_sentences(item['text']) }
    end
  end
  items.each { |entry| entry[:url] = "/nahj/#{entry[:kind][:slug]}/#{entry[:number]}/" }

  items.each_with_index do |entry, item_index|
    kind = entry[:kind]
    previous_entry = item_index > 0 ? items[item_index - 1] : nil
    next_entry = items[item_index + 1]
    item_label = "#{kind[:label]} #{entry[:number]}"
    sentence_count = entry[:sentences].length
    sentence_url = ->(sentence_number) { "#{entry[:url]}#{sentence_number}/" }

    # one page per sentence
    entry[:sentences].each_with_index do |sentence, sentence_index|
      sentence_number = sentence_index + 1
      linked_html, linked_words, names = link_text_words(sentence)
      path = sentence_url.call(sentence_number)
      label = "Nahj al-Balagha, #{item_label}:#{sentence_number}"
      word_index.add_full('nahj', linked_words, { word_text: linked_html, path: path, label: label })
      names.uniq.each { |name| name_index.add(name, linked_html, path, label, 'nahj') }

      previous_url = if sentence_number > 1 then sentence_url.call(sentence_number - 1)
                     elsif previous_entry then "#{previous_entry[:url]}#{previous_entry[:sentences].length}/"
                     end
      next_url = if sentence_number < sentence_count then sentence_url.call(sentence_number + 1)
                 elsif next_entry then "#{next_entry[:url]}1/"
                 end
      write_book_page("nahj/#{kind[:slug]}/#{entry[:number]}/#{sentence_number}.html", {
        'title' => "Nahj al-Balagha - #{item_label}:#{sentence_number}",
        'description' => "#{item_label}, sentence #{sentence_number} of Nahj al-Balagha: #{first_words(sentence, 12)}",
        'site_section' => 'Nahj al-Balagha',
        'layout' => 'text-unit',
        'permalink' => path,
        'heading' => "Nahj al-Balagha · #{item_label}",
        'subheading' => entry[:title],
        'navigation' => navigation_html(previous_url, "Sentence #{sentence_number} of #{sentence_count}", next_url),
        'number' => sentence_number,
        'links' => [
          { 'url' => "#{entry[:url]}##{sentence_number}", 'label' => "↑ Whole #{kind[:label].downcase}" },
          { 'url' => '/nahj/', 'label' => 'Contents' },
          { 'url' => next_entry&.dig(:url), 'label' => "Next #{(next_entry || entry)[:kind][:label].downcase} →" }
        ],
        'source_note' => nahj_source_note(sources, entry[:item])
      }, linked_html)
      page_count += 1
    end

    # the whole item, its sentences listed (plain text, each linking to its own page)
    lines_html = entry[:sentences].each_with_index.map do |sentence, sentence_index|
      sentence_number = sentence_index + 1
      "<li id=\"#{sentence_number}\"><a href=\"#{sentence_url.call(sentence_number)}\"><span class=\"unit-number\">#{sentence_number}</span> #{escape_html(sentence)}</a></li>"
    end.join("\n")
    title_html = entry[:title].empty? ? '' : "<p class=\"book-item-title\" lang=\"ar\" dir=\"rtl\">#{escape_html(entry[:title])}</p>"
    body = <<~HTML
      <article class="book-item">
        <div class="verse-header">
          <h1>Nahj al-Balagha · #{item_label}</h1>
          #{title_html}
        </div>
        #{navigation_html(previous_entry&.dig(:url), "#{sentence_count} sentence#{'s' if sentence_count != 1}", next_entry&.dig(:url))}
        <ol class="unit-lines" lang="ar" dir="rtl">
      #{lines_html}
        </ol>
        <p class="source-note">#{nahj_source_note(sources, entry[:item])}</p>
        <div class="surah-navigation"><a href="/nahj/##{kind[:slug]}s" class="surah-nav-link">All #{kind[:plural].downcase}</a></div>
      </article>
    HTML
    write_book_page("nahj/#{kind[:slug]}/#{entry[:number]}/index.html", {
      'title' => "Nahj al-Balagha - #{item_label}",
      'description' => "#{item_label} of Nahj al-Balagha#{entry[:title].empty? ? '' : ": #{entry[:title]}"}",
      'site_section' => 'Nahj al-Balagha',
      'layout' => 'default',
      'permalink' => entry[:url]
    }, body)
    page_count += 1
  end

  # contents
  sections_html = NAHJ_KINDS.map do |kind|
    kind_items = items.select { |entry| entry[:kind] == kind }
    cards = kind_items.map do |entry|
      caption = entry[:title].empty? ? first_words(entry[:item]['text'], 10) : entry[:title]
      "<a href=\"#{entry[:url]}\" class=\"book-card\"><span class=\"book-card-number\">#{entry[:number]}</span><span class=\"book-card-title\" lang=\"ar\" dir=\"rtl\">#{escape_html(caption)}</span></a>"
    end.join("\n")
    <<~HTML
      <section id="#{kind[:slug]}s" class="book-section">
        <h2>#{kind[:plural]} <span lang="ar">#{kind[:arabic]}</span> <small>#{kind_items.length}</small></h2>
        <div class="book-grid">
      #{cards}
        </div>
      </section>
    HTML
  end.join("\n")
  sentence_total = items.sum { |entry| entry[:sentences].length }
  body = <<~HTML
    <div class="book-contents">
      <h1>Nahj al-Balagha <span lang="ar">نهج البلاغة</span></h1>
      <p class="subtitle">Sermons, letters and sayings of Imam Ali, compiled by al-Sharif al-Radi</p>
      <p class="book-jump">#{NAHJ_KINDS.map { |kind| "<a href=\"##{kind[:slug]}s\">#{kind[:plural]}</a>" }.join(' · ')}</p>
      <p class="book-intro">Each text is shown in #{sentence_total} short sentences, split at the end of each sentence, and every word links to its root.</p>
    #{sections_html}
      <p class="source-note">Text: <a href="#{sources['wwgtx']['url']}" target="_blank" rel="noopener">WWGTX/NahjulBalaghah</a>; sayings 471–480: <a href="#{sources['openshialib']['url']}" target="_blank" rel="noopener">OpenShiaLib/nahj-al-balagha</a> (Subhi al-Salih edition). Numbering of Subhi al-Salih.</p>
    </div>
  HTML
  write_book_page('nahj/index.html', {
    'title' => 'Nahj al-Balagha',
    'description' => 'Nahj al-Balagha in Arabic: 241 sermons, 79 letters and 480 sayings of Imam Ali, sentence by sentence, every word linked to its root.',
    'site_section' => 'Nahj al-Balagha',
    'layout' => 'default',
    'permalink' => '/nahj/'
  }, body)
  page_count + 1
end

# --- hadith books ----------------------------------------------------------------------------------

# A hadith of up to this many words (three or four lines of a listing) is shown whole under its chain on the name
# and narrator pages: three listings in four
CHAIN_WHOLE_MAX_WORDS = 50
# Words shown of a longer hadith; the rest opens on request
CHAIN_PREVIEW_WORDS = 20

# A chain of narrators as listed on the name and narrator pages: the chain, then the hadith's text, whole when it
# is short, else its start. A longer text ends in a <details> that loads the whole text from the hadith's page when opened
# (assets/js/chain-text.js); the caption under each listed chain links to the hadith as well. Keeping only the first
# words here
# keeps the site under 1 GB: the whole texts would add some 60 MB to the 73,000 listed chains.
def chain_listing_html(isnad_links, lines, hadith_url)
  words = lines.join(' ').split(/\s+/).reject(&:empty?)
  chain = "<span class=\"chain-isnad\">#{isnad_links}</span>"
  return chain if words.empty?
  # the words are linked to their roots and names to their pages, as on the hadith's own page
  return "#{chain} <span class=\"chain-text\">#{link_text_words(words.join(' ')).first}</span>" if words.length <= CHAIN_WHOLE_MAX_WORDS

  preview = link_text_words(words.first(CHAIN_PREVIEW_WORDS).join(' ')).first
  "#{chain} <span class=\"chain-text\"><span class=\"chain-preview\">#{preview} …</span>" \
    "<details class=\"chain-more\" data-src=\"#{hadith_url}\"><summary>Whole hadith</summary><span class=\"chain-full\"></span></details></span>"
end

def thaqalayn_note(book_source, hadith_url = nil)
  link = hadith_url ? "<a href=\"#{hadith_url}\" target=\"_blank\" rel=\"noopener\">this hadith on Thaqalayn</a>" : "<a href=\"#{book_source['url']}\" target=\"_blank\" rel=\"noopener\">Thaqalayn</a>"
  "Source: #{link} · <a href=\"#{book_source['licence_url']}\" target=\"_blank\" rel=\"noopener\">CC BY 4.0</a> · Changes: split into lines, chain of narrators set apart with each narrator linked to their page, words linked to their roots"
end

def generate_hadith_book(book, word_index, name_index, narrators)
  data = load_source(book[:file])
  book_source = data['source']
  page_count = 0

  hadiths = data['volumes'].flat_map do |volume|
    volume['hadiths'].map { |hadith| hadith.merge('volume' => volume['volume'], 'parts' => split_hadith(hadith['arabicText'])) }
  end
  volume_sizes = data['volumes'].to_h { |volume| [volume['volume'], volume['hadiths'].length] }
  hadith_url = ->(hadith) { "/#{book[:key]}/#{hadith['volume']}/#{hadith['id']}/" }
  # the number the books give a hadith in its chapter, or its place in the volume when it has none
  hadith_label = ->(hadith) { hadith['parts'][:number] ? "Hadith #{hadith['parts'][:number]}" : "No. #{hadith['id']}" }
  # a hadith directly under a book (category) has chapter 0, named like the book: show a chapter only when it has one
  chapter_label = lambda do |hadith|
    number = hadith['chapterInCategoryId'].to_i
    next nil if number.zero? && hadith['chapter'] == hadith['category']

    number.positive? ? "Chapter #{number}: #{hadith['chapter']}" : hadith['chapter']
  end
  place_label = ->(hadith) { [hadith['category'], chapter_label.call(hadith)].compact.join(' · ') }

  hadiths.each_with_index do |hadith, hadith_index|
    parts = hadith['parts']
    url = hadith_url.call(hadith)
    place = "#{book[:name]}, vol. #{hadith['volume']}, no. #{hadith['id']}"

    lines_html = parts[:lines].each_with_index.map do |line, line_index|
      linked_html, linked_words, names = link_text_words(line)
      word_index.add_counted(book[:key], linked_words, linked_html, "#{url}#l#{line_index + 1}", place)
      names.uniq.each { |name| name_index.add(name, linked_html, "#{url}#l#{line_index + 1}", place, book[:key]) }
      "<span class=\"text-line\" id=\"l#{line_index + 1}\">#{linked_html}</span>"
    end
    # the chain of narrators: every narrator is linked to their page (and the chain listed there), the other
    # words stay plain
    isnad_html = ''
    if parts[:isnad]
      isnad_links, isnad_names = link_chain_narrators(parts[:isnad], narrators)
      chain_listing = chain_listing_html(isnad_links, parts[:lines], url)
      isnad_names.uniq.each { |name| name_index.add(name, chain_listing, "#{url}#isnad", "#{place} (chain of narrators)", book[:key], chain: true) }
      isnad_html = "<span class=\"text-line isnad\" id=\"isnad\">#{isnad_links}</span>"
    end

    previous_hadith = hadith_index > 0 ? hadiths[hadith_index - 1] : nil
    next_hadith = hadiths[hadith_index + 1]
    chapter_number = hadith['chapterInCategoryId']
    write_book_page("#{book[:key]}/#{hadith['volume']}/#{hadith['id']}.html", {
      'title' => "#{book[:name]} - Volume #{hadith['volume']}, #{hadith_label.call(hadith)} (#{hadith['chapter']})",
      'description' => "#{book[:full_name]}, volume #{hadith['volume']}, #{place_label.call(hadith)}: #{first_words(parts[:lines].first.to_s, 12)}",
      'site_section' => book[:full_name],
      'layout' => 'text-unit',
      'permalink' => url,
      'heading' => "#{book[:full_name]} · Volume #{hadith['volume']}",
      'subheading_text' => place_label.call(hadith),
      'navigation' => navigation_html(previous_hadith && hadith_url.call(previous_hadith),
                                      "#{hadith_label.call(hadith)} · #{hadith['id']} of #{volume_sizes[hadith['volume']]}",
                                      next_hadith && hadith_url.call(next_hadith)),
      'number' => parts[:number] || hadith['id'],
      'text_class' => 'hadith-text',
      'links' => [
        { 'url' => "/#{book[:key]}/#{hadith['volume']}/#chapter-#{hadith['categoryId']}-#{chapter_number}", 'label' => '↑ Chapter' },
        { 'url' => "/#{book[:key]}/", 'label' => 'Contents' },
        { 'url' => hadith['url'], 'label' => 'Thaqalayn ↗', 'external' => true }
      ],
      'source_note' => thaqalayn_note(book_source, hadith['url'])
    }, isnad_html + lines_html.join(' '))
    page_count += 1
  end

  # contents of each volume: its books (categories) and chapters, with links to the hadiths
  volume_entries = hadiths.group_by { |hadith| hadith['volume'] }
  volume_entries.each do |volume, volume_hadiths|
    categories_html = volume_hadiths.chunk_while { |first, second| first['categoryId'] == second['categoryId'] }.map do |category_hadiths|
      chapters_html = category_hadiths.chunk_while { |first, second| first['chapterInCategoryId'] == second['chapterInCategoryId'] && first['chapter'] == second['chapter'] }.map do |chapter_hadiths|
        first_hadith = chapter_hadiths.first
        hadith_links = chapter_hadiths.map { |hadith| "<a href=\"#{hadith_url.call(hadith)}\">#{hadith['parts'][:number] || hadith['id']}</a>" }.join(' ')
        chapter_number = first_hadith['chapterInCategoryId']
        "<li id=\"chapter-#{first_hadith['categoryId']}-#{chapter_number}\"><span class=\"chapter-title\">#{escape_html(chapter_label.call(first_hadith) || 'Opening')}</span> <span class=\"hadith-links\">#{hadith_links}</span></li>"
      end.join("\n")
      <<~HTML
        <section class="book-section">
          <h2>#{escape_html(category_hadiths.first['category'])} <small>#{category_hadiths.length}</small></h2>
          <ol class="chapter-list">
        #{chapters_html}
          </ol>
        </section>
      HTML
    end.join("\n")
    volume_links = volume_entries.keys.map { |other| other == volume ? "<strong>#{other}</strong>" : "<a href=\"/#{book[:key]}/#{other}/\">#{other}</a>" }.join(' · ')
    body = <<~HTML
      <div class="book-contents">
        <h1>#{book[:full_name]} <span lang="ar">#{book[:arabic]}</span></h1>
        <p class="subtitle">Volume #{volume} · #{volume_hadiths.length} hadiths</p>
        <p class="book-jump">Volumes: #{volume_links}</p>
      #{categories_html}
        <p class="source-note">#{thaqalayn_note(book_source)}</p>
      </div>
    HTML
    write_book_page("#{book[:key]}/#{volume}/index.html", {
      'title' => "#{book[:full_name]} - Volume #{volume}",
      'description' => "Contents of volume #{volume} of #{book[:full_name]} in Arabic: #{volume_hadiths.length} hadiths.",
      'site_section' => book[:full_name],
      'layout' => 'default',
      'permalink' => "/#{book[:key]}/#{volume}/"
    }, body)
    page_count += 1
  end

  volume_cards = volume_entries.map do |volume, volume_hadiths|
    "<a href=\"/#{book[:key]}/#{volume}/\" class=\"book-card\"><span class=\"book-card-number\">#{volume}</span><span class=\"book-card-title\">Volume #{volume} · #{volume_hadiths.length} hadiths</span></a>"
  end.join("\n")
  body = <<~HTML
    <div class="book-contents">
      <h1>#{book[:full_name]} <span lang="ar">#{book[:arabic]}</span></h1>
      <p class="subtitle">#{escape_html(book[:author])}</p>
      <p class="book-intro">#{hadiths.length} hadiths in #{volume_entries.length} volumes. Each hadith shows its chain of narrators apart, every narrator linked to their page (<a href=\"/narrators/\">all narrators</a>), then its text in short lines; every word of the text links to its root.</p>
      <div class="book-grid volumes">
    #{volume_cards}
      </div>
      <p class="source-note">#{thaqalayn_note(book_source)}</p>
    </div>
  HTML
  write_book_page("#{book[:key]}/index.html", {
    'title' => book[:full_name],
    'description' => "#{book[:full_name]} by #{book[:author]}, in Arabic: #{hadiths.length} hadiths, line by line, every word linked to its root.",
    'site_section' => book[:full_name],
    'layout' => 'default',
    'permalink' => "/#{book[:key]}/"
  }, body)
  page_count + 1
end

# The narrators of the chains of all hadith books, read before any page is written so that a narrator has one
# name (their most frequent spelling) in every book
def hadith_narrator_directory
  directory = NarratorDirectory.new
  HADITH_BOOKS.each do |book|
    load_source(book[:file])['volumes'].each do |volume|
      volume['hadiths'].each do |hadith|
        isnad = split_hadith(hadith['arabicText'])[:isnad]
        directory.add_chain(isnad) if isnad
      end
    end
  end
  directory
end

# Write the pages of all books, adding the names and narrators they contain to name_index; returns [BookWordIndex, number of pages]
def generate_books(name_index)
  FileUtils.rm_rf(BOOKS_DIR)
  word_index = BookWordIndex.new
  page_count = generate_nahj(word_index, name_index)
  puts "Generated Nahj al-Balagha (#{page_count} pages)"
  narrators = hadith_narrator_directory
  HADITH_BOOKS.each do |book|
    book_pages = generate_hadith_book(book, word_index, name_index, narrators)
    puts "Generated #{book[:full_name]} (#{book_pages} pages)"
    page_count += book_pages
  end
  [word_index, page_count]
end
