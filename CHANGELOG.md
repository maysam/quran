# Changelog

## [2.14.1] - 2026-12-23

### Fixed
- 45 hadiths of al-Kafi showed a broken character (two U+FFFD signs, e.g. مَنْصُورِ بْنِ يُونُ��َ in vol. 4, no. 115). The break is in Thaqalayn's data itself (ThaqalaynAPI, also its latest version): one letter or vowel mark lost its bytes. Each word is restored from the same word elsewhere in the books and its context (`lib/source_repairs.rb`, applied when the texts are loaded; `sources/` unchanged). The generator warns if a repair stops matching or a text still has U+FFFD; no generated page has one now (298 before). Test: `scripts/test_source_repairs.rb`

## [2.14.0] - 2026-12-23

### Changed
- The Narrators page (`/narrators/`) works like the Words page: a card for each first letter with its number of narrators, and under them the 24 most frequent narrators. Each letter has its own pages (`/narrators/<letter code>/`, 96 narrators to a page, alphabetical, with previous/next), where every narrator is a card with the number of chains they appear in (before: one list of all 4,455 narrators on a single page). Narrators is in the top menu. 65 letter pages; 889 MB of files, sitemap 43,337 addresses

## [2.13.2] - 2026-12-23

### Fixed
- In the hadiths listed under chains on the name and narrator pages, the words shown from the start (a whole short hadith, or the first 20 words of a longer one) are now linked to their roots and names to their pages, like the text the "Whole hadith" button loads (before: plain text). The site is 886 MB of files (994 MB by `du`, which counts disk blocks)

## [2.13.1] - 2026-12-23

### Changed
- A hadith of up to 50 words (three or four lines) is shown whole under its chain on the name and narrator pages, without the "Whole hadith" button: three listings in four (before: up to 20 words, one in three). Longer ones still show their first 20 words and the button (`CHAIN_WHOLE_MAX_WORDS` in `lib/books.rb`). The site is 946 MB

## [2.13.0] - 2026-12-23

### Added
- On name and narrator pages each chain of narrators is listed with its hadith: the chain small on top, then the first 20 words of the text. A longer text has a "Whole hadith" button (`<details>`) that opens the rest, loaded from the hadith's own page with its words linked to their roots, and closes it again; if loading fails it shows a link to the hadith (`assets/js/chain-text.js`, `chain_listing_html` in `lib/books.rb`)
- Only the first words are written into the listings: the whole texts would add some 60 MB to the 73,000 listed chains. The site is 945 MB (912 MB before)

## [2.12.0] - 2026-12-22

### Changed
- Filtering a root by a word form now applies to the books as well. The form chips list the forms found in the Quran, Nahj al-Balagha, al-Kafi and al-Faqih with their counts in all of them (before: Quran only, so a form used only in the books had no chip). On a form's page the tabs give that form's count in each book, and after its Quran verses come its first 5 lines in Nahj al-Balagha, al-Kafi and al-Faqih, with only that form highlighted
- From Nahj al-Balagha's list of a root, a form chip leads to that form's Nahj al-Balagha lines (`/words/<root>/<form>/#nahj`)
- A form found only once in all the books has no page; its chip leads straight to the verse or line (7,500 forms)
- Form pages (17,003, before 5,405) are left out of the sitemap, which keeps the root pages: 43,272 addresses. The site is 912 MB (805 MB before), under GitHub Pages' 1 GB; the book samples on form pages are kept to 5 per book for that reason, and Nahj al-Balagha's full lists stay on the root pages only

## [2.11.1] - 2026-12-22

### Fixed
- A verse, sentence or chain of narrators holding a word more than once was listed once for every occurrence on the root, word-form, Nahj al-Balagha and name pages; it is now listed once, with every occurrence highlighted in it. The counts ("appears N times") still count every occurrence of the word

## [2.11.0] - 2026-12-22

### Added
- Every narrator of the chains of narrators of al-Kafi and al-Faqih has their own page at `/names/<narrator>/` with every chain they appear in, the narrator highlighted: 4,455 narrators (علي بن إبراهيم، محمد بن يحيى، ابن أبي عمير، زرارة، محمد بن مسلم …), listed by frequency at `/narrators/`
- In each chain of narrators every narrator links to their page (dotted underline); before, only the names of the curated list were linked
- Chains are cut at عَنْ / وَعَنْ, commas, a separate or joined وَ between two narrators (مُحَمَّدِ بْنِ مُسْلِمٍ وَالْحُسَيْنِ، أَبِي بَصِيرٍ وَزُرَارَةَ), a kunya right after a complete name (سَأَلَ لَيْثٌ اَلْمُرَادِيُّ أَبَا عَبْدِ اَللَّهِ), the verbs of narrating and the honorifics. أُمِّهِ فَاطِمَةَ … / أَخِيهِ مُوسَى … keep the name; أَبِيهِ، رَجُل، عِدَّةٌ مِنْ أَصْحَابِنَا، غَيْرِ وَاحِدٍ، عَمَّنْ أَخْبَرَهُ get no page; the text after a chain (فِي الرَّجُلِ …) is not taken for a narrator
- One page per name across spellings and cases (أَبُو / أَبِي / أَبَا، ابْن / بْن، عبدالله / عَبْدِ اللَّهِ), titled with its most frequent spelling; a narrator whose name is in the curated list (أبو عبد الله، ابن أبي عمير) shares that page
- `lib/narrators.rb`, tests in `scripts/test_narrators.rb`

