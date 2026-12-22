# Narrators of the hadith books: every person named in a chain of narrators (isnad) of al-Kafi and al-Faqih
# gets a page of their own at /names/<narrator>/, like the names of lib/names.rb, with every chain they are in
# and the narrators they narrate from and who narrate from them.
#
# A chain is cut into narrators at its links: عَنْ / عَنِ / وَعَنْ, a comma, a separate or joined وَ between
# two narrators (مُحَمَّدِ بْنِ مُسْلِمٍ وَالْحُسَيْنِ بْنِ مُحَمَّدٍ), the verbs of narrating (حَدَّثَنِي، رَوَى، قَالَ،
# سَمِعْتُ …) and the honorific after the Prophet or an Imam ((عَلَيْهِ السَّلام) / عَلَيْهِ اَلسَّلاَمُ). What is
# left between two links is a narrator, unless it names no one: أَبِيهِ "his father", رَجُلٍ "a man",
# عِدَّةٌ مِنْ أَصْحَابِنَا "a number of our companions", عَمَّنْ أَخْبَرَهُ "from whoever told him" …
#
# A narrator is known by the bare letters of their name (lib/names.rb: name_word_key), with the kunya joined
# across its cases (أَبُو / أَبِي / أَبَا) and ابن / بن unified inside a name, so every spelling joins one page.
# A narrator whose name is in the curated list of lib/names.rb (أبو عبد الله، ابن أبي عمير …) is that name.

require_relative 'names'
require_relative 'text_units'

# The word lists below are written in the bare letters name_word_key gives (أ إ آ → ا, ة → ه, ی → ي)
def narrator_word_list(words)
  words.split.map { |word| name_word_key(word) }.uniq.freeze
end

# Words that link two narrators and are not part of a name: عَنْ، وَعَنْ، عَنْهُ، عَمَّنْ، أَوْ …
NARRATOR_LINK_WORDS = narrator_word_list('عن وعن و ف ثم او عنه وعنه عنهما عنهم عمن عمن ممن الى')
# Verbs and words of narrating: they end the narrator before them and are not part of a name
NARRATOR_STOP_WORDS = narrator_word_list(<<~WORDS)
  قال قالا قالت قالوا وقال فقال يقول تقول يقولان قلت فقلت وقلت
  حدثني حدثنا وحدثني وحدثنا حدثه اخبرني اخبرنا واخبرني واخبرنا اخبره انبانا ذكره ذكر
  روي وروي روى وروى يروي يرويه رواه رويته رواية وفي في
  سمعت سمع سمعته سمعا سالت سال وسال ساله وساله سالته سئل وسئل
  انه ان انهما انها كان وكان كتب وكتب كتبت يعني اعني رفع
  رفعه يرفعه رفعاه مرفوعا مرسلا جميعا جميعهم منهم من بنحو نحوه مثله
  عليه عليهم عليهما السلام سلام واله اله وسلم صلى رضي
  فيما فيه ما وما قد وقد باسناد
WORDS
# The stop words a narrator may follow: the verbs that introduce a name (رَوَى زُرَارَةُ، سَمِعْتُ أَبَا عَبْدِ اللَّهِ، وَقَالَ
# الصَّادِقُ). After the others (فِي، قَدْ، كَانَ …) the chain has run into the text of the hadith.
NARRATOR_INTRODUCING_WORDS = narrator_word_list(<<~WORDS)
  قال وقال فقال قلت فقلت وقلت حدثني حدثنا وحدثني وحدثنا اخبرني اخبرنا واخبرني واخبرنا انبانا
  روي وروي روى وروى رواية سمعت سمع سالت سال وسال ساله وساله سالته كتب وكتب كتبت يعني اعني منهم رفعه
WORDS
# Words that are never part of a name: a stretch holding one is the text of the hadith, not a narrator
NARRATOR_NON_NAME_WORDS = narrator_word_list(<<~WORDS)
  يا له لها به بها هذا هذه ذلك هو هي هم لم لا الا ان اذا اذ حين حتى كل نعم اي لقد انما
  تعالى تبارك وتعالى صلوات فان فقد اني انا انت انك
WORDS
# The first word of a stretch that names no one: a relative named by a pronoun, someone unnamed, a group
NARRATOR_UNNAMED_FIRST_WORDS = narrator_word_list(<<~WORDS)
  ابيه ابيهما ابيهم ابوه اباه جده جدهما امه اخيه اخاه اخوه عمه خاله ابنه ابنته
  رجل رجلا رجال امراه غير بعض عده احدهما احدهم احدهن جماعه اصحابنا اصحابه شيخ شيخا
  مولى غيره غيرهما غيرهم نفر قوم الذي الله
