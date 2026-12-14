#!/usr/bin/env ruby
# Test suite for strip_arabic_diacritics (diacritics only) and remove_arabic_diacritics
# (prefixes and postfixes stripped, root found from the word's weight)
# Run with: ruby test_remove_arabic_diacritics.rb

require 'test/unit'
require_relative '../lib/arabic_utils'

class TestRemoveArabicDiacritics < Test::Unit::TestCase

  def test_remove_basic_diacritics
    # Test basic diacritical marks removal
    input = "بِسْمِ اللَّهِ الرَّحْمَـٰنِ الرَّحِيمِ"
    expected = "بسم الله رحمان رحيم"
    result = strip_arabic_diacritics(input)
    assert_equal(expected, result, "Should remove basic diacritics from Bismillah")
  end

  def test_remove_fathatan
    input = "مَنْ"
    expected = "من"
    result = strip_arabic_diacritics(input)
    assert_equal(expected, result, "Should remove fathatan (ً)")
  end

  def test_remove_dammatan
    input = "مٌنْ"
    expected = "من"
    result = strip_arabic_diacritics(input)
    assert_equal(expected, result, "Should remove dammatan (ٌ)")
  end

  def test_remove_kasratan
    input = "مٍنْ"
    expected = "من"
    result = strip_arabic_diacritics(input)
    assert_equal(expected, result, "Should remove kasratan (ٍ)")
  end

  def test_remove_fatha
    input = "بَبْ"
    expected = "بب"
    result = strip_arabic_diacritics(input)
    assert_equal(expected, result, "Should remove fatha (َ)")
  end

  def test_remove_damma
    input = "بُبْ"
    expected = "بب"
    result = strip_arabic_diacritics(input)
    assert_equal(expected, result, "Should remove damma (ُ)")
  end

  def test_remove_kasra
    input = "بِبْ"
    expected = "بب"
    result = strip_arabic_diacritics(input)
    assert_equal(expected, result, "Should remove kasra (ِ)")
  end

  def test_remove_shadda
    input = "مُتَّعَلِّمْ"
    expected = "متعلم"
    result = strip_arabic_diacritics(input)
    assert_equal(expected, result, "Should remove shadda (ّ)")
  end

  def test_remove_sukun
    input = "مَنْ"
    expected = "من"
    result = strip_arabic_diacritics(input)
    assert_equal(expected, result, "Should remove sukun (ْ)")
  end

  def test_remove_tatweel
    input = "مـــدِينَةْ"
    expected = "مدينة"
    result = strip_arabic_diacritics(input)
    assert_equal(expected, result, "Should remove tatweel/kashida (ـ)")
  end

  def test_remove_superscript_alef
    input = "لِلّٰهِ"
    expected = "لله"
    result = strip_arabic_diacritics(input)
    assert_equal(expected, result, "Should remove superscript alef (ٰ)")
  end

  def test_remove_multiple_diacritics
    input = "بِسْمِ اللَّهِ الرَّحْمَـٰنِ الرَّحِيمِ"
    expected = "بسم الله رحمان رحيم"
    result = strip_arabic_diacritics(input)
    assert_equal(expected, result, "Should handle multiple diacritics in complex text")
  end

  def test_preserve_arabic_characters
    input = "مرحبا"
    expected = "مرحبا"
    result = strip_arabic_diacritics(input)
    assert_equal(expected, result, "Should preserve Arabic characters without diacritics")
  end

  def test_empty_string
    input = ""
    expected = ""
    result = strip_arabic_diacritics(input)
    assert_equal(expected, result, "Should handle empty string")
  end

  def test_no_diacritics
    input = "الله"
    expected = "الله"
    result = strip_arabic_diacritics(input)
    assert_equal(expected, result, "Should not modify text without diacritics")
  end

  def test_mixed_text_with_diacritics
    input = "السَّلامُ عَلَيْكُمْ"
    expected = "سلام عليكم"
    result = strip_arabic_diacritics(input)
    assert_equal(expected, result, "Should handle mixed text with spaces and diacritics")
  end

  def test_quranic_verse_example
    input = "ٱلْحَمْدُ لِلَّهِ رَبِّ ٱلْعَـٰلَمِينَ"
    expected = "حمد لله رب عالمين"
    result = strip_arabic_diacritics(input)
    assert_equal(expected, result, "Should handle Quranic verse with various diacritics")
  end

  def test_complex_quranic_text
    input = "وَٱللَّهُ خَلَقَ كُلَّ دَابَّةٍ مِّن مَّاءٍ ۖ فَمِنْهُم مَّن يَمْشِي عَلَىٰ بَطْنِهِۦ وَمِنْهُم مَّن يَمْشِي عَلَىٰ رِجْلَيْنِ وَمِنْهُم مَّن يَمْشِي عَلَىٰ أَرْبَعٍ ۚ يَخْلُقُ ٱللَّهُ مَا يَشَاءُ ۚ إِنَّ ٱللَّهَ عَلَىٰ كُلِّ شَيْءٍ قَدِيرٌ"
    expected = "والله خلق كل دابة من ماء  فمنهم من يمشي على بطنه ومنهم من يمشي على رجلين ومنهم من يمشي على أربع  يخلق الله ما يشاء  إن الله على كل شيء قدير"
    result = strip_arabic_diacritics(input)
    assert_equal(expected, result, "Should handle complex Quranic verse with extensive diacritics")
  end

  def test_only_diacritics
    input = "َُِّْٰـًٌٍ"
    expected = ""
    result = strip_arabic_diacritics(input)
    assert_equal(expected, result, "Should remove all diacritics leaving empty string")
  end

  def test_unicode_ranges_covered
    # Test some characters from the unicode ranges in the method
    input = "ت\u0615\u0653"  # maddah above + maddah below (rare)
    result = strip_arabic_diacritics(input)
    assert_equal("ت", result, "Should handle characters from unicode ranges")
  end

  def test_combining_diacritics
    # Test combining diacritical marks (unicode ranges 0300-036F, etc.)
    input = "ت\u0301\u0302\u0303"  # Combining acute, circumflex, tilde
    result = strip_arabic_diacritics(input)
    assert_equal("ت", result, "Should remove combining diacritical marks")
  end

  def test_rahman_tatweel_superscript_alef
    # ـٰ (tatweel + superscript alef) should become ا to preserve the long vowel
    # ٱل (alef wasla + lam) → ال (normalized to standard alef + lam), then ال stripped from ≥5-letter words
    input = "ٱلرَّحۡمَـٰنِ"
    result = strip_arabic_diacritics(input)
    assert_equal("رحمان", result, "ٱلرَّحۡمَـٰنِ should become رحمان (ٱل normalized to ال then stripped, ـٰ → ا)")
  end

  def test_strip_al_prefix_long_word
    # ال prefix stripped from words ≥5 letters
    assert_equal("رحمان", strip_arabic_diacritics("الرَّحْمَـٰنِ"), "الرحمن → رحمان")
    assert_equal("رحيم", strip_arabic_diacritics("الرَّحِيمِ"), "الرحيم → رحيم")
    assert_equal("سلام", strip_arabic_diacritics("السَّلَامُ"), "السلام → سلام")
    # ٱل (alef wasla + lam without sukun) should also normalize and strip
    assert_equal("طین", strip_arabic_diacritics("ٱلطِّینِ"), "ٱلطِّینِ should become طین")
  end

  def test_preserve_al_prefix_short_word
    # ال prefix kept on words <5 letters (الله = 4 chars)
    assert_equal("الله", strip_arabic_diacritics("الله"), "الله should be preserved (4 letters)")
  end

  def test_tanwin_alef_yaqeena
    # ۢا (small high noon + alef) is Uthmani tanwin marker, not a root letter
    input = "یَقِینَۢا"
    result = strip_arabic_diacritics(input)
    assert_equal("یقین", result, "یَقِینَۢا should become یقین")
  end

  def test_tanwin_alef_naseeba
    # ࣰا (open fathatan U+08F0 + alef) is Extended Arabic tanwin marker, not a root letter
    # ࣱ (open dammatan U+08F1) is stripped with no trailing alef
    assert_equal("نصیب", strip_arabic_diacritics("نَصِیبࣰا"), "نَصِیبࣰا should become نصیب")
    assert_equal("نصیب", strip_arabic_diacritics("نَصِیبࣱ"),  "نَصِیبࣱ should become نصیب")
  end

  def test_uthmani_alef_lam_sukun
    # ٱلۡ (alef wasla + lam + Quranic sukun) is the Uthmani definite article → strip from words ≥5 letters
    assert_equal("مجیبون", strip_arabic_diacritics("ٱلۡمُجِیبُونَ"), "ٱلۡمُجِیبُونَ should become مجیبون")
    assert_equal("حمد", strip_arabic_diacritics("ٱلْحَمْدُ"), "ٱلْحَمْدُ should become حمد")
    assert_equal("عالمين", strip_arabic_diacritics("ٱلْعَـٰلَمِينَ"), "ٱلْعَـٰلَمِينَ should become عالمين")
    assert_equal("باب", strip_arabic_diacritics("ٱلۡبَابِۚ"), "ٱلۡبَابِۚ should become باب")
    assert_equal("اطعام", strip_arabic_diacritics("فَإِطۡعَامُ"), "فَإِطۡعَامُ should become فإطعام (no ال prefix)")
    assert_equal("سراج", strip_arabic_diacritics("سِرَ ٰ⁠جࣰا"), "سِرَ ٰ⁠جࣰا should become سراج")
    assert_equal("واحد", strip_arabic_diacritics("وَ ٰ⁠حِدࣲ"), "وَ ٰ⁠حِدࣲ should become وحِد")
  end

  # --- remove_arabic_diacritics: prefixes and postfixes stripped, root found from the weight (وزن) ---

  def test_prefix_is_stripped_before_finding_the_root
    assert_equal("حكم", remove_arabic_diacritics("بِأَحۡكَمِ"), "بِ + أَفْعَل → حكم")
    assert_equal("أحكم", remove_arabic_diacritics("بِأَحۡكَمِ", root: false), "root: false drops the prefix but keeps the weight")
    assert_equal("لیس أله حكم حكم", remove_arabic_diacritics("أَلَیۡسَ ٱللَّهُ بِأَحۡكَمِ ٱلۡحَـٰكِمِینَ"))
    assert_equal("لیس الله أحكم حاكم", remove_arabic_diacritics("أَلَیۡسَ ٱللَّهُ بِأَحۡكَمِ ٱلۡحَـٰكِمِینَ", root: false))
    assert_equal("حمد أله ربب علم", remove_arabic_diacritics("ٱلۡحَمۡدُ لِلَّهِ رَبِّ ٱلۡعَـٰلَمِینَ"))
  end

  def test_prefixes
    {
      "بِمَا" => "ما",              # بِ + ما
      "كَمَا" => "ما",              # كَ + ما
      "لِمَ" => "ما",               # لِ + ما shortened
      "لِلَّهِ" => "أله",            # لِ + the divine name
      "تَٱللَّهِ" => "أله",          # oath تَ
      "وَلَقَدۡ" => "قد",            # وَ + emphatic لَ + قد
      "لِلنَّاسِ" => "أنس",          # لِ + article + ناس
      "وَٱلَّیۡلِ" => "لیل",         # the article merged into a lam-initial stem
      "فَلۡیَتَوَكَّلِ" => "وكل",     # فَ + lam of command + imperfect
      "سَیَقُولُ" => "قول",          # future سَ
      "وَیَـٰقَوۡمِ" => "قوم",        # وَ + vocative یَـٰ
      "ءَأَنذَرۡتَهُمۡ" => "نذر",      # interrogative ءَ
      "وَبِٱلۡـَٔاخِرَةِ" => "أخر"    # وَ + بِ + ال
    }.each { |word, root| assert_equal(root, remove_arabic_diacritics(word), word) }
    assert_equal("لم", remove_arabic_diacritics("لَمۡ"), "لَمۡ is a particle, not لِ + م")
  end

  def test_postfixes
    {
      "رَزَقۡنَـٰهُمۡ" => "رزق",      # نا + هم
      "كَفَرُوا۟" => "كفر",          # وا (the silent alef is never a radical)
      "ٱلۡمُفۡلِحُونَ" => "فلح",      # ون
      "جَاۤءَكَ" => "جیأ",           # كَ after a hollow verb
      "قَالَتِ" => "قول",            # feminine تِ
      "لَیَقُولُنَّ" => "قول",        # emphatic لَ + energetic نّ
      "كُنَّا" => "كون",             # نا merged into the stem by shadda
      "یَدَیۡهِ" => "یدی",           # dual + pronoun
      "صَلَاتِهِمۡ" => "صلو",        # ة written ت before a pronoun
      "مِنۡهَا" => "من",             # particle + pronoun
      "إِنَّا" => "إن",
      "عَلَیۡهِمۡ" => "على"
    }.each { |word, root| assert_equal(root, remove_arabic_diacritics(word), word) }
  end

  def test_stems_without_prefixes_and_postfixes
    {
      "ٱلۡحَـٰكِمِینَ" => "حاكم", "بِـَٔایَـٰتِنَا" => "آیة", "ٱلۡمُؤۡمِنَـٰتِ" => "مؤمنة", "صَلَاتِهِمۡ" => "صلاة",
      "وَبِٱلۡـَٔاخِرَةِ" => "آخرة", "سَیَقُولُ" => "یقول", "لَهُمۡ" => "هم", "وَٱللَّهُ" => "الله"
    }.each { |word, stem| assert_equal(stem, arabic_word_stem(word), word) }
  end

  def test_vowels_decide_between_readings
    assert_equal("أهل", remove_arabic_diacritics("أَهۡلِ"), "not the interrogative أَ + هَلۡ: هَلۡ has a fatha on ه")
    assert_equal("لیس", remove_arabic_diacritics("لَیۡسَ"), "ی with sukun is a diphthong, not the long vowel of a hollow weight")
    assert_equal("یسر", remove_arabic_diacritics("یَسِیرࣱ"), "tanwin marks a noun (فَعِیل), never an imperfect verb")
    assert_equal("ربب", remove_arabic_diacritics("رَبَّكَ"), "a doubled letter before a pronoun is a geminate root")
    assert_equal("نصف", remove_arabic_diacritics("نِصۡفُ"), "an imperfect prefix never takes kasra, so نِصۡف is no verb from صفو")
    assert_equal("فخر", remove_arabic_diacritics("فَخُورٌ"), "فَعُول: a long و after damma is always و, so not فَ + خور/خیر")
    assert_equal("وسل", remove_arabic_diacritics("وَسِیلَةَ"), "فَعِیلَة: the long vowel of a hollow weight is never a hamza (not سأل)")
    assert_equal("نور", remove_arabic_diacritics("وَنُورࣱ"), "وَ + نُور: here the conjunction reading is right")
  end

  def test_roots_of_weights
    {
      "ٱلۡكِتَـٰبُ" => "كتب", "ٱلۡمَغۡضُوبِ" => "غضب", "نَعۡبُدُ" => "عبد", "أَنۡعَمۡتَ" => "نعم",
      "ٱلۡمُسۡتَقِیمَ" => "قوم", "یَقُولُ" => "قول", "وَكَانَ" => "كون", "ٱلضَّاۤلِّینَ" => "ضلل", "یُحِبُّ" => "حبب",
      "ٱلصَّلَوٰةَ" => "صلو", "لِّلۡمُتَّقِینَ" => "وقی", "یَهۡتَدُونَ" => "هدی", "ءَامَنُوا۟" => "أمن",
      "إِیمَـٰنࣰا" => "أمن", "تَوَلَّوۡا۟" => "ولی", "یَذَّكَّرُونَ" => "ذكر", "ٱتَّبِعُوا۟" => "تبع"
    }.each { |word, root| assert_equal(root, arabic_word_root(word), word) }
  end

  def test_form_viii_infix_assimilates_to_the_first_radical
    # the ت of اِفْتَعَلَ becomes ط after ص ض ط ظ and د after د ذ ز: it belongs to the weight, not the root
    assert_equal("صفو", remove_arabic_diacritics("ٱصۡطَفَیۡتُكَ"), "ٱصۡطَفَیۡتُكَ = اصطفی + تك, root ص ف و")
    assert_equal("اصطفی", remove_arabic_diacritics("ٱصۡطَفَیۡتُكَ", root: false))
    {
      "ٱصۡطَفَىٰ" => "صفو", "یَصۡطَفِی" => "صفو", "ٱلۡمُصۡطَفَیۡنَ" => "صفو", "ٱصۡطَبِرۡ" => "صبر",
      "ٱضۡطُرَّ" => "ضرر", "ٱطَّلَعَ" => "طلع", "ٱزۡدَادُوا۟" => "زید", "ٱدَّعَى" => "دعو", "مُّدَّكِرࣲ" => "ذكر"
    }.each { |word, root| assert_equal(root, remove_arabic_diacritics(word), word) }
  end

  # [word, prefixes, stem, postfix, root] of every word, checked through analyze_arabic_word
  def assert_word_analyses(expected_analyses)
    expected_analyses.each do |word, prefixes, stem, postfix, root|
      analysis = analyze_arabic_word(word)
      assert_equal([prefixes, stem, postfix, root], analysis.values_at(:proclitics, :stem, :suffix, :root), word)
    end
  end

  def test_qarun_keeps_its_final_un_and_gives_up_the_conjunction
    # the و is "and", and the final ون belongs to the name: it is neither وقر + ون nor قور + ون
    assert_word_analyses([
      ["وَقَـٰرُونَ", %w[و], "قارون", "", "قرن"],
      ["قَـٰرُونَ", [], "قارون", "", "قرن"],
      ["قَـٰرُونُ", [], "قارون", "", "قرن"]
    ])
    assert_equal("وقر", remove_arabic_diacritics("وَقَارࣰا"), "here the و is a radical")
  end

  def test_haman_is_a_name_after_the_conjunction_and_the_vocative
    assert_word_analyses([
      ["وَهَـٰمَـٰنَ", %w[و], "هامان", "", "همن"],
      ["وَهَـٰمَـٰنَۖ", %w[و], "هامان", "", "همن"],
      ["یَـٰهَـٰمَـٰنُ", %w[یا], "هامان", "", "همن"]
    ])
  end

  def test_insi_comes_from_nsy
    assert_word_analyses([["إِنسِیࣰّا", [], "إنسی", "", "نسی"]])
    # the same word whichever way its tanwin and shadda are ordered, and without vowels
    assert_equal("نسی", remove_arabic_diacritics("إِنسِی\u08F0\u0651ا"))
    assert_equal("نسی", remove_arabic_diacritics("إِنسِی\u0651\u08F0ا"))
    assert_equal("نسی", remove_arabic_diacritics("إنسی"))
    assert_equal("أنس", remove_arabic_diacritics("ٱلۡإِنسِ"), "إنس itself is unchanged")
  end

  def test_istabraq_comes_from_brq
    assert_word_analyses([
      ["إِسۡتَبۡرَقࣲۚ", [], "إستبرق", "", "برق"],
      ["وَإِسۡتَبۡرَقࣲ", %w[و], "إستبرق", "", "برق"],
      ["وَإِسۡتَبۡرَقࣱۖ", %w[و], "إستبرق", "", "برق"]
    ])
  end

  def test_perfect_verb_ending_tumu_before_the_first_person_pronoun
    # تُمُو + نِی, whose ی may be dropped (أَشۡرَكۡتُمُونِ)
    assert_word_analyses([
      ["أَبَشَّرۡتُمُونِی", %w[أ], "بشر", "تمونی", "بشر"],
      ["خَلَفۡتُمُونِی", [], "خلف", "تمونی", "خلف"],
      ["أَشۡرَكۡتُمُونِ", [], "أشرك", "تمون", "شرك"]
    ])
    assert_word_analyses([["تَكۡتُمُونَ", [], "تكتم", "ون", "كتم"]]) # here تم is part of the verb
  end

  def test_question_prefix_before_a_doubled_perfect_verb
    # أَ + كَذَّبۡتُم ("did you deny"), not the imperfect أَفَعَّل; Form IV verbs keep their own أ
    assert_word_analyses([
      ["أَكَذَّبۡتُم", %w[أ], "كذب", "تم", "كذب"],
      ["أُرۡسِلۡتُم", [], "أرسل", "تم", "رسل"],
      ["أَصَبۡتُم", [], "أصب", "تم", "صوب"]
    ])
  end

  def test_geminate_plural_afilla_keeps_its_hamza_with_and_without_tanwin
    # أَفِعَّة (أَفْعِلَة of a doubled root): the أ belongs to the weight, it is not the question prefix أَ
    assert_word_analyses([
      ["أَىِٕمَّةَ", [], "أءمة", "ة", "أمم"],
      ["أَىِٕمَّةࣰ", [], "أءمة", "ة", "أمم"],
      ["أَعِزَّةَ", [], "أعزة", "ة", "عزز"],
      ["أَعِزَّةٍ", [], "أعزة", "ة", "عزز"]
    ])
    assert_equal(%w[أ], analyze_arabic_word("أَءِذَا")[:proclitics], "here the أَ is the question prefix")
  end

  def test_defective_imperative_drops_its_final_radical_before_waw
    # اِفْعَوْا: the ی of خشی is gone before the plural و, with or without a pronoun (نِی may lose its ی)
    assert_word_analyses([
      ["وَٱخۡشَوۡنِی", %w[و], "اخش", "ونی", "خشی"],
      ["وَٱخۡشَوۡنِ", %w[و], "اخش", "ون", "خشی"],
      ["فَٱخۡشَوۡهُمۡ", %w[ف], "اخش", "وهم", "خشی"],
      ["وَٱخۡشَوۡا۟", %w[و], "اخش", "وا", "خشی"],
      ["فَٱسۡعَوۡا۟", %w[ف], "اسع", "وا", "سعی"],
      ["وَٱرۡعَوۡا۟", %w[و], "ارع", "وا", "رعی"]
    ])
  end

  def test_known_root_wins_over_an_equally_good_unknown_one
    # تَفْعَلُ of a root ending in ی looks like the noun weight فَعْلَى
    {
      "تَخۡشَىٰ" => "خشی", "نَخۡشَىٰۤ" => "خشی", "تَرۡضَىٰ" => "رضی", "تَسۡعَىٰ" => "سعی", "تُجۡزَىٰ" => "جزی",
      "تَعۡرَىٰ" => "عری", "بِٱلۡعَرَاۤءِ" => "عری", "فَتَرۡدَىٰ" => "ردی", "فَتُكۡوَىٰ" => "كوی", "وَلِتَصۡغَىٰۤ" => "صغو",
      "ٱلتَّقۡوَىٰ" => "تقی", "نَّجۡوَىٰ" => "نجو", "ٱلۡمَوۡتَىٰ" => "موت", # real nouns on فَعْلَى
      "أَبۡكَمُ" => "بكم", "نَعۡلَیۡكَ" => "نعل", "أَرَادَا" => "رود", "بِٱلۡعُرۡوَةِ" => "عرو" # not أب + كم, not a verb from علو
    }.each { |word, root| assert_equal(root, remove_arabic_diacritics(word), word) }
  end

  def test_umm_al_kitab_is_umm_and_kitab
    assert_equal("أم كتاب", remove_arabic_diacritics("أُمُّ ٱلۡكِتَـٰبِ", root: false))
    assert_equal("أمّ كتب", remove_arabic_diacritics("أُمُّ ٱلۡكِتَـٰبِ"))
  end

  def test_umm_and_its_plural_ummahat_are_kept_apart_from_umma
    # mother is أمّ, with the shadda: neither أمم (nation, leader) nor the particle أَم (or)
    assert_word_analyses([
      ["أُمُّ", [], "أم", "", "أمّ"],
      ["وَأُمَّهُۥ", %w[و], "أم", "ه", "أمّ"],
      ["وَأُمِّیَ", %w[و], "أم", "ی", "أمّ"],
      ["فَلِأُمِّهِ", %w[ف ل], "أم", "ه", "أمّ"],
      ["وَأُمَّهَـٰتُ", %w[و], "أمهات", "", "أمّ"],
      ["أُمَّهَـٰتُكُمۡ", [], "أمهات", "كم", "أمّ"],
      ["أُمَّةࣱ", [], "أمة", "", "أمم"],
      ["أُمَّتُكُمۡ", [], "أمة", "تكم", "أمم"],
      ["أُمَمࣲ", [], "أمم", "", "أمم"],
      ["إِمَامࣰا", [], "إمام", "", "أمم"],
      ["أَمۡ", [], "أم", "", "أم"]
    ])
    assert_equal("أید", remove_arabic_diacritics("أَیَّدَكَ"), "a doubled first letter proves nothing: not أَ + ید + ك")
  end

  def test_hunalika_is_the_same_word_as_huna
    # "there" and "here": هُنَا with the ل + ك of distance or the هَا of attention, not a noun with the pronoun ك or نا
    %w[هُنَا هُنَالِكَ هُنَاكَ هَـٰهُنَا هَـٰهُنَاۤ هَـٰهُنَاۗ هنا هنالك].each do |word|
      analysis = analyze_arabic_word(word)
      assert_equal([:particle, "هنا", "هنا", ""], analysis.values_at(:kind, :root, :stem, :suffix), word)
    end
    assert_equal("أله", remove_arabic_diacritics("وَإِلَـٰهُنَا"), "إله + نا only looks like هُنَا")
  end

  def test_particles_and_special_words
    assert_equal("على", remove_arabic_diacritics("عَلَىٰ"), "particles have no root")
    assert_equal("الذین", remove_arabic_diacritics("وَٱلَّذِینَ"))
    assert_equal("سوف", remove_arabic_diacritics("فَسَوۡفَ"), "فَ + the particle سَوۡفَ")
    assert_equal("الم", remove_arabic_diacritics("الۤمۤ"), "disjointed letters are kept")
    assert_equal("أنس", remove_arabic_diacritics("ٱلنَّاسِ"), "irregular ناس")
    assert_equal("", remove_arabic_diacritics(""))
  end

  # --- Bismillah before the first verse of a surah ---

  QURAN_LINES = File.readlines(File.join(__dir__, '..', 'quran-uthmani.txt'), encoding: 'utf-8', chomp: true).map(&:strip)

  def test_bismillah_is_split_from_the_first_verse
    assert_equal([QURAN_LINES.first, "الۤمۤ"], split_leading_bismillah(QURAN_LINES[7]), "Al-Baqarah")
    # At-Tin and Al-Qadr write بِّسۡمِ with a shadda, assimilated to the end of the surah before; it is kept as written
    [6099, 6126].each do |line_number|
      leading_bismillah, verse_text = split_leading_bismillah(QURAN_LINES[line_number - 1])
      assert_equal(QURAN_LINES.first.sub("\u0628\u0650", "\u0628\u0651\u0650"), leading_bismillah, "line #{line_number}")
      assert_equal("#{leading_bismillah} #{verse_text}", QURAN_LINES[line_number - 1])
    end
  end

  def test_bismillah_is_verse_1_of_every_surah_but_at_tawbah
    surah_data = [["Al-Fatihah", 7], ["Al-Baqarah", 286], ["Aal-E-Imran", 200], ["An-Nisa", 176], ["Al-Ma'idah", 120],
                  ["Al-An'am", 165], ["Al-A'raf", 206], ["Al-Anfal", 75], ["At-Tawbah", 129]]
    surahs = number_surah_verses(surah_data, QURAN_LINES)
    assert_equal([QURAN_LINES[0], QURAN_LINES[1]], surahs[0][:verses].first(2), "Al-Fatihah already starts with it")
    assert_equal([QURAN_LINES[0], "الۤمۤ", QURAN_LINES[8]], surahs[1][:verses].first(3), "Al-Baqarah 2:1, 2:2, 2:3")
    assert_equal(QURAN_LINES[1235], surahs[8][:verses].first, "At-Tawbah has no Bismillah")
    assert_equal([7, 287, 201, 177, 121, 166, 207, 76, 129], surahs.map { |surah| surah[:verse_count] })
    assert_equal([1, 8, 295, 496, 673, 794, 960, 1167, 1243], surahs.map { |surah| surah[:start_verse] })
    assert_equal([7, 294], surahs.first(2).map { |surah| surah[:end_verse] })
  end

  def test_bismillah_that_is_a_verse_or_inside_one_is_kept
    al_fatihah_first_verse = QURAN_LINES.first
    assert_equal([nil, al_fatihah_first_verse], split_leading_bismillah(al_fatihah_first_verse), "Al-Fatihah 1:1 is the Bismillah itself")
    at_tawbah_first_verse = QURAN_LINES[1235]
    assert_equal([nil, at_tawbah_first_verse], split_leading_bismillah(at_tawbah_first_verse), "At-Tawbah has none")
    an_naml_verse_30 = QURAN_LINES[3188]
    assert_equal([nil, an_naml_verse_30], split_leading_bismillah(an_naml_verse_30), "An-Naml 27:30 quotes it")
  end

  def test_every_surah_but_al_fatihah_and_at_tawbah_opens_with_a_bismillah
    assert_equal(112, QURAN_LINES.count { |line| split_leading_bismillah(line).first })
  end

  def test_analyze_arabic_word_reports_prefixes_stem_and_postfix
    analysis = analyze_arabic_word("بِـَٔایَـٰتِنَا")
    assert_equal(%w[ب], analysis[:proclitics])
    assert_equal("اتنا", analysis[:suffix])
    assert_equal("آیة", analysis[:stem])
    assert_equal("أیی", analysis[:root])
  end

  def test_fathatan_alef_naseera
    # Standard fathatan (ً U+064B) + alef is a tanwin marker, not a root letter
    input = "نَصِیرًا"
    result = strip_arabic_diacritics(input)
    assert_equal("نصیر", result, "نَصِیرًا should become نصیر")
  end

end
