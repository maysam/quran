#!/usr/bin/env ruby
# Tests for the splitting of long texts into short lines (lib/text_units.rb)
# Run with: ruby scripts/test_text_units.rb

require 'test/unit'
require_relative '../lib/text_units'

class TestTextUnits < Test::Unit::TestCase
  # --- Quran verses -------------------------------------------------------------------------

  def test_verse_breaks_after_permitted_preferred_and_required_stops
    words = %w[مِنَ ٱلۡمَسِّۚ ذَ ٰ⁠لِكَ بِأَنَّهُمۡ قَالُوۤا۟ ٱلرِّبَوٰا۟ۗ وَأَحَلَّ قَوۡلُهُمۡۘ إِنَّا]
    assert_equal [%w[مِنَ ٱلۡمَسِّۚ], %w[ذَ ٰ⁠لِكَ بِأَنَّهُمۡ قَالُوۤا۟ ٱلرِّبَوٰا۟ۗ], %w[وَأَحَلَّ قَوۡلُهُمۡۘ], %w[إِنَّا]],
                 split_verse_lines(words)
  end

  def test_verse_does_not_break_at_continue_preferred_or_paired_marks
    words = %w[لَا رَیۡبَۛ فِیهِۛ هُدࣰى بِهِۦۖ وَمَا]
    assert_equal [words], split_verse_lines(words)
  end

  def test_verse_ending_with_a_mark_has_no_empty_line
    assert_equal [%w[أَحَدٌ وَلَدࣰاۚ]], split_verse_lines(%w[أَحَدٌ وَلَدࣰاۚ])
  end

  def test_verse_lines_work_on_word_links
    links = ["<a href='/words/مسس/'>ٱلۡمَسِّۚ</a>", "<a href='/words/ذلك/'>ذَ ٰ⁠لِكَ</a>"]
    assert_equal [[links[0]], [links[1]]], split_verse_lines(links)
  end

  # --- Nahj al-Balagha ----------------------------------------------------------------------

  def test_sentences_break_at_sentence_end_only
    text = 'وَوَتَّدَ بِالصُّخُورِ مَيَدَانَ أَرْضِهِ. أَوَّلُ الدِّينِ مَعْرِفَتُهُ، وَكَمَالُ مَعْرِفَتِهِ التَّصْدِيقُ بِهِ؛ فَمَنْ قَالَ عَلَامَ؟ فَقَدْ أَخْلَى مِنْهُ: كَائِنٌ!'
    assert_equal ['وَوَتَّدَ بِالصُّخُورِ مَيَدَانَ أَرْضِهِ.',
                  'أَوَّلُ الدِّينِ مَعْرِفَتُهُ، وَكَمَالُ مَعْرِفَتِهِ التَّصْدِيقُ بِهِ؛ فَمَنْ قَالَ عَلَامَ؟',
                  'فَقَدْ أَخْلَى مِنْهُ: كَائِنٌ!'],
                 split_sentences(text)
  end

  def test_sentences_break_at_new_paragraph
    assert_equal ['الْحَمْدُ لِلَّهِ', 'أَمَّا بَعْدُ'], split_sentences("الْحَمْدُ لِلَّهِ\nأَمَّا بَعْدُ")
  end

  def test_sentence_end_before_closing_quote
    assert_equal ['قَالَ «لاَ بَأْسَ بِهِ.»', 'وَ سُئِلَ'], split_sentences('قَالَ «لاَ بَأْسَ بِهِ.» وَ سُئِلَ')
  end

  # --- hadith ---------------------------------------------------------------------------------

  def test_hadith_number_is_taken_from_its_start
    assert_equal [5, 'وَعَنْهُ عَنْ أَحْمَدَ'], split_hadith_number('5ـ وَعَنْهُ عَنْ أَحْمَدَ')
    assert_equal [19, 'أَحْمَدُ'], split_hadith_number('19- أَحْمَدُ')
    assert_equal [nil, 'وَ قَالَ'], split_hadith_number('وَ قَالَ')
  end

  def test_isnad_ends_with_speech_verb_after_the_imam
    hadith = split_hadith('6ـ أَحْمَدُ بْنُ إِدْرِيسَ عَنْ إِسْحَاقَ بْنِ عَمَّارٍ عَنْ أَبِي عَبْدِ الله (عَلَيْهِ السَّلام) قَالَ مَنْ كَانَ عَاقِلاً كَانَ لَهُ دِينٌ.')
    assert_equal 6, hadith[:number]
    assert_equal 'أَحْمَدُ بْنُ إِدْرِيسَ عَنْ إِسْحَاقَ بْنِ عَمَّارٍ عَنْ أَبِي عَبْدِ الله (عَلَيْهِ السَّلام) قَالَ', hadith[:isnad]
    assert_equal ['مَنْ كَانَ عَاقِلاً كَانَ لَهُ دِينٌ.'], hadith[:lines]
  end

  def test_isnad_with_spaced_honorific
    hadith = split_hadith('عَلِيٌّ عَنْ أَبِيهِ عَنْ أَبِي عَبْدِ اللَّهِ ( عليه السلام ) قَالَ أَقِرُّوا الْحَارَّ حَتَّى يَبْرُدَ .')
    assert_equal 'عَلِيٌّ عَنْ أَبِيهِ عَنْ أَبِي عَبْدِ اللَّهِ ( عليه السلام ) قَالَ', hadith[:isnad]
  end

  def test_isnad_ends_at_colon_as_in_al_faqih
    hadith = split_hadith('وَقَالَ اَلصَّادِقُ جَعْفَرُ بْنُ مُحَمَّدٍ عَلَيْهِ اَلسَّلاَمُ: «كُلُّ مَاءٍ طَاهِرٌ إِلاَّ مَا عَلِمْتَ أَنَّهُ قَذِرٌ.')
    assert_equal 'وَقَالَ اَلصَّادِقُ جَعْفَرُ بْنُ مُحَمَّدٍ عَلَيْهِ اَلسَّلاَمُ:', hadith[:isnad]
    assert_equal ['«كُلُّ مَاءٍ طَاهِرٌ إِلاَّ مَا عَلِمْتَ أَنَّهُ قَذِرٌ.'], hadith[:lines]
  end

  def test_isnad_ends_with_the_last_narrator_who_speaks
    hadith = split_hadith('5ـ وَعَنْهُ عَنْ أَحْمَدَ بْنِ مُحَمَّدٍ عَنِ الْحَسَنِ بْنِ الْجَهْمِ قَالَ قُلْتُ لابِي الْحَسَنِ (عَلَيْهِ السَّلام) إِنَّ عِنْدَنَا قَوْماً فَقَالَ لَيْسَ أُولَئِكَ مِمَّنْ عَاتَبَ الله.')
    assert_equal 'وَعَنْهُ عَنْ أَحْمَدَ بْنِ مُحَمَّدٍ عَنِ الْحَسَنِ بْنِ الْجَهْمِ قَالَ', hadith[:isnad]
    assert_equal ['قُلْتُ لابِي الْحَسَنِ (عَلَيْهِ السَّلام) إِنَّ عِنْدَنَا قَوْماً', 'فَقَالَ لَيْسَ أُولَئِكَ مِمَّنْ عَاتَبَ الله.'],
                 hadith[:lines]
  end

  def test_isnad_ends_with_the_imam_when_no_speech_verb_follows
    hadith = split_hadith('عَلِيٌّ عَنِ السَّكُونِيِّ عَنْ أَبِي عَبْدِ اللَّهِ ( عليه السلام ) أَنَّ أَمِيرَ الْمُؤْمِنِينَ كَانَ يَقُولُ.')
    assert_equal 'عَلِيٌّ عَنِ السَّكُونِيِّ عَنْ أَبِي عَبْدِ اللَّهِ ( عليه السلام )', hadith[:isnad]
    assert_equal ['أَنَّ أَمِيرَ الْمُؤْمِنِينَ كَانَ يَقُولُ.'], hadith[:lines]
  end

  def test_hadith_without_chain_keeps_all_its_text
    hadith = split_hadith('وَ سَأَلَ عَمَّارٌ أَبَا عَبْدِ اَللَّهِ عَنِ اَلْقَيْءِ يُصِيبُ اَلثَّوْبَ فَقَالَ «لاَ بَأْسَ بِهِ.')
    assert_nil hadith[:isnad]
    assert_equal ['وَ سَأَلَ عَمَّارٌ أَبَا عَبْدِ اَللَّهِ عَنِ اَلْقَيْءِ يُصِيبُ اَلثَّوْبَ', 'فَقَالَ «لاَ بَأْسَ بِهِ.'], hadith[:lines]
  end

  def test_speaker_change_needs_a_few_words_before_it
    # «وَ سُئِلَ» and «قُلْتُ لَهُ» are two words: no new line before فَقَالَ / قَالَ; in «قُلْتُ لَهُ ثُمَّ» the
    # ثُمَّ belongs to the قَالَ after it, which leaves two words again
    hadith = split_hadith('وَ سُئِلَ فَقَالَ نَعَمْ قُلْتُ لَهُ قَالَ لاَ قُلْتُ لَهُ ثُمَّ قَالَ نَعَمْ.')
    assert_equal ['وَ سُئِلَ فَقَالَ نَعَمْ', 'قُلْتُ لَهُ قَالَ لاَ', 'قُلْتُ لَهُ ثُمَّ قَالَ نَعَمْ.'], hadith[:lines]
  end

  def test_glued_thumma_is_separated
    # the source sometimes lost the space before ثُمَّ: مِنْ بَعْدِهِثُمَّ تَلَا
    assert_equal 'مِنْ بَعْدِهِ ثُمَّ تَلَا', separate_glued_words('مِنْ بَعْدِهِثُمَّ تَلَا')
    assert_equal 'ذَلِكَ ثُمَّ، قَالَ', separate_glued_words('ذَلِكَثُمَّ، قَالَ')
    # words that really end in ثم stay whole
    %w[إِثْمَ الْهَيْثَمِ فَثَمَّ وَثَمَّ ثُمَّ يَأْثَمُ].each { |word| assert_equal word, separate_glued_words(word) }
    assert_equal ['يَوْمٍ ثُمَّ مَاتَ.'], split_sentences('يَوْمٍثُمَّ مَاتَ.')
  end

  def test_window_around_highlighted_word_keeps_links_whole
    words = (1..30).map { |number| "<a href='/words/w#{number}/'>w#{number}</a>" }
    words[15] = "<a href='/words/x/'><span class=\"word-highlight\">x</span></a>"
    words[3] = "«<a href='/names/أبو-عبد-الله/'>أَبِي عَبْدِ الله</a>»"
    window = html_word_window(words.join(' '), 2)
    assert_equal "… #{words[13..17].join(' ')} …", window
    # short lines and lines whose highlight is near an edge are not cut there
    near_start = words.dup
    near_start[15] = "<a href='/words/x/'>x</a>"
    near_start[2] = "<a href='/words/w3/'><span class=\"word-highlight\">w3</span></a>"
    assert_equal near_start.first(6).join(' ') + ' …', html_word_window(near_start.join(' '), 3)
    assert_equal words[0..4].join(' '), html_word_window(words[0..4].join(' '), 10)
  end

  def test_connective_before_speaker_change_starts_the_new_line
    # ثُمَّ and a separate وَ / فَ open the new turn with its قَالَ, they never end the line before it
    hadith = split_hadith('رَفَعَ يَدَهُ إِلَى السَّمَاءِ ثُمَّ قَالَ اللَّهُمَّ احْفَظْنِي وَأَعُوذُ بِكَ مِنْ شَرِّهِ وَ قَالَ نَعَمْ')
    assert_equal ['رَفَعَ يَدَهُ إِلَى السَّمَاءِ', 'ثُمَّ قَالَ اللَّهُمَّ احْفَظْنِي وَأَعُوذُ بِكَ مِنْ شَرِّهِ', 'وَ قَالَ نَعَمْ'],
                 hadith[:lines]
  end

  # --- punctuation around words -------------------------------------------------------------

  def test_punctuation_is_split_from_words
    assert_equal ['«', 'لاَ', ''], split_word_punctuation('«لاَ')
    assert_equal ['', 'مِنْهُ', '.»'], split_word_punctuation('مِنْهُ.»')
    assert_equal ['', 'مَعْرِفَتُهُ', '،'], split_word_punctuation('مَعْرِفَتُهُ،')
    assert_equal ['(', 'عَلَيْهِ', ''], split_word_punctuation('(عَلَيْهِ')
    assert_equal ['', 'السَّلام', ')'], split_word_punctuation('السَّلام)')
    assert_equal ['', 'أَرْضِهِ', '.'], split_word_punctuation('أَرْضِهِ.')
  end

  def test_punctuation_alone_has_no_word
    assert_equal [')', '', ''], split_word_punctuation(')')
    assert_equal ['.', '', ''], split_word_punctuation('.')
  end
end
