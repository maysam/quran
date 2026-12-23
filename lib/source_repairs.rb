# Repairs of the downloaded texts, applied when generate-verses.rb loads them (sources/*.json.gz stay as downloaded).
#
# In the Thaqalayn data of al-Kafi (MohammedArab1/ThaqalaynAPI, its latest version too) 45 hadiths lost one
# character each: a letter or vowel mark whose two bytes became two U+FFFD replacement characters (يُونُ��َ for
# يُونُسَ). thaqalayn.net does not serve those hadiths at the addresses in the data, so each word is restored from
# the same word elsewhere in the books and from its context (عَنِ before ال, سَعْدُ بْنُ عَبْدِ الله at the start of a
# chain, ذَاتِ عِرْقٍ). Each repair puts one character in place of the two replacement characters.
# Key: [volume, hadith id]; value: [broken word, repaired word].
SOURCE_TEXT_REPAIRS = {
  "kafi" => {
    [1, 297] => ["ا\uFFFD\uFFFDْتِلافِ", "اخْتِلافِ"],
    [1, 1282] => ["سَعْد\uFFFD\uFFFD", "سَعْدُ"],
    [1, 1326] => ["مُحَمَّ\uFFFD\uFFFDُ", "مُحَمَّدُ"],
    [2, 654] => ["رَق\uFFFD\uFFFDيبٌ", "رَقِيبٌ"],
    [2, 788] => ["عَن\uFFFD\uFFFD", "عَنِ"],
    [2, 840] => ["ح\uFFFD\uFFFDرَامٌ", "حَرَامٌ"],
    [2, 1285] => ["لِ\uFFFD\uFFFDُحَارَبَتِي", "لِمُحَارَبَتِي"],
    [2, 1412] => ["وَهَيْمَن\uFFFD\uFFFD", "وَهَيْمَنَ"],
    [2, 1464] => ["أَق\uFFFD\uFFFDرَّ", "أَقَرَّ"],
    [2, 1516] => ["ي\uFFFD\uFFFDا", "يَا"],
    [2, 1654] => ["وَج\uFFFD\uFFFDلَّ", "وَجَلَّ"],
    [2, 1894] => ["عَ\uFFFD\uFFFDْدِ", "عَبْدِ"],
    [2, 1937] => ["ال\uFFFD\uFFFDه", "الله"],
    [3, 305] => ["أَ\uFFFD\uFFFDْحَابِكَ", "أَصْحَابِكَ"],
    [3, 527] => ["يَظْه\uFFFD\uFFFDرَ", "يَظْهَرَ"],
    [3, 747] => ["مَدْ\uFFFD\uFFFDَلِهِ", "مَدْخَلِهِ"],
    [3, 1199] => ["بِاس\uFFFD\uFFFDمِ", "بِاسْمِ"],
    [3, 1626] => ["يَ\uFFFD\uFFFDِيدَ", "يَزِيدَ"],
    [4, 48] => ["عَلَ\uFFFD\uFFFDْهِ", "عَلَيْهِ"],
    [4, 115] => ["يُونُ\uFFFD\uFFFDَ", "يُونُسَ"],
    [4, 180] => ["عَاش\uFFFD\uFFFD", "عَاشَ"],
    [4, 252] => ["بَكْ\uFFFD\uFFFDٍ", "بَكْرٍ"],
    [4, 531] => ["\uFFFD\uFFFDَهْرِ", "شَهْرِ"],
    [4, 597] => ["مُح\uFFFD\uFFFDمَّدِ", "مُحَمَّدِ"],
    [4, 797] => ["الل\uFFFD\uFFFD", "الله"],
    [4, 903] => ["وَ\uFFFD\uFFFDَلَّ", "وَجَلَّ"],
    [4, 1048] => ["\uFFFD\uFFFDَاتِ", "ذَاتِ"],
    [4, 1269] => ["فَيَسْتَظِلّ\uFFFD\uFFFD", "فَيَسْتَظِلُّ"],
    [4, 1424] => ["م\uFFFD\uFFFDحَمَّدِ", "مُحَمَّدِ"],
    [4, 1927] => ["قَوْلِه\uFFFD\uFFFD", "قَوْلِهِ"],
    [4, 2149] => ["س\uFFFD\uFFFDكَنَ", "سَكَنَ"],
    [5, 20] => ["دُ\uFFFD\uFFFDنَهُمْ", "دُونَهُمْ"],
    [5, 615] => ["ر\uFFFD\uFFFDجُلٍ", "رَجُلٍ"],
    [5, 985] => ["الأنَ\uFFFD\uFFFDمِ", "الأنَامِ"],
    [5, 1236] => ["عَ\uFFFD\uFFFDِ", "عَنِ"],
    [5, 1467] => ["حَيَّ\uFFFD\uFFFDً", "حَيَّةً"],
    [5, 1797] => ["الْفَض\uFFFD\uFFFDيحَةَ", "الْفَضِيحَةَ"],
    [5, 1929] => ["عَ\uFFFD\uFFFDْ", "عَنْ"],
    [6, 212] => ["الذّ\uFFFD\uFFFDكَرِ", "الذَّكَرِ"],
    [6, 397] => ["كَا\uFFFD\uFFFDَتْ", "كَانَتْ"],
    [6, 1155] => ["فَ\uFFFD\uFFFDَالَتْ", "فَقَالَتْ"],
    [6, 1528] => ["أَنّ\uFFFD\uFFFD", "أَنَّ"],
    [6, 2351] => ["رَس\uFFFD\uFFFDولِ", "رَسُولِ"],
    [6, 2439] => ["لَيَبْت\uFFFD\uFFFDاعُ", "لَيَبْتَاعُ"],
    [7, 12] => ["يُوصِ\uFFFD\uFFFDاهُ", "يُوصِلاهُ"]
  }
}.freeze

# A hadith text with its repair applied. Warns when a repair no longer matches (the source was downloaded again)
# and when a text still has replacement characters, so a new broken spot does not reach the pages unseen.
def repair_source_text(book_key, volume, hadith_id, text)
  broken, repaired = SOURCE_TEXT_REPAIRS.dig(book_key, [volume, hadith_id])
  if broken
    if text.include?(broken)
      text = text.sub(broken, repaired)
    else
      warn "Repair of #{book_key} #{volume}/#{hadith_id} not applied: #{broken} not in the text"
    end
  end
  warn "#{book_key} #{volume}/#{hadith_id} still has broken characters (U+FFFD)" if text.include?("\uFFFD")
  text
end
