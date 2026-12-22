# Names and titles of more than one word (أمير المؤمنين، أبو عبد الله، رسول الله، بنو إسرائيل …) get a page of
# their own at /names/<name>/ instead of linking each of their words to its root. Their words are not counted on
# the root pages. Names are found in the Quran, in Nahj al-Balagha and in the hadith books, chains of narrators
# included.
#
# A name is matched on the bare letters of its words, so every case and spelling joins one page:
# أَبُو / أَبِي / أَبَا عَبْدِ اللَّهِ, Uthmani ٱللَّهِ and إِسۡرَ ٰ⁠ۤءِیلَ, with a prefix on the first word
# (وَأَمِيرُ، لِأَبِي، لابِي، یَـٰبَنِیۤ). The list is curated: «أَبِي» alone is often "my father" (بِأَبِي أَنْتَ).

require 'cgi'

KUNYA_FIRST_WORDS = %w[ابو ابي ابا].freeze
IBN_WORDS = %w[ابن بن].freeze

# kunyas (أبو + name) frequent in the hadith books and Nahj al-Balagha, and in the Quran (أبو لهب)
NAME_KUNYAS = %w[
  عبد_الله جعفر الحسن الحسين بصير حمزة علي طالب محمد أيوب إبراهيم الصباح عبيدة بكر العباس العلاء هاشم المغراء
  سعيد الخطاب الجارود ذر ولاد مريم خديجة حنيفة الربيع خالد منصور أسامة المقدام القاسم سفيان جميلة لهب
].map { |name| name.tr('_', ' ') }.freeze

# narrators called after their father's kunya: ابن أبي عمير (also بن أبي عمير after a name)
NAME_IBN_KUNYAS = %w[عمير نجران يعفور نصر ليلى العوجاء].freeze

# Each name: its display form and the accepted bare forms of each of its words, in order
NAME_ENTRIES = (
  [
    { name: 'أمير المؤمنين', words: [%w[امير], %w[المؤمنين]] },
    { name: 'رسول الله', words: [%w[رسول], %w[الله]] },
    { name: 'علي بن أبي طالب', words: [%w[علي], IBN_WORDS, %w[ابي], %w[طالب]] },
    { name: 'بنو إسرائيل', words: [%w[بنو بني], %w[اسراءيل]] },
    { name: 'ذو القرنين', words: [%w[ذو ذا ذي], %w[القرنين]] },
    { name: 'ذو الكفل', words: [%w[ذو ذا ذي], %w[الكفل]] },
    { name: 'ذو النون', words: [%w[ذو ذا ذي], %w[النون]] }
  ] +
  NAME_KUNYAS.map { |kunya| { name: "أبو #{kunya}", words: [KUNYA_FIRST_WORDS] + kunya.split.map { |word| [word] }, kunya: true } } +
  # أبي عبدالله written as one word
  [{ name: 'أبو عبد الله', words: [KUNYA_FIRST_WORDS, %w[عبدالله]], kunya: true }] +
  NAME_IBN_KUNYAS.map { |kunya| { name: "ابن أبي #{kunya}", words: [IBN_WORDS, %w[ابي], [kunya]] } }
).freeze

# The bare letters of a word for matching names: no vowels or marks, hamza seats, alef forms, Persian ی and ک
# and ta marbuta unified; the superscript alef of the Uthmani text counts as an alef (إِسۡرَ ٰ⁠ۤءِیلَ → اسراءيل).
# Alef maqsura ى stays apart from ي, or the preposition عَلَى would be the name علي (وَأَبِي عَلَى …).
def name_word_key(word)
  word.gsub(/[^\u0621-\u063A\u0641-\u064A\u0670\u0671\u06A9\u06CC]/, '')
      .tr("\u0670\u0671أإآیکئؤة", 'ااااايكءءه')
end

def name_slug(name)
  name.tr(' ', '-')
end

def name_url(name)
  "/names/#{name_slug(name)}/"
end

NAME_ENTRY_KEYS = NAME_ENTRIES.map do |entry|
  entry.merge(word_keys: entry[:words].map { |forms| forms.map { |form| name_word_key(form) } })
end.freeze
NAMES_BY_FIRST_KEY = NAME_ENTRY_KEYS.each_with_object(Hash.new { |names, key| names[key] = [] }) do |entry, names|
  entry[:word_keys].first.each { |key| names[key] << entry }
end
NAMES_BY_FIRST_KEY.each_value { |entries| entries.sort_by! { |entry| -entry[:word_keys].length } }

# The first word of a name may carry a prefix: وَ فَ بِ لِ كَ, وَبِ … or the vocative یَا (یَـٰبَنِیۤ)
def name_first_key_candidates(key)
  candidates = [key]
  candidates << key[1..] if key.length > 2 && 'وفبلك'.include?(key[0])
  candidates << key[2..] if key.length > 3 && key.start_with?('يا')
  candidates << key[2..] if key.length > 3 && 'وف'.include?(key[0]) && 'بل'.include?(key[1])
  candidates.uniq
end

# Names among the words of a text (words without punctuation). Returns { start index => [length, name] },
# longest names first and not overlapping; a kunya right after بن/ابن is the father's name in a longer name
# (أحمد بن أبي عبد الله) and is left out.
def find_name_matches(words)
  keys = words.map { |word| name_word_key(word) }
  matches = {}
  index = 0
  while index < keys.length
    found = nil
    name_first_key_candidates(keys[index]).each do |first_key|
      NAMES_BY_FIRST_KEY.fetch(first_key, []).each do |entry|
        length = entry[:word_keys].length
        next if index + length > keys.length
        next unless (1...length).all? { |offset| entry[:word_keys][offset].include?(keys[index + offset]) }
        next if entry[:kunya] && index > 0 && IBN_WORDS.include?(name_word_key(words[index - 1]))

        found = [length, entry[:name]] if found.nil? || length > found[0]
      end
    end
    if found
      matches[index] = found
      index += found[0]
    else
      index += 1
    end
  end
  matches
end

# The occurrences of each name and narrator, in the order they were added (Quran, Nahj al-Balagha, al-Kafi, al-Faqih)
class NameIndex
  attr_reader :names

  def initialize
    @names = Hash.new { |names, name| names[name] = [] }
  end

  # html: the line (verse, sentence, hadith line or chain) with the name linked to its page;
  # chain: the line is a chain of narrators (lib/narrators.rb)
  def add(name, html, path, label, book, chain: false)
    @names[name] << { word_text: html, path: path, label: label, book: book, chain: chain }
  end
end

# The line with the links of one name highlighted (for that name's page)
def highlight_name_in_html(html, name)
  html.gsub(%r{(<a href='#{Regexp.escape(name_url(name))}'>)(.*?)(</a>)}) { "#{$1}<span class=\"word-highlight\">#{$2}</span>#{$3}" }
end