WORDS
# Relatives named by a pronoun before a name keep the name: أُمِّهِ فَاطِمَةَ بِنْتِ الْحُسَيْنِ → فاطمة بنت الحسين
NARRATOR_RELATIVE_WORDS = narrator_word_list('ابيه ابوه اباه جده امه اخيه اخاه اخوه عمه خاله ابنه ابنته')
# Words after which the name goes on: بْنِ، أَبِي، عَبْدِ … (no new narrator starts right after them)
NARRATOR_JOINING_WORDS = narrator_word_list('بن ابن بنت ابي ابو ابا ام عبد ذي ذو ذا')
# A stretch longer than this is not one name: the chain was not cut right, and it is left plain
NARRATOR_MAX_WORDS = 8
# وَ written onto the first word of the next narrator: وَزُرَارَةَ، وَالْحُسَيْنِ
JOINED_WAW_PATTERN = /\A(و[\u064B-\u0652]*)(?=\p{Arabic})/

def narrator_word_letters(word)
  name_word_key(word)
end

# Does a name end with the stretch so far (not after بْنِ، أَبِي، عَبْدِ …)?
def name_complete?(segment_letters)
  segment_letters.any? && !NARRATOR_JOINING_WORDS.include?(segment_letters.last)
end

# A word after a complete name that starts with وَ is the next narrator joined by وَ: مُحَمَّدِ بْنِ مُسْلِمٍ
# وَالْحُسَيْنِ، أَبُو بَصِيرٍ وَزُرَارَةَ (وَاقِدٍ after بْنِ is a name of its own: الْهَيْثَمِ بْنِ وَاقِدٍ)
# (غَيْرِ وَاحِدٍ "more than one" names no one and is not cut)
def joined_waw_narrator?(letters, segment_letters)
  name_complete?(segment_letters) && !NARRATOR_UNNAMED_FIRST_WORDS.include?(segment_letters.first) &&
    letters.start_with?('و') && letters.length >= 4
end

# A kunya after a complete name starts a new narrator even without a link: سَأَلَ لَيْثٌ اَلْمُرَادِيُّ أَبَا عَبْدِ اَللَّهِ
def kunya_starts_narrator?(letters, segment_letters)
  KUNYA_FIRST_WORDS.include?(letters) && name_complete?(segment_letters)
end

# لِ before a name after a complete name is the person spoken to, not part of the name:
# إِبْرَاهِيمُ بْنُ أَبِي مَحْمُودٍ لِلرِّضَا، إِسْمَاعِيلُ الْجُعْفِيُّ لِأَبِي جَعْفَرٍ
def addressee_word?(letters, segment_letters)
  name_complete?(segment_letters) && letters.match?(/\Aل(ل|اب|ا)/)
end

# The narrators of a chain as [first token index, number of tokens] of the chain's words, in order.
# tokens: the chain's words with their punctuation split off, [leading, word, trailing]. A وَ joined to the first
# word of a narrator is moved into that word's leading part, so it stays outside the narrator's name and link.
def narrator_spans(tokens)
  spans = []
  segment = []
  in_brackets = false
  skip_to_link = false
  close = lambda do
    spans << segment.dup unless segment.empty?
    segment.clear
  end

  tokens.each_with_index do |(leading, word, trailing), index|
    letters = narrator_word_letters(word)
    # the honorific in brackets: (عَلَيْهِ السَّلام), ( عليه السلام )
    if in_brackets || leading.include?('(')
      close.call
      in_brackets = !trailing.include?(')') && !word.include?(')')
      skip_to_link = true
      next
    end
    # after a link or a verb that introduces a name a narrator may follow; after any other stop word the words
    # up to the next link are the text of the hadith (فِي الرَّجُلِ …), not a narrator
    if word.empty? || NARRATOR_LINK_WORDS.include?(letters) || NARRATOR_STOP_WORDS.include?(letters)
      close.call
      skip_to_link = !(NARRATOR_LINK_WORDS.include?(letters) || NARRATOR_INTRODUCING_WORDS.include?(letters))
      next
    end
    next if skip_to_link

    segment_letters = segment.map { |token_index| narrator_word_letters(tokens[token_index][1]) }
    if addressee_word?(letters, segment_letters)
      close.call
      skip_to_link = true
      next
    elsif joined_waw_narrator?(letters, segment_letters)
      close.call
      waw = word[JOINED_WAW_PATTERN, 1]
      tokens[index] = [leading + waw, word.delete_prefix(waw), trailing] if waw
    elsif kunya_starts_narrator?(letters, segment_letters) || (NARRATOR_RELATIVE_WORDS.include?(letters) && segment.any?)
      close.call
    end
    segment << index
    close.call if trailing.match?(/[،,:؛.]/)
  end
  close.call

  spans.filter_map { |indices| narrator_span(tokens, indices) }
