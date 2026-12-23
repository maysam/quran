#!/usr/bin/env ruby
# Tests for the narrators of the chains of narrators (lib/narrators.rb)
# Run with: ruby scripts/test_narrators.rb

require 'test/unit'
require_relative '../lib/books'

class TestNarrators < Test::Unit::TestCase
  # the display names of the narrators of a chain, in order
  def narrators_of(isnad)
    chain_narrators(chain_tokens(isnad)).values.map { |_, _, words| narrator_display_form(words) }
  end

  def keys_of(isnad)
    chain_narrators(chain_tokens(isnad)).values.map { |_, key, _| key }
  end

  def test_a_chain_is_cut_at_every_an
    assert_equal ['علي بن إبراهيم', 'ابن أبي عمير', 'معاوية بن عمار', 'أبو عبد الله'],
                 narrators_of('عَلِيُّ بْنُ إِبْرَاهِيمَ عَنْ أَبِيهِ عَنِ ابْنِ أَبِي عُمَيْرٍ عَنْ مُعَاوِيَةَ بْنِ عَمَّارٍ عَنْ أَبِي عَبْدِ اللَّهِ (عَلَيْهِ السَّلام) قَالَ')
  end

  def test_abd_allah_stays_one_name
    assert_equal ['محمد بن يحيى', 'عبد الله بن سنان'], narrators_of('مُحَمَّدُ بْنُ يَحْيَى عَنْ عَبْدِ اللَّهِ بْنِ سِنَانٍ قَالَ')
    assert_equal keys_of('عَنْ عَبْدِ اللَّهِ بْنِ سِنَانٍ'), keys_of('عن عبدالله بن سنان')
  end

  def test_commas_cut_a_chain
    assert_equal ['علي بن إبراهيم', 'حماد بن عيسى', 'حريز', 'زرارة', 'أبو جعفر'],
                 narrators_of('عَلِيُّ بْنُ إِبْرَاهِيمَ، عَنْ أَبِيهِ، عَنْ حَمَّادِ بْنِ عِيسى، عَنْ حَرِيزٍ، عَنْ زُرَارَةَ، عَنْ أَبِي جَعْفَرٍ (عليه‌السلام) ، قَالَ:')
  end

  def test_a_joined_waw_starts_the_next_narrator
    assert_equal ['محمد بن مسلم', 'الحسين بن محمد', 'أحمد بن إسحاق'],
                 narrators_of('عَنْ مُحَمَّدِ بْنِ مُسْلِمٍ وَالْحُسَيْنِ بْنِ مُحَمَّدٍ عَنْ أَحْمَدَ بْنِ إِسْحَاقَ')
    assert_equal ['أبو بصير', 'زرارة'], narrators_of('عَنْ أَبِي بَصِيرٍ وَزُرَارَةَ عَنْ')
    # وَاقِدٍ after بْنِ is part of the name
    assert_equal ['الهيثم بن واقد'], narrators_of('عَنِ الْهَيْثَمِ بْنِ وَاقِدٍ عَنْ')
  end

  def test_the_joined_waw_stays_outside_the_link
    directory = NarratorDirectory.new
    isnad = 'عَنْ أَبِي بَصِيرٍ وَزُرَارَةَ قَالَ'
    directory.add_chain(isnad)
    html, names = link_chain_narrators(isnad, directory)
    assert_equal ['أبو بصير', 'زرارة'], names
    assert_include html, "وَ<a href='/names/زرارة/'>زُرَارَةَ</a>"
  end

  def test_people_not_named_have_no_page
    assert_equal ['أحمد', 'عبد العظيم', 'الحسين بن مياح'], narrators_of('أَحْمَدُ عَنْ عَبْدِ الْعَظِيمِ عَنِ الْحُسَيْنِ بْنِ مَيَّاحٍ عَمَّنْ أَخْبَرَهُ قَالَ')
    assert_equal ['أحمد بن محمد بن عيسى', 'أبو داود', 'الحسين بن سعيد', 'محمد بن أبي حمزة', 'أبو عبد الله'],
                 narrators_of('عِدَّةٌ مِنْ أَصْحَابِنَا عَنْ أَحْمَدَ بْنِ مُحَمَّدِ بْنِ عِيسَى وَأَبُو دَاوُدَ جَمِيعاً عَنِ الْحُسَيْنِ بْنِ سَعِيدٍ عَنْ مُحَمَّدِ بْنِ أَبِي حَمْزَةَ عَنْ رَجُلٍ عَنْ أَبِي عَبْدِ الله (عَلَيْهِ الْسَّلام)')
    assert_equal ['الحسن بن محمد'], narrators_of('عَنِ الْحَسَنِ بْنِ مُحَمَّدٍ عَنْ غَيْرِ وَاحِدٍ عَنْ بَعْضِ أَصْحَابِهِ')
  end

  def test_a_relative_before_a_name_keeps_the_name
    assert_equal ['عبد الله بن الحسن', 'فاطمة بنت الحسين بن علي'],
                 narrators_of('عَنْ عَبْدِ الله بْنِ الْحَسَنِ عَنْ أُمِّهِ فَاطِمَةَ بِنْتِ الْحُسَيْنِ بْنِ عَلِيٍّ (عَلَيهِما السَّلام) قَالَ')
    assert_equal ['علي بن جعفر', 'موسى بن جعفر'], narrators_of('وَ رَوَى عَلِيُّ بْنُ جَعْفَرٍ عَنْ أَخِيهِ مُوسَى بْنِ جَعْفَرٍ عَلَيْهِمَا اَلسَّلاَمُ قَالَ:')
  end

  def test_al_faqih_chains
    assert_equal ['سماعة بن مهران', 'أبو عبد الله'], narrators_of('وَ فِي رِوَايَةِ سَمَاعَةَ بْنِ مِهْرَانَ عَنْ أَبِي عَبْدِ اَللَّهِ عَلَيْهِ اَلسَّلاَمُ:')
    assert_equal ['ليث المرادي', 'أبو عبد الله'], narrators_of('وَ سَأَلَ لَيْثٌ اَلْمُرَادِيُّ أَبَا عَبْدِ اَللَّهِ عَلَيْهِ اَلسَّلاَمُ:')
    assert_equal ['الصادق جعفر بن محمد'], narrators_of('وَقَالَ اَلصَّادِقُ جَعْفَرُ بْنُ مُحَمَّدٍ عَلَيْهِ اَلسَّلاَمُ:')
    assert_equal ['المفضل بن عمر الجعفي', 'أبو عبد الله'],
                 narrators_of('وَ رُوِيَ عَنِ اَلْمُفَضَّلِ بْنِ عُمَرَ اَلْجُعْفِيِّ قَالَ سَمِعْتُ أَبَا عَبْدِ اَللَّهِ عَلَيْهِ اَلسَّلاَمُ يَقُولُ:')
  end

  def test_the_honorific_is_no_narrator
    assert_equal ['رسول الله'], narrators_of('عَنْ رَسُولِ اللَّهِ صلى الله عليه وآله قَالَ')
    assert_equal ['رسول الله'], narrators_of('عَنْ رَسُولِ اللَّهِ صلى الله عليه و آله قَالَ')
  end

  def test_the_text_after_a_chain_is_no_narrator
    assert_equal ['سماعة'], narrators_of('عَنْ سَمَاعَةَ فِي الرَّجُلِ يَتَزَوَّجُ')
    assert_equal ['إبراهيم بن أبي محمود'], narrators_of('عَنْ إِبْرَاهِيمَ بْنِ أَبِي مَحْمُودٍ لِلرِّضَا')
  end

  def test_every_spelling_joins_one_narrator
    assert_equal keys_of('عَنْ أَبِي بَصِيرٍ'), keys_of('أَبُو بَصِيرٍ قَالَ')
    assert_equal keys_of('عَنْ مُحَمَّدِ بْنِ أَبِي عُمَيْرٍ'), keys_of('مُحَمَّدُ بْنُ أَبِي عُمَيْرٍ قَالَ')
    assert_equal keys_of('عَنْ إِسْحَاقَ بْنِ عَمَّارٍ'), keys_of('عن اسحاق ابن عمار')
  end

  def test_a_narrator_in_the_curated_list_is_that_name
    directory = NarratorDirectory.new
    directory.add_chain('عَنِ ابْنِ أَبِي عُمَيْرٍ عَنْ أَبِي عَبْدِ اللَّهِ (عَلَيْهِ السَّلام)')
    _, names = link_chain_narrators('عَنِ ابْنِ أَبِي عُمَيْرٍ عَنْ أَبِي عَبْدِ اللَّهِ (عَلَيْهِ السَّلام)', directory)
    assert_equal ['ابن أبي عمير', 'أبو عبد الله'], names
  end

  def test_the_most_frequent_spelling_names_the_page
    directory = NarratorDirectory.new
    2.times { directory.add_chain('عَنْ إِسْحَاقَ بْنِ عَمَّارٍ') }
    directory.add_chain('عن اسحاق ابن عمار')
    _, names = link_chain_narrators('عن اسحاق ابن عمار', directory)
    assert_equal ['إسحاق بن عمار'], names
  end

  def test_a_listed_chain_shows_the_start_of_its_hadith
    short = chain_listing_html('<a>زرارة</a>', ['قَالَ: نَعَمْ.'], '/kafi/1/2/')
    # every word links to its root, as on the hadith's page
    assert_include short, '<span class="chain-text">'
    assert_include short, "<a href='/words/"
    assert_include short, '>قَالَ</a>:'
    assert_not_include short, '<details'

    # up to 50 words the hadith is shown whole
    fifty = chain_listing_html('<a>زرارة</a>', [Array.new(50) { |index| "كلمة#{index}" }.join(' ')], '/kafi/1/2/')
    assert_include fifty, 'كلمة</a>49</span>'
    assert_not_include fifty, '<details'

    long_lines = [Array.new(51) { |index| "كلمة#{index}" }.join(' ')]
    long = chain_listing_html('<a>زرارة</a>', long_lines, '/kafi/1/2/')
    assert_include long, '<span class="chain-preview"><a href='
    assert_include long, 'كلمة</a>19 …</span>'
    assert_not_include long, '</a>20'
    assert_include long, '<details class="chain-more" data-src="/kafi/1/2/">'
  end
end