### Changed
- The `/names/` index lists the names found in the texts and links to `/narrators/`; narrator pages say how many chains they appear in
- Narrators found in fewer than 3 chains are left out of the sitemap (still linked from `/narrators/` and their hadiths), which keeps it at 48,677 addresses, under the 50,000 limit. The site is 805 MB (736 MB before)

## [2.8.3] - 2026-12-22

### Fixed
- `عَصَاهُ`, `عَصَاكَ`, `عَصَایَ` (the staff) are from عصو, not عصه / عصك; the verb `عَصَىٰ` (disobeyed) keeps عصی

## [2.10.0] - 2026-12-22

### Added
- Names and titles of several words have their own page at `/names/<name>/` with every occurrence, and an index at `/names/` (linked from the word index): أمير المؤمنين، رسول الله، علي بن أبي طالب، the frequent kunyas (أبو عبد الله، أبو جعفر، أبو الحسن، أبو بصير …), narrators named after their father's kunya (ابن أبي عمير، ابن أبي نجران …), and in the Quran بنو إسرائيل، ذو القرنين، ذو الكفل، ذو النون، أبو لهب
- Their words link to the name's page as one link instead of to their roots, and are no longer counted on the root pages (in the Quran too: رسول in رَسُولُ ٱللَّهِ is no longer under ر س ل)
- Names in the chains of narrators are linked and counted as well; the other words of a chain stay plain
- A name matches in every case and spelling (أَبُو / أَبِي / أَبَا, Uthmani and plain spelling) and with a prefix on its first word (وَ، فَ، بِ، لِ، كَ، يَا، وَبِ، وَلِ …). A kunya right after بن/ابن is the father's name inside a longer name (أحمد بن أبي عبد الله) and is not linked; «أَبِي» meaning "my father" (بِأَبِي أَنْتَ) is not a name, and عَلَى is not علي
- The list is in `lib/names.rb` (`NAME_ENTRIES`, `NAME_KUNYAS`, `NAME_IBN_KUNYAS`); tests in `scripts/test_names.rb`
- The "All names" link on a name page keeps the interface font (`.word-content a.ui-link`)

### Fixed
- In al-Kafi and al-Faqih, ثُمَّ and a separate وَ / فَ before a speech verb (ثُمَّ قَالَ، وَ قَالَ) now start the new line with it instead of ending the line before it; 1,156 lines ended in ثُمَّ and 547 in وَ (`HADITH_TURN_CONNECTIVES` in `lib/text_units.rb`)
- ثُمَّ written onto the word before it in the source (بَعْدِهِثُمَّ، ذَلِكَثُمَّ: 42 places in al-Kafi and al-Faqih) is separated again before splitting (`separate_glued_words`), so these joined words no longer get root pages of their own (/words/بعدهثم/ and 37 others are gone)
- The al-Kafi and al-Faqih samples on root pages are now linked word by word like the Quran and Nahj al-Balagha occurrences. Each sample shows 10 words on each side of the root, with … where the line was cut (`html_word_window`, `HADITH_SAMPLE_RADIUS`); its caption leads to the whole line. The site is 736 MB (776 MB before)

## [2.9.0] - 2026-12-22

### Added
- **Nahj al-Balagha** (`/nahj/`): 241 sermons, 79 letters, 480 sayings in Subhi al-Salih's numbering, split at the end of each sentence into 2,657 sentences, each with its own page (`/nahj/sermon/1/2/`) and every word linked to its root. Text from WWGTX/NahjulBalaghah; sayings 471–480, missing there, from OpenShiaLib/nahj-al-balagha (Subhi al-Salih edition)
- **Al-Kafi** (`/kafi/`, 8 volumes, 14,245 hadiths) and **Man La Yahduruhu al-Faqih** (`/faqih/`, 5 volumes, 6,323 hadiths) from Thaqalayn (CC BY 4.0, credited with a link and the list of changes on every page): one page per hadith with its chain of narrators set apart and its text in short lines, and contents pages per volume
- Root pages have tabs for the Quran, Nahj al-Balagha, al-Kafi and al-Faqih with their counts; every occurrence in Nahj al-Balagha is listed at `/words/<root>/nahj/`, and for the hadith books the first 20 lines are shown with the count (the chains of narrators are not counted). Roots that occur only in these books have pages too (7,817 roots in all, before 2,066)
- `scripts/fetch-sources.rb` downloads the three texts from pinned commits into `sources/*.json.gz`; `lib/text_units.rb` holds the splitting rules, tested in `scripts/test_text_units.rb`
- Menu links and an "Other Books" section on the home page; page descriptions (`<meta name="description">`) and page titles named after the book

