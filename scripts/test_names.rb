#!/usr/bin/env ruby
# Tests for names of several words (lib/names.rb)
# Run with: ruby scripts/test_names.rb

require 'test/unit'
require_relative '../lib/names'

class TestNames < Test::Unit::TestCase
  def names_in(text)
    find_name_matches(text.split).values.map(&:last)
  end

  def test_kunya_in_every_case_joins_one_name
    assert_equal ['أبو عبد الله'], names_in('قَالَ أَبُو عَبْدِ اللَّهِ')
    assert_equal ['أبو عبد الله'], names_in('سَأَلْتُ أَبَا عَبْدِ اللهِ')
    assert_equal ['أبو عبد الله'], names_in('عَنْ أَبِي عَبْدِ اَللَّهِ عَلَيْهِ اَلسَّلاَمُ')
    assert_equal ['أبو عبد الله'], names_in('عَنْ أَبِي عَبْدِاللَّهِ')
  end

  def test_prefix_on_the_first_word
    assert_equal ['أبو الحسن'], names_in('قُلْتُ لابِي الْحَسَنِ')
    assert_equal ['أبو جعفر'], names_in('وَلِأَبِي جَعْفَرٍ')
    assert_equal ['أمير المؤمنين'], names_in('وَقَالَ أَمِيرُ الْمُؤْمِنِينَ')
    assert_equal ['رسول الله'], names_in('فَقَالَ لِرَسُولِ اللَّهِ')
  end

  def test_names_in_the_uthmani_quran
    assert_equal ['رسول الله'], names_in('مُّحَمَّدࣱ رَّسُولُ ٱللَّهِۚ')
    assert_equal ['بنو إسرائيل'], names_in("یَـٰبَنِیۤ إِسۡرَ\u200A\u0670\u2060ۤءِیلَ ٱذۡكُرُوا۟")
    assert_equal ['ذو القرنين'], names_in('عَن ذِی ٱلۡقَرۡنَیۡنِۖ')
    assert_equal ['أبو لهب'], names_in('تَبَّتۡ یَدَاۤ أَبِی لَهَبࣲ وَتَبَّ')
  end

  def test_longest_name_wins
    assert_equal ['علي بن أبي طالب'], names_in('عَلِيُّ بْنُ أَبِي طَالِبٍ')
    assert_equal ['ابن أبي عمير'], names_in('عَنِ ابْنِ أَبِي عُمَيْرٍ')
    assert_equal ['ابن أبي عمير'], names_in('مُحَمَّدِ بْنِ أَبِي عُمَيْرٍ')
  end

  def test_a_kunya_after_ibn_is_the_fathers_name
    assert_equal [], names_in('أَحْمَدُ بْنُ أَبِي عَبْدِ اللَّهِ')
  end

  def test_my_father_is_not_a_name
    assert_equal [], names_in('بِأَبِي أَنْتَ وَأُمِّي')
    # عَلَى is the preposition, not the name علي
    assert_equal ['أبو عبد الله'], names_in('دَخَلْتُ أَنَا وَأَبِي عَلَى أَبِي عَبْدِ اللَّهِ')
  end

  def test_single_words_of_a_name_are_not_names
    assert_equal [], names_in('رَسُولٌ مِنَ اللَّهِ')
    assert_equal [], names_in('وَاللَّهِ مَا أَمِيرُ')
  end

  def test_name_url_and_highlight
    assert_equal '/names/أبو-عبد-الله/', name_url('أبو عبد الله')
    html = "<a href='/names/أبو-عبد-الله/'>أَبِي عَبْدِ اللَّهِ</a> <a href='/words/قول/'>قَالَ</a>"
    assert_equal "<a href='/names/أبو-عبد-الله/'><span class=\"word-highlight\">أَبِي عَبْدِ اللَّهِ</span></a> <a href='/words/قول/'>قَالَ</a>",
                 highlight_name_in_html(html, 'أبو عبد الله')
  end
end
