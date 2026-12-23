#!/usr/bin/env ruby
# Tests for the repairs of the downloaded texts (lib/source_repairs.rb)
# Run with: ruby scripts/test_source_repairs.rb

require 'test/unit'
require_relative '../lib/books'

class TestSourceRepairs < Test::Unit::TestCase
  def test_a_broken_word_is_repaired
    text = "عَنْ مَنْصُورِ بْنِ يُونُ\uFFFD\uFFFDَ عَنْ إِسْحَاقَ"
    assert_equal 'عَنْ مَنْصُورِ بْنِ يُونُسَ عَنْ إِسْحَاقَ', repair_source_text('kafi', 4, 115, text)
  end

  def test_other_texts_are_unchanged
    assert_equal 'عَنْ أَبِيهِ', repair_source_text('kafi', 4, 116, 'عَنْ أَبِيهِ')
  end

  def test_every_repair_puts_one_character_in_place_of_two_replacement_characters
    SOURCE_TEXT_REPAIRS.each_value do |repairs|
      repairs.each do |place, (broken, repaired)|
        assert_equal broken.length - 1, repaired.length, place.inspect
        assert_not_include repaired, "\uFFFD", place.inspect
      end
    end
  end

  def test_no_loaded_hadith_has_broken_characters
    %w[kafi.json.gz faqih.json.gz].each do |file_name|
      load_source(file_name)['volumes'].each do |volume|
        volume['hadiths'].each do |hadith|
          assert_not_include hadith['arabicText'], "\uFFFD", "#{file_name} #{volume['volume']}/#{hadith['id']}"
        end
      end
    end
  end
end