### Changed
- Quran verses are shown in lines, one under the other, after the pause marks ۚ ۗ ۘ (verse numbers and addresses unchanged)
- Later pages of long occurrence lists are left out of the sitemap, which keeps it under 50,000 addresses

### Fixed
- The 289 verses with `ٱلَّذِی` linked to `/words/الذی/`, a page that did not exist: an old step merged every root starting with ال into the same root without it (الذی into ذی). The step is removed; الذی has its page again and ذی keeps only its own words

## [2.8.2] - 2026-12-22

### Fixed
- `بَیۡنَ` ("between") is an adverb of place, not a noun from a root: it is now a particle `بین` with its pronouns (`بَیۡنَهُمۡ`, `وَبَیۡنَكُمۡ`), 120 occurrences. This also removes the bogus root بنك of `وَبَیۡنَكَ`, `وَبَیۡنَهُۥ`. Words that do come from the root ب ی ن stay: `بَیِّنَة`, `بَیَان`, `بَیَّنَّا`, `تَبَیَّنَ`
- `بِأَنَّ` and `بِأَنۡ` were already the particle (`أَنَّ` "that"), not from ب ی ن; `بِأَنَّهُمۡ` was fixed in 2.8.0

## [2.8.1] - 2026-12-22

### Fixed
- `ٱسۡتَكَانُوا۟` (Form X with a long alef) is from سكن, not كون

## [2.8.0] - 2026-12-22

### Fixed
- `بِأَنَّهُمۡ`, `بِأَنَّكُمُ`, `بِأَنَّنَا`, `لِأَنَّهُ` … are بِ/لِ + the particle `أَنَّ` + a pronoun (28 occurrences); they were read as فِعَل of بین with a made-up postfix `نهم`
- The whole class of "no weight fits" words, 426 distinct words before, is down to 4 (plus the ۞ ۩ marks): `فَوَرَبِّ`, `فَوَرَبِّكَ`, `وَتَٱللَّهِ`, `وَٱلۡعَنۡهُمۡ`
  - Energetic nun before a pronoun (`لَأَقۡتُلَنَّكَ`, `لَنُبَیِّتَنَّهُۥ`), two pronouns after a verb (`أَنَسۡقِیكُمُوهُ`, `یُرِیكَهُمُ`), and the dental ت of `حَصَدتُّمۡ`, `وَجَدتُّم`, `وَعَدتَّهُمۡ` (roots وجد, وعد, صدد)
  - Doubled nouns and verbs of Forms VII-X (`مَوَدَّة`, `مُسۡتَقَرّ`, `مُصۡفَرّ`, `ٱسۡتَحَقَّ`, `یَسۡتَحِبُّ`, `تَبۡیَضُّ`, `یَخِصِّمُونَ`, `كِذَّاب`, `مُدۡهَامَّتَان`)
  - Words ending in a doubled ی (`عَرَبِیّ`, `سُخۡرِیّ`, `جَاهِلِیَّة`, `رَهۡبَانِیَّة`, `حَوَارِیُّونَ`, `وَ ٰ⁠لِدَیَّ`, `بَنِیَّ`, `مُصۡرِخِیَّ`)
  - Imperatives that end in the joining kasra before ٱل (`فَٱرۡجِعِ`, `وَٱذۡكُرِ`), the passive of Form III (`قُوتِلُوا۟`, `عُوقِبَ`, `بُورِكَ`), `لَبِ…` (emphatic لَ + بِ)
  - Proper names and loanwords keep their letters but lose their prefixes (`بِإِبۡرَ ٰ⁠هِیمَ`, `وَیَعۡقُوبَ`, `لِجَهَنَّمَ`, `ٱلۡإِنجِیل`, `ٱلطَّـٰغُوت`)
  - Short nouns and verbs with a hidden weak letter (`دَم` دمو, `غَد` غدو, `وَاد` ودی, `سَلۡ` سأل, `تَقِ` وقی, `مِمَّ` من)
- `ٱسۡتَجِیبُوا۟` and `ٱسۡتَعِینُوا۟` are from جوب and عون (not جیب, عین), `ذُرِّیَّة` from ذرر, `تَحِیَّة` from حیی
- Compared all 21,106 distinct words before and after and read every change: 420 previously unanalysed words gained a reading and 107 words that already had one changed (mostly the `ون`/`ین`/`ینَّ` postfix cut, `ـَتَیۡنِ`, `ـتُّم`, and roots like دین, جوب). Not every one is certain: `أَیَّدتُّكَ`, `وَشَفَتَیۡنِ` and `ذَرۡوࣰا` were wrong before and are still wrong

### Added
- Test that reads the whole corpus and lists the only words allowed to stay unanalysed, so a new error class cannot hide
- 11 class tests (particle أَنَّ after بِ/لِ, energetic nun, two pronouns, dental ت, doubled ی, geminate derived forms, imperatives, passives, emphatic لَ, names, short words)
- The test helper `assert_prefix_postfix_root` lists every mismatch at once

## [2.7.6] - 2026-12-14