end

# One stretch of a chain as [first index, length] of the narrator it names, or nil when it names no one
def narrator_span(tokens, indices)
  letters = indices.map { |index| narrator_word_letters(tokens[index][1]) }
  # أُمِّهِ فَاطِمَةَ … / أَخِيهِ مُوسَى …: the relative is left out, the name kept
  if NARRATOR_RELATIVE_WORDS.include?(letters.first) && letters.length > 1
    indices = indices.drop(1)
    letters = letters.drop(1)
  end
  return nil if NARRATOR_UNNAMED_FIRST_WORDS.include?(letters.first)
  return nil if letters.length > NARRATOR_MAX_WORDS || letters.any? { |word_letters| word_letters.length < 2 }
  return nil if letters.any? { |word_letters| NARRATOR_NON_NAME_WORDS.include?(word_letters) }
  # a name does not end in بن / أبي / عبد
  return nil if NARRATOR_JOINING_WORDS.include?(letters.last)

  [indices.first, indices.length]
end

# The kunya as أبو at the start of a name and أبي inside it, بن inside a name, عبد split from the word after it
# (عبدالله، عبدالكريم); words given by to_key, written back by kunya_word / ibn_word / the word itself
def normalize_name_words(words, to_key, first_kunya, inner_kunya, ibn)
  words.each_with_index.map do |word, index|
    key = to_key.call(word)
    if KUNYA_FIRST_WORDS.include?(key)
      index.zero? ? first_kunya : inner_kunya
    elsif index.positive? && IBN_WORDS.include?(key)
      ibn
    else
      word
    end
  end.join(' ').gsub(/(?<=\A| )عبد(?=ال)/, 'عبد ')
end

# The key of a narrator's name: the bare letters of its words, the kunya and بن unified, عبدالله split
def narrator_key(words)
  normalize_name_words(words.map { |word| name_word_key(word) }, ->(key) { key }, 'ابو', 'ابي', 'بن')
end

# How a narrator's name is shown: its words without vowels (hamza seats as written), the kunya as أبو at the
# start and أبي inside, بن inside a name
def narrator_display_form(words)
  plain = words.map { |word| word.gsub(/[\u064B-\u065F\u0670\u0640\u06E1\u200C\u200F]/, '').tr('ٱیک', 'ايك') }
  normalize_name_words(plain, ->(word) { name_word_key(word) }, 'أبو', 'أبي', 'بن').gsub('اللّه', 'الله')
end

# The tokens of a chain: its words with their punctuation split off
def chain_tokens(isnad)
  isnad.split(/\s+/).reject(&:empty?).map { |token| split_word_punctuation(token) }
end

# The narrators of a chain as { start index => [length, key, written words] }
def chain_narrators(tokens)
  narrator_spans(tokens).to_h do |start, length|
    words = tokens[start, length].map { |_, word, _| word }
    [start, [length, narrator_key(words), words]]
  end
end

# Every narrator of the books, known by key: the name shown on their page (the curated name when the whole
# stretch is one, else the most frequent spelling) and their place in each chain
class NarratorDirectory
  def initialize
    @spellings = Hash.new { |spellings, key| spellings[key] = Hash.new(0) }
    @curated = {}
  end

  # Count the spellings of the narrators of one chain (a first pass over all chains)
  def add_chain(isnad)
    chain_narrators(chain_tokens(isnad)).each_value do |_, key, words|
      @spellings[key][narrator_display_form(words)] += 1
      matches = find_name_matches(words)
      @curated[key] = matches[0][1] if matches[0] && matches[0][0] == words.length
    end
  end

  # The page name of a narrator
  def name_for(key)
    @names ||= begin
      names = {}
      @spellings.each do |narrator_key, spellings|
        names[narrator_key] = @curated[narrator_key] || spellings.max_by { |spelling, count| [count, spelling] }.first
      end
      names
    end
    @names[key]
  end
end

# A chain of narrators as html with every narrator linked to their page; the other words stay plain.
# Returns [html, narrator names in order].
def link_chain_narrators(isnad, directory)
  tokens = chain_tokens(isnad)
  narrators = chain_narrators(tokens)
  names = []
  pieces = []
  index = 0
  while index < tokens.length
    if (narrator = narrators[index])
      length, key, = narrator
      name = directory.name_for(key)
      names << name
      pieces << name_link_html(name, tokens[index, length])
      index += length
    else
      leading, word, trailing = tokens[index]
      pieces << escape_html(leading + word + trailing)
      index += 1
    end
  end
  [pieces.join(' '), names]
end
