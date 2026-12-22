# Split long texts into short lines read one after another, like the verses of the Quran.
#
# - Quran verses break after the pause marks ۚ (permitted stop), ۗ (stop preferred) and ۘ (stop required);
#   the verse and its number stay one, only its lines are shown one under the other.
# - Nahj al-Balagha breaks only at the end of a sentence (. ! ? ؟) and at a new paragraph.
# - A hadith gives its chain of narrators (isnad) a line of its own; its text (matn) breaks at the end of a
#   sentence and where the speaker changes (فَقَالَ، قُلْتُ …), because hadith texts have almost no punctuation.

# Pause marks after which a Quran verse goes on in a new line
QURAN_LINE_BREAK_MARKS = /[\u06DA\u06D7\u06D8]/

# The end of a sentence, possibly followed by closing quotes or brackets: كَذَلِكَ. / بِهِ؟» / عَنْهُ.)
SENTENCE_END_PATTERN = /[.!?؟…][»"”'’)\]]*\z/

# Speech verbs that open a new turn of the conversation in a hadith (bare letters, ي and ی unified)
HADITH_TURN_WORDS = %w[قال فقال وقال قلت فقلت وقلت قالت فقالت وقالت قالوا فقالوا وقالوا قالا فقالا].freeze
# Speech verbs that end the chain of narrators when they follow the name of the Prophet or an Imam
HADITH_SPEECH_WORDS = %w[قال يقول قالا قالت].freeze
# Honorifics after the Prophet or an Imam, as words or abbreviations: (عَلَيْهِ السَّلام) / ع / ص
HADITH_HONORIFIC_WORDS = %w[السلام سلام وآله آله واله وسلم ع ص].freeze
# The chain of narrators is looked for in the first words only; the matn of a long hadith is no chain
HADITH_ISNAD_MAX_WORDS = 80
# Words between the last عَنْ of a chain and the narrator's قَالَ (his name: عَنْ مُحَمَّدِ بْنِ مُسْلِمٍ قَالَ)
HADITH_NARRATOR_NAME_MAX_WORDS = 8
# A speaker change starts a new line only after a few words, so a line never holds a lonely قَالَ
HADITH_MIN_LINE_WORDS = 3
# Connectives written as their own word before a speech verb (ثُمَّ قَالَ / وَ قَالَ): they open the new turn
HADITH_TURN_CONNECTIVES = %w[ثم و ف].freeze

# ثُمَّ written onto the word before it, the space lost in the source (بَعْدِهِثُمَّ): the word before needs two
# letters at least, so وَثَمَّ / فَثَمَّ ("and there") and words ending in ثم without ثُمَّ's vowels stay whole
GLUED_THUMMA_PATTERN = /(\p{Arabic}[\u064B-\u0652]*\p{Arabic}[\u064B-\u0652]*)(ث\u064Fم(?:\u0651\u064E|\u064E\u0651))(?=[^\p{Arabic}\u064B-\u0652]|\z)/

def separate_glued_words(text)
  text.gsub(GLUED_THUMMA_PATTERN, '\1 \2')
end

# A written word in a line of links: a link (a name's link holds spaces) with the punctuation around it, or
# a plain word
HTML_WORD_PATTERN = /[^\s<]*<a [^>]*>.*?<\/a>\S*|\S+/

# The words of a line of links within radius words of its first highlighted word, with … where it was cut:
# keeps long hadith lines short on the root pages
def html_word_window(html, radius)
  words = html.scan(HTML_WORD_PATTERN)
  center = words.index { |word| word.include?('word-highlight') } || 0
  first = [center - radius, 0].max
  last = [center + radius, words.length - 1].min
  window = words[first..last].join(' ')
  window = "… #{window}" if first > 0
  window = "#{window} …" if last < words.length - 1
  window
end

# Letters only, without vowels and punctuation, ي/ى/ی and ك/ک unified: for comparing words with the lists above
def bare_arabic_letters(word)
  word.gsub(/[^\u0621-\u064A\u0671\u06A9\u06CC]/, '').tr('يىیکٱ', 'يييكا')
end

# Lines of a Quran verse given as its words (or the links made of them): a new line after each word that
# carries one of the pause marks, unless the word is the last one
def split_verse_lines(words)
  lines = [[]]
  words.each_with_index do |word, word_index|
    lines.last << word
    lines << [] if word.match?(QURAN_LINE_BREAK_MARKS) && word_index < words.length - 1
  end
  lines.reject(&:empty?)
end

# Sentences of a text: a new one after a word ending in . ! ? ؟ and at every new paragraph
def split_sentences(text)
  separate_glued_words(text).split(/\n+/).flat_map do |paragraph|
    sentences = [[]]
    paragraph.split(/\s+/).reject(&:empty?).each do |word|
      sentences.last << word
      sentences << [] if word.match?(SENTENCE_END_PATTERN)
    end
    sentences.reject(&:empty?).map { |sentence_words| sentence_words.join(' ') }
  end
end

# Number of the hadith in its chapter, written at its start in the books (5ـ, 12 -), and the text without it
def split_hadith_number(text)
  match = text.match(/\A\s*([0-9٠-٩]+)\s*[ـ\-–.]\s*/)
  return [nil, text.strip] unless match

  [match[1].tr('٠١٢٣٤٥٦٧٨٩', '0123456789').to_i, match.post_match.strip]
end

# Index of the last word of the chain of narrators in the hadith's words, or nil when it has none.
# The chain ends at the first of
#   - the speech verb after the Prophet or an Imam: عَنْ أَبِي عَبْدِ اللَّهِ (عَلَيْهِ السَّلام) قَالَ
#   - a word ending in a colon, as al-Faqih writes it: وَ قَالَ اَلصَّادِقُ عَلَيْهِ اَلسَّلاَمُ:
# Without either, it ends at the speech verb of the last narrator, a few words after the last عَنْ:
#   عَنِ الْحَسَنِ بْنِ الْجَهْمِ قَالَ | قُلْتُ لابِي الْحَسَنِ (عَلَيْهِ السَّلام) …
def hadith_isnad_end_index(words)
  first_words = words.first(HADITH_ISNAD_MAX_WORDS)
  first_words.each_with_index do |word, word_index|
    return word_index if word.end_with?(':') && word_index > 0

    next unless word_index > 0 && HADITH_SPEECH_WORDS.include?(bare_arabic_letters(word))

    previous_word = words[word_index - 1]
    honorific_before = previous_word.end_with?(')') || HADITH_HONORIFIC_WORDS.include?(bare_arabic_letters(previous_word))
    return word_index if honorific_before
  end

  last_from_index = nil
  honorific_after_last_from = nil
  first_words.each_with_index do |word, word_index|
    letters = bare_arabic_letters(word)
    near_last_from = last_from_index && word_index - last_from_index <= HADITH_NARRATOR_NAME_MAX_WORDS
    if %w[عن وعن].include?(letters)
      last_from_index = word_index
      honorific_after_last_from = nil
    elsif near_last_from && HADITH_SPEECH_WORDS.include?(letters)
      return word_index
    elsif near_last_from && honorific_after_last_from.nil? && word.end_with?(')')
      honorific_after_last_from = word_index
    end
  end
  # no speech verb: the chain ends with the Imam it reaches, عَنْ أَبِي عَبْدِ اللَّهِ (عليه السلام) | أَنَّ …
  honorific_after_last_from
end

# A hadith as { number:, isnad:, lines: }: its number in the chapter (or nil), its chain of narrators (or nil)
# and the lines of its text
def split_hadith(text)
  number, body = split_hadith_number(separate_glued_words(text))
  words = body.split(/\s+/).reject(&:empty?)
  isnad_end = hadith_isnad_end_index(words)
  isnad = isnad_end ? words[0..isnad_end].join(' ') : nil
  matn_words = isnad_end ? words[(isnad_end + 1)..] : words

  lines = [[]]
  matn_words.each do |word|
    if HADITH_TURN_WORDS.include?(bare_arabic_letters(word))
      # ثُمَّ / وَ right before the speech verb moves to the new line with it
      connective_count = lines.last.any? && HADITH_TURN_CONNECTIVES.include?(bare_arabic_letters(lines.last.last)) ? 1 : 0
      if lines.last.length - connective_count >= HADITH_MIN_LINE_WORDS
        new_line = lines.last.pop(connective_count)
        lines << new_line
      end
    end
    lines.last << word
    lines << [] if word.match?(SENTENCE_END_PATTERN)
  end

  { number: number, isnad: isnad, lines: lines.reject(&:empty?).map { |line_words| line_words.join(' ') } }
end

# A written word split into [leading punctuation, the word, trailing punctuation]: «لاَ → ["«", "لاَ", ""].
# Punctuation stays outside the word's link and out of its analysis.
def split_word_punctuation(token)
  match = token.match(/\A([^\p{Arabic}]*)(.*?)([^\p{Arabic}\u064B-\u065F\u0670]*)\z/m)
  return ['', token, ''] unless match

  leading, word, trailing = match.captures
  # an Arabic comma or question mark is in the Arabic block: move it out of the word as well
  if (arabic_trailing = word.match(/[،؛؟۔]+\z/))
    trailing = arabic_trailing[0] + trailing
    word = word.delete_suffix(arabic_trailing[0])
  end
  word.empty? ? [token, '', ''] : [leading, word, trailing]
end