### Fixed
- `jekyll serve` on macOS no longer stops watching for changes with `Encoding::CompatibilityError: incompatible character encodings: ASCII-8BIT and UTF-8` when a folder with an Arabic name changes (`_plugins/watch_arabic_paths.rb`)

## [2.7.5] - 2026-12-14

### Changed
- `أُمّ` (mother) and its plural `أُمَّهَـٰت` have their own page, `أمّ` (heading أ مّ), apart from أ م م (`أُمَّة`, `أُمَم`, `إِمَام`, `أَىِٕمَّة`) and from the particle `أَم` (or); 34 occurrences moved
- Root headings keep a shadda on its letter
- Irregular words: a feminine ت before a pronoun is looked up with its ة first (`أُمَّتُكُمۡ` is `أُمَّة`), and a short word ending in a doubled letter keeps its entry before a pronoun (`أُمِّهِۦ`)

## [2.7.4] - 2026-12-14

### Fixed
- `وَٱخۡشَوۡنِی` is وَ + `اخش` + `ونی`, root خشی: the imperative اِفْعَوْا, which drops its final ی before و, had no weight. Same for `وَٱخۡشَوۡنِ`, `فَٱخۡشَوۡهُمۡ`, `وَٱخۡشَوۡا۟`, `فَٱسۡعَوۡا۟` (سعی), `وَٱرۡعَوۡا۟` (رعی), `ٱصۡلَوۡهَا`
- `تَخۡشَىٰ`, `نَخۡشَىٰ`, `تَرۡضَىٰ`, `تَسۡعَىٰ`, `تَهۡوَىٰ`, `تُجۡزَىٰ` … are verbs of خشی, رضی, سعی, هوی, جزی …; they were read as nouns on فَعْلَى with invented roots (تخش, ترض). Between equally good weights of one stem, a known root now wins
- نعل, عرو, عری and صغو added to the common roots

### Added
- Tests for the above

## [2.7.3] - 2026-12-14

### Fixed
- `أُمَّهَـٰت` (mothers) is the plural of `أُمّ` and is now on the page of أمم (its ه was read as a radical: أمه)

### Added
- Tests for `أُمَّهَـٰت` and for `أُمُّ ٱلۡكِتَـٰبِ` = أم + كتاب

## [2.7.2] - 2026-12-14

### Fixed
- `أَىِٕمَّةࣰ` and `أَىِٕمَّةَ` are the same form of أمم: with tanwin the أ was taken for the question prefix, because the plural أَفِعَّة (أَفْعِلَة of a doubled root) was only known as a verb weight
- The other plurals of this weight: `أَذِلَّة` (ذلل), `أَعِزَّة` (عزز), `أَكِنَّة` (كنن), `أَشِحَّة` (شحح), `أَجِنَّة` (جنن) keep their أ, and `ٱلۡأَهِلَّةِ`, which was not recognised, gets its root هلل

## [2.7.1] - 2026-12-14

### Fixed
- `هُنَالِكَ` is the same word as `هُنَا` (it was read as a noun هنال + ك with the root هنل), and so is `هَـٰهُنَا` (was هاه + نا, root هوه): all 13 occurrences are now on the page of the particle هنا, with tests

## [2.7.0] - 2026-12-14

### Changed
- The Bismillah is verse 1 of every surah, with its own page (`/surah/2/1/`), and the verses after it move up by one (`الۤمۤ` is 2:2); Al-Fatihah already started with it and At-Tawbah has none, so both keep their numbering
- 6,348 verses instead of 6,236; the 112 opening Bismillahs are verses, so the word index counts them
- Verse links shared before this version point one verse earlier than they did (except in Al-Fatihah and At-Tawbah)
- Surah numbering is computed once by the generator (`number_surah_verses`) and written to `_data/surahs.json`; the home page search, random verse and "Previous" links read it instead of their own hardcoded lists

### Removed
- `hasBismillah` front matter and the unnumbered Bismillah above verse 1

## [2.6.1] - 2026-12-14

### Fixed
- The Bismillah opening a surah is no longer part of its first verse (2:1 is only `الۤمۤ`): it was split from `verseText`, but the displayed words were still built from the whole line
- At-Tin (95) and Al-Qadr (97), which write it `بِّسۡمِ` with a shadda, now get their Bismillah split off and shown above the verse like the other surahs
- The word index no longer counts these 112 opening Bismillahs (الله 2,962 → 2,850, رحم 563 → 339, بسم 116 → 4); Al-Fatihah 1:1, where it is the verse itself, and An-Naml 27:30 still count

### Added
- `split_leading_bismillah` in `lib/arabic_utils.rb`, with tests

## [2.6.0] - 2026-12-14

### Added
- "Report a problem with this page" button on every page: opens a dialog with an optional note and sends the page title, its address and the note to relay.codehospital.com; errors (rate limit, offline, rejected) are shown and keep the note
- `relay_callback_token` in `_config.yml`: the relay observer that receives the reports; while it is empty the button is left out of the pages
- `_includes/report-problem.html`, `assets/js/report-problem.js`

## [2.5.3] - 2026-12-14

### Fixed
- `وَقَـٰرُونَ` is وَ + `قارون`, root قرن (was وقار + ون → وقر; without the و it was قار + ون → قور)
- `وَهَـٰمَـٰنَ` and `یَـٰهَـٰمَـٰنُ` are وَ / یَا + `هامان`, root همن (the name was read as فَعْلَان of هوم)
- `إِنسِیّ` → نسی and `إِسۡتَبۡرَق` → برق (neither fitted a weight, so the whole word was returned as its root)
- `أَبَشَّرۡتُمُونِی` is أَ + `بشر` + `تمونی`, root بشر: the postfixes تُمُونِی and تُمُونِ (its ی dropped) were missing, which also fixes `خَلَفۡتُمُونِی` → خلف and `أَشۡرَكۡتُمُونِ` → شرك
- `أَكَذَّبۡتُم` is the question أَ + `كذب`, no longer an imperfect verb
- Tanwin and shadda on one letter are read the same in either order (Unicode-normalized text puts the tanwin first)

### Added
- Tests for all of the above

## [2.5.2] - 2026-10-19

### Fixed
- `فَخُورٌ` now gets its root فخر (weight فَعُول) instead of being split into فَ + خُور and swapped to خیر
- The long vowel of a hollow weight follows its vowel: after damma it is always و (یَقُولُ ← قول), after fatha or kasra it may be و or ی (قَالَ ← قول, بَاعَ ← بیع), and it is never a hamza (`وَسِیلَة` → وسل, not سأل)
- Weak-letter alternatives are now kept per radical position (`weak_alternatives`), so each position only offers the letters it can really stand for
- `سَوۡفَ` is a particle (`فَسَوۡفَ` → فَ + سوف); فخر added to the common roots
- Accuracy against the Quranic Arabic Corpus: prefixes 99.44% → 99.47%, roots 95.27% → 95.29%

## [2.5.1] - 2026-10-19

### Fixed
- `ٱصۡطَفَیۡتُكَ` was not recognised: it is now `اصطفی` + postfix `تك` on the weight اِفْتَعَلَ, root ص ف و (the same root page as اصطفى، یصطفی، مصطفی، أصفى، صفوان)
- Form VIII (اِفْتَعَلَ) with an assimilated ت: the ت becomes ط after ص ض ط ظ (اصطفى ← صفو, اصطبر ← صبر, اضطر ← ضرر, اطّلع ← طلع) and د after د ذ ز (ازداد ← زید, ادّعى ← دعو, مدّكر ← ذكر); previously these were unrecognised or got ط as a root letter (صطف)
- Added the passive اُفْتُعِلَ (ٱضۡطُرَّ, ٱزۡدُجِرَ)
- The imperfect prefixes ی ت ن أ only take fatha or damma, so `نِصۡف` (half, root نصف) is no longer read as a verb from صفو
- Roots matching the Quranic Arabic Corpus: 95.14% → 95.27%

## [2.5.0] - 2026-10-19

### Added
- Word forms on a root page are now filters: clicking a form (e.g. `أحكم` under `ح ك م`) opens `/words/<root>/<form>/`, a paginated list of only that form's occurrences with only that form highlighted; an "All" chip leads back to the whole root, and the list being shown is marked active
- `generate-verses.rb`: page writing extracted into `write_occurrence_pages` (shared by root and form lists), forms filter built by `word_forms_filter_html`, `highlight_word_in_verse` takes an optional form; word pages carry a `form:` front matter field (5,235 form lists)

### Fixed
- The "Next →" pagination button on word pages showed no label (`.word-content a` painted the text in the button's own green)

## [2.4.0] - 2026-10-19

### Changed
- `remove_arabic_diacritics(text)` now strips prefixes and postfixes and returns the root of every word by default (`بِأَحۡكَمِ → حكم`); `root: false` returns the word without its prefixes/postfixes (`بِأَحۡكَمِ → أحكم`)
- The previous diacritics-only normalisation is kept unchanged as `strip_arabic_diacritics`; the existing tests now call it with their expectations untouched
- The word index is now a root index: one page per root listing its word forms (with counts) and all occurrences; particles/pronouns keep their own pages (2,382 pages instead of 13,804)
- `generate-verses.rb` clears pages of earlier runs before writing, so words no longer in the index (e.g. `بأحكم`) disappear; index wording says roots

### Improved (prefix/postfix stripping and roots)
- Every word now goes through the same prefix → weight → postfix analysis, including particles, pronouns and the divine name (`بِمَا → ب + ما`, `لَهُمۡ → لَ + هم`, `لِلَّهِ → لِ + الله`, `وَلَقَدۡ → وَ + لَ + قد`)
- Prefixes added or fixed: interrogative أَ/ءَ before particles, vocative یَـٰ after وَ, oath تَ, `لِمَ` (لِ + ما) vs the particle `لَمۡ`
- Postfixes added or fixed: dual/plural construct + pronoun (`یَدَیۡهِ`), `ی` merged by shadda (`لَدَیَّ`), feminine ت (`قَالَتِ`, `صَلَاتِهِمۡ`), `ـتُمُوهُنَّ`, plural `ات` preferred
- Vowel rules: a long vowel must echo the vowel before it (fatha+ا, kasra+ی, damma+و), so `لَیۡسَ` is not a hollow weight; tanwin, the article and بِ/كَ rule out verb weights (`یَسِیرࣱ → یسر`); imperatives need a final sukun or an ending; particle entries can carry vowels (`هَلۡ` vs `أَهۡلِ`)
- Weak letters: a written و/ی only swaps for its twin when its own reading is unknown (`دُونِ` stays دون); a hamza + long vowel at the start is the root's hamza (`ءَامَنُوا۟`, `إِیمَـٰن` → أمن); defective perfects only before وا/تۡ
- More weights (imperatives of derived forms, assimilated Form V, Form IV of hamza-initial roots, passive Form X, plurals فُعَّل/فَعَالَى/أَفَاعِیل…), irregular words (أَیَّام، أَبَت، سَنَة، ٱمۡرِئ…) and a 600-root lexicon written with أ for hamza
- Accuracy against the Quranic Arabic Corpus segmentation: prefixes 92.4% → 99.4%, postfixes 86.5% → 96.8%, roots 90.9% → 95.1%
- Analyses are cached per word, so generating the whole site re-analyses each distinct word only once

## [2.3.0] - 2026-10-19

### Added
- Root extraction (جذر) from morphological weights (أوزان) in `lib/arabic_utils.rb`:
  - `remove_arabic_diacritics(text, root: true)` reduces every word to its root, reading the vowels to identify the weight before discarding them (default behaviour without `root:` is unchanged)
  - `arabic_word_root(word)` and `analyze_arabic_word(word)` (returns root, matched weight, proclitics and suffix)
  - Vowelized weight templates on ف ع ل: Form I–X perfect/imperfect/participles, common noun and plural weights, quadriliterals, plus hollow (قال/یقول), defective (قُلۡ/ٱهۡدِ/یَدۡعُ), geminate (یُحِبُّ/ضالّ) and assimilated (ٱتَّقُوا۟) variants
  - Vowel-aware clitic stripping (وَ فَ بِ لِ كَ سَ, interrogative ءَ, vocative یَـٰ, lam of command, article incl. sun letters and ٱلَّیۡل) and suffix stripping (pronouns, inflections, energetic nun, shadda-merged suffixes like كُنَّا)
  - Uthmani handling: silent letters (۟) are never radicals, `وٰ` reads as alef, combining/seatless hamza, disjointed letters (الۤمۤ) kept as-is
  - Common-roots lexicon to break ties between weak-letter readings; particle list returned unchanged
  - ~91% agreement with Quranic Arabic Corpus gold roots (43,211 / 47,533 root-bearing words)
- Word pages show the word's root (`root:` frontmatter + "Root: ر ح م" line, styled via `.word-root`)
- Tests for root extraction in `scripts/test_remove_arabic_diacritics.rb`

## [2.2.7] - 2026-03-09

### Fixed
- `remove_arabic_diacritics`: handle U+200A (hair space) + U+0670 (superscript alef) → `ا`, covering Uthmani script patterns like `سِرَ ٰ⁠جࣰا → سراج` and `وَ ٰ⁠حِدࣲ → واحد`
- `remove_arabic_diacritics`: strip U+2060 (word joiner) which appears between the superscript alef and the following letter in these patterns

## [2.2.6] - 2026-03-09

### Fixed
- `remove_arabic_diacritics`: `ٱل` (alef wasla + lam) without sukun (e.g. `ٱلطِّینِ`) now correctly normalizes to `ال` before ال-stripping — previously only `ٱلۡ` (with sukun) was handled, leaving a bare `ل` (e.g. `لطین` instead of `طین`)
- Updated test suite: corrected two outdated expected values and added `ٱلطِّینِ → طین` test case

## [2.2.5] - 2026-03-09

### Added
- Word occurrence pages: target word is now highlighted in red (`color: #c0392b; font-weight: 700`) within each verse using `<span class="word-highlight">`, matched via diacritics-free comparison
- Mobile responsive improvements: added comprehensive `@media (max-width: 768px)` and `@media (max-width: 480px)` rules covering all page types (home, verse, word, surahs, alphabet, letter pages)

### Fixed
- Word occurrence verses now render inline (horizontal Arabic text) instead of vertically — `.word-content a` changed from `display: block` to inline; only surah caption links use `display: block` via `.surah-caption` class
- `highlight_word_in_verse` function rewritten to use `gsub` regex instead of `split(' ')`, which was incorrectly splitting inside `<a href='...'>` attributes

## [2.2.4] - 2026-03-09

### Changed
- Word occurrence list: surah reference now appears as a small caption below the verse text instead of a link above it
- Verse page surah navigation: replaced `⏮`/`⏭` emoji with `↑ Start of Surah`, `All Surahs`, `Next Surah →`; removed redundant bottom verse navigation bar
- Word page navigation: consolidated to `Home` + `Word Index` at top, `← Word Index` at bottom; removed duplicate buttons

## [2.2.3] - 2026-03-09

### Changed
- Fonts are now self-hosted in `assets/fonts/` — removed Google Fonts external dependency; `@font-face` declarations added to `style.css`; downloaded Amiri (arabic + latin subsets, 400 + 700) and Inter (latin, 400–600)

## [2.2.2] - 2026-03-09

### Fixed
- Word page occurrence list items now use `font-family: 'Amiri', serif` with `direction: rtl` — fixes Chrome rendering of Extended Arabic Unicode characters (e.g. `ࣱ` U+08F1) that Chrome's default system Arabic font doesn't support but Amiri does; Safari was unaffected as it uses a different font fallback chain

## [2.2.1] - 2026-03-09

### Added
- Word occurrence pages are now paginated at 20 rows per page; words with more than 20 occurrences get `/words/{slug}/page/2/`, `/page/3/`, etc. with Previous/Next navigation

## [2.2.0] - 2026-03-09

### Fixed
- `remove_arabic_diacritics` now normalizes Uthmani `ٱلۡ` (alef wasla + lam + Quranic sukun, U+0671+U+0644+U+06E1) to standard `ال` before stripping, so `ٱلۡمُجِیبُونَ` → `مجیبون` instead of `لمجیبون`

## [2.1.9] - 2026-03-09

### Fixed
- `.gitignore`: removed `Gemfile.lock` from ignored files — it must be committed for reproducible CI/Netlify builds
- `.gitignore`: added `.claude/` to ignore Claude Code local config files
- Untracked `.claude/settings.json` and `.claude/settings.local.json` from git index
- Updated `Gemfile.lock` to include the `csv` gem (added in 2.1.7)

## [2.1.8] - 2026-03-09

### Fixed
- Rewrote `.github/workflows/deploy.yml` for Jekyll — it still referenced the old Node.js/npm setup from before the Jekyll migration, causing "lock file not found" errors; now uses `ruby/setup-ruby@v1` with `bundler-cache`, runs `generate-verses.rb`, then `bundle exec jekyll build`

## [2.1.7] - 2026-03-09

### Fixed
- Added `csv` gem to Gemfile — Ruby 3.4 removed it from default gems, causing `bundle exec jekyll build` to fail on Netlify with `cannot load such file -- csv (LoadError)`

## [2.1.6] - 2026-03-08

### Fixed
- `remove_arabic_diacritics` now strips standard fathatan + alef (ًا, U+064B + U+0627), the classic tanwin marker: `نَصِیرًا` → `نصیر`

## [2.1.5] - 2026-03-08

### Fixed
- `remove_arabic_diacritics` now handles Extended Arabic tanwin marks (U+08F0–08F2, open fathatan/dammatan/kasratan): `ࣰا` is stripped, so `نَصِیبࣰا` → `نصیب`
- Added Extended Arabic block (U+08D3–08FF) to general diacritic stripping range

## [2.1.4] - 2026-03-08

### Fixed
- `remove_arabic_diacritics` now strips the Uthmani tanwin alef: `ۢا` (U+06E2 small high noon + alef) is removed, so `یَقِینَۢا` → `یقین` instead of `یقینا`

## [2.1.3] - 2026-03-08

### Changed
- `remove_arabic_diacritics` now strips the definite article `ال` from words ≥5 letters (e.g. `الرحيم` → `رحيم`, `الله` kept unchanged at 4 letters)
- `ـٰ` (tatweel + superscript alef) is now preserved as `ا` instead of being deleted, restoring long vowels (e.g. `الرَّحْمَـٰنِ` → `رحمان` instead of `رحمن`)

## [2.1.2] - 2026-03-08

### Fixed
- Removed 70,737 stale `word-*.md` (hash-named) files from `_words/` that conflicted with current Arabic-named word files, causing Jekyll build conflicts on shared permalink destinations
- Cleaned up dead code in `word_to_slug` in `scripts/generate-verses.rb` — the MD5 hash was computed but ignored (function was returning the word directly)

## [2.1.1] - 2026-03-08

### Fixed
- `remove_arabic_diacritics` in `lib/arabic_utils.rb`: removed accidental inclusion of `\u062D` (Arabic letter Ha ح) in the diacritics list, which was stripping a real letter from words
- Simplified diacritics removal to a clean 3-step regex chain covering all Arabic tashkeel, Quranic marks, alef wasla, tatweel, and combining diacritics
- All 21 tests now pass (was 4 failures)

## [2.1.0] - 2026-03-04

### Added
- **Word Index System**: Complete word indexing for all Quran words
  - Main alphabet index page at `/words/` showing all 34 Arabic letters
  - Individual letter pages with paginated word lists (24 words per page)
  - 18,857 unique word pages (after removing diacritical marks)
  - 806 paginated letter pages for easy browsing
  - Each word page shows all occurrences across the Quran with verse links
- **Diacritic Removal**: Words indexed without tashkeel marks for better word matching and grouping
- **Hash-based URLs**: MD5-based slugs for word pages to avoid URL encoding issues with Arabic characters
- Beautiful card-based grid layouts for alphabet and word displays
- Responsive pagination system with Previous/Next navigation
- "Back to Alphabet" navigation on letter pages

### Changed
- **Converted generate-verses.js to Ruby**: Complete migration from Node.js to Ruby
  - Removed all Node.js dependencies (no more package.json needed)
  - Script now generates verses, words, alphabet index, and paginated letter pages
  - Added `remove_arabic_diacritics()` function for word normalization
  - Added `word_to_slug()` function for consistent URL generation
- Updated CSS with new styles for alphabet index, letter pages, and pagination
- Updated navigation to include "Words" link in main menu
- Updated Jekyll configuration to support `_words` collection

### Removed
- Node.js dependencies (package.json is now optional, only for Decap CMS)
- Old `scripts/generate-verses.js` (replaced with Ruby version)

## [2.0.0] - 2026-02-27

### Changed
- **Breaking:** Migrated entire project from Eleventy (11ty) to Jekyll
- Converted all Nunjucks templates (`.njk`) to Liquid templates (`.html`)
- Updated directory structure to Jekyll conventions:
  - `src/_includes/` → `_layouts/`
  - `src/verses/` → `_verses/` (Jekyll collection)
  - `src/css/` → `assets/css/`
  - `src/admin/` → `admin/`
- Updated build system from Eleventy to Jekyll with Ruby Bundler
- Converted template syntax from Nunjucks to Liquid:
  - Variable access: `{{ variable }}` → `{{ page.variable }}`
  - Filters: `| safe` → removed (unnecessary in Liquid)
  - Logic: `{% set %}` → `{% assign %}`
- Updated package.json scripts for Jekyll workflow
- Updated generate-verses.js script to target Jekyll `_verses` collection
- Updated Decap CMS configuration for Jekyll structure

### Added
- `_config.yml` Jekyll configuration file
- `Gemfile` for Ruby gem dependencies
- Jekyll plugins: jekyll-feed, jekyll-sitemap
- Jekyll collections configuration for verses

### Removed
- `.eleventy.js` configuration file
- `@11ty/eleventy` npm dependency
- `src/` directory structure

## [1.6.2] - 2026-02-27

### Added
- Backwards-compatible redirect pages so legacy `/verse/:globalVerseNumber/` URLs continue to work

## [1.6.1] - 2026-02-27

### Changed
- Combined surah number and type emoji into single element on surahs page for cleaner layout

## [1.6.0] - 2026-02-22

### Changed
- **Breaking:** Changed verse URL structure from `/verse/:globalVerseNumber/` to `/surah/:surahNumber/:verseInSurah/`
- Updated all navigation links to use new semantic URL format
- Updated quick links, surahs page, and random verse functionality

### Added
- 404 error page for better user experience
- `.nojekyll` file for GitHub Pages compatibility
- `goToVerse()` helper function for converting global verse numbers to surah/verse format

### Fixed
- GitHub Pages compatibility issues

## [1.5.1] - 2026-02-22

### Added
- Clickable filter buttons in legend to filter surahs by Makki/Madani
- Improved emoji icon positioning (aligned to right of card)

## [1.5.0] - 2026-02-22

### Added
- 🕋/🕌 classification for all 114 surahs on /surahs page
- Visual differentiation: green border for 🕋, blue border for 🕌
- Legend showing 🕋/🕌 color coding

## [1.4.1] - 2026-02-22

### Added
- `/random` route that redirects to a random verse

## [1.4.0] - 2026-02-22

### Fixed
- Separated Bismillah from first verse content for all surahs (except Al-Fatihah where it IS verse 1)
- Bismillah now displays above verse content with proper styling

## [1.3.0] - 2026-02-22

### Fixed
- Fixed surah detection logic using exact verse counts instead of Bismillah detection
- Corrected surah start verses in surahs index page

### Added
- "Start of Surah" and "Next Surah" navigation buttons on verse pages
- Surah navigation data in verse frontmatter (surahStartVerse, surahEndVerse, nextSurahStart)

## [1.2.0] - 2026-02-22

### Added
- Surahs index page at /surahs/ with links to all 114 chapters
- Random Verse button in navigation and home page
- Action buttons on home page for quick access to surahs and random verse

## [1.1.0] - 2026-02-22

### Added
- Chapter (Surah) detection using Bismillah pattern
- English Surah names for all 114 chapters
- Surah header on verse pages showing chapter name and verse number within surah

### Changed
- Changed website language from Arabic to English
- Updated UI fonts: Inter for English text, Amiri for Arabic verses
- Improved home page with better quick links showing surah names

## [1.0.0] - 2026-02-22

### Added
- Initial project setup with Eleventy static site generator
- Decap CMS integration for content management
- Script to generate verse markdown files from quran-uthmani.txt
- Individual page for each of the 6236 Quran verses
- Arabic RTL support with Amiri font
- Responsive design with modern styling
- Navigation between verses (previous/next)
- Home page with verse search and quick links
- Admin panel at /admin/ for Decap CMS

### Fixed
- Fixed verse generation script to use line numbers as verse numbers (one verse per line format)
