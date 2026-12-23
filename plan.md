# Project Plan

## Completed Tasks

### Create Quran Verses Website with Decap CMS
- [x] Analyze quran-uthmani.txt structure (6236 verses, one per line)
- [x] Set up Eleventy static site generator
- [x] Configure Decap CMS admin interface
- [x] Create verse generation script
- [x] Generate 6236 verse markdown files
- [x] Create templates (base.njk, verse.njk)
- [x] Add CSS styling with RTL Arabic support
- [x] Create home page with search and navigation
- [x] Test and verify site builds successfully

### Add Chapter Detection and English UI
- [x] Detect chapter boundaries using Bismillah pattern (111 found)
- [x] Add English Surah names for all 114 chapters
- [x] Update verse generation to include surah number, name, and verse-in-surah
- [x] Change all UI text from Arabic to English
- [x] Update fonts: Inter for English, Amiri for Arabic verses
- [x] Regenerate all 6236 verse files with chapter data

### Add Surahs Page and Random Verse
- [x] Create /surahs/ page with grid of all 114 surahs
- [x] Add Random Verse button to navigation
- [x] Add action buttons on home page for surahs and random verse
- [x] Add CSS styles for surah grid and action buttons

### Fix Surah Detection and Add Surah Navigation
- [x] Replace Bismillah-based detection with exact verse counts for all 114 surahs
- [x] Regenerate all 6236 verse files with correct surah assignments
- [x] Add surah navigation data to frontmatter (surahStartVerse, surahEndVerse, nextSurahStart)
- [x] Add "Start of Surah" and "Next Surah" navigation buttons on verse pages
- [x] Update surahs.njk with correct starting verse numbers

### Fix Bismillah Concatenation
- [x] Separate Bismillah from first verse content for surahs 2-114 (except At-Tawbah)
- [x] Add hasBismillah field to verse frontmatter
- [x] Display Bismillah above verse content with dedicated styling
- [x] Keep Al-Fatihah verse 1 unchanged (Bismillah IS the verse)

### Update Verse Routing and GitHub Pages Compatibility
- [x] Change URL structure from `/verse/:globalVerseNumber/` to `/surah/:surahNumber/:verseInSurah/`
- [x] Update generate-verses.js script with new permalink format
- [x] Update verse.njk template with new navigation links
- [x] Update surahs.njk with new surah links
- [x] Update index.njk quick links and search functionality
- [x] Update random.njk with new URL conversion logic
- [x] Add .nojekyll file for GitHub Pages compatibility
- [x] Add 404.html error page
- [x] Regenerate all 6236 verse files with new permalinks

### Restore Legacy Global Verse URLs
- [x] Add backwards-compatible redirect pages for legacy `/verse/:globalVerseNumber/` URLs

### Migrate from Eleventy to Jekyll
- [x] Migrate entire project from Eleventy (11ty) to Jekyll
- [x] Convert all Nunjucks templates to Liquid templates (.html)
- [x] Update directory structure to Jekyll conventions (_layouts/, _verses/, assets/)
- [x] Create Gemfile and _config.yml for Jekyll
- [x] Update Decap CMS configuration for Jekyll structure
- [x] Regenerate all verse files with Jekyll permalinks

### Add Comprehensive Word Index System
- [x] Convert generate-verses.js from Node.js to Ruby (generate-verses.rb)
- [x] Implement diacritic removal for word normalization
- [x] Generate 18,857 unique word pages (one for each word without diacritics)
- [x] Create main alphabet index page at /words/ with 34 Arabic letters
- [x] Generate 806 paginated letter pages (24 words per page)
- [x] Implement hash-based URL slugs for word pages (MD5)
- [x] Add pagination system with Previous/Next navigation
- [x] Create word page layout showing all occurrences
- [x] Add CSS styling for alphabet grid, letter pages, and pagination
- [x] Update navigation to include "Words" link

### Root Extraction Using Weights (أوزان)
- [x] Parse vowelized words into letter units (letter, vowel, shadda, silent)
- [x] Vowel-aware proclitic/suffix stripping
- [x] Match stems against vowelized ف ع ل weight templates (sound, hollow, defective, geminate, assimilated, quadriliteral)
- [x] Common-roots lexicon tie-breaker for weak radicals; particles and irregular words
- [x] `remove_arabic_diacritics(text, root: true)`, `arabic_word_root`, `analyze_arabic_word`
- [x] Show root on word pages; tests added; ~91% vs Quranic Arabic Corpus gold roots
- [x] Regenerate content (`ruby scripts/generate-verses.rb`) so word pages include roots
- [x] Root index pages grouping all words of a root

### Strip Prefixes/Postfixes and Return Roots by Default
- [x] `remove_arabic_diacritics` returns roots by default; `root: false` returns stems; old behaviour kept as `strip_arabic_diacritics`
- [x] One analysis path for every word (particles, pronouns, divine name, irregular words included) so prefixes are always stripped
- [x] Vowel-driven rules: long-vowel agreement, tanwin/article ⇒ noun, imperative endings, vowelized particle entries
- [x] Evaluated against Quranic Arabic Corpus segmentation: prefixes 99.4%, postfixes 96.8%, roots 95.1%
- [x] Word index keyed by root with word-form lists; generator clears stale pages; content regenerated; Jekyll build verified

### Filter Root Pages by Word Form
- [x] Word-form chips link to `/words/<root>/<form>/` (paginated, only that form highlighted); "All" chip back to the root
- [x] Shared `write_occurrence_pages` for root and form lists; `form:` front matter
- [x] Fixed invisible "Next →" label on word pages; verified in the browser (desktop and mobile)

### Corrections: Form VIII Assimilation (اصطفیتك)
- [x] `ٱصۡطَفَیۡتُكَ` → `اصطفی` + `تك`, root ص ف و (ط is the assimilated ت of اِفْتَعَلَ, not a root letter)
- [x] ت → ط after ص ض ط ظ, ت → د after د ذ ز; passive اُفْتُعِلَ; ذ + ت → دّ read as ذ (مُدَّكِر)
- [x] Imperfect prefixes never take kasra (نِصۡف stays نصف)

### Corrections: فخور
- [x] `فَخُورٌ` → فخر (فَعُول), not فَ + خور → خیر
- [x] Hollow long vowel: و after damma is always و; ا/ی may be و or ی, never a hamza (وَسِیلَة → وسل); alternatives kept per radical position
- [x] سَوۡفَ added as a particle; فخر added to the common roots

### Corrections: قارون، هامان، إنسی، إستبرق، أبشرتمونی
- [x] `وَقَـٰرُونَ` = وَ + قارون → قرن; `وَهَـٰمَـٰنَ` / `یَـٰهَـٰمَـٰنُ` = وَ / یَا + هامان → همن
- [x] `إِنسِیّ` → نسی (إنس and إنسان stay under أنس); `إِسۡتَبۡرَق` → برق
- [x] `أَبَشَّرۡتُمُونِی` = أَ + بشر + تمونی → بشر; postfixes تمونی / تمون added
- [x] Tests for every word; all 21,106 distinct words compared before and after, only the intended ones changed

### Report a Problem Button
- [x] Button + dialog with an optional note on every page (default layout include)
- [x] Report (page title, address, note) posted to relay.codehospital.com, with success and error messages
- [x] Tested in the browser with intercepted relay calls: accepted, rejected, rate limited, offline; desktop and mobile
- [ ] Set `relay_callback_token` in `_config.yml` (the button is left out until then)

### Corrections: Bismillah Is Not Part of the First Verse
- [x] Verse words and word index are built from the verse without its opening Bismillah (112 surahs)
- [x] At-Tin and Al-Qadr (`بِّسۡمِ` with a shadda) recognised as well
- [x] Al-Fatihah 1:1 stays the Bismillah itself; verse numbering unchanged; tests added

### Bismillah as Verse 1 of Every Surah
- [x] Numbered as verse 1 with its own page in all surahs but At-Tawbah; following verses move up by one (6,348 verses)
- [x] Surah numbering in `_data/surahs.json`, read by the home page search, random verse and verse navigation
- [x] All generated verse pages, links and counts checked; tests added

### Corrections: هنالك
- [x] `هُنَالِكَ`, `هُنَاكَ` and `هَـٰهُنَا` are the particle هنا; tests added

### Corrections: أئمة
- [x] `أَىِٕمَّةَ` and `أَىِٕمَّةࣰ` are one form (أمم); weight أَفِعَّة added for nouns, which also fixes أذلة، أعزة، أكنة، أشحة، أجنة، أهلة; tests added

### Corrections: أم الكتاب، أمهات
- [x] `أُمُّ ٱلۡكِتَـٰبِ` = أم + كتاب and `أَبَشَّرۡتُمُونِی` → بشر verified (the live site still ran the previous version)
- [x] `أُمَّهَـٰت` joined أم under أمم; tests added

### Corrections: واخشونی
- [x] `وَٱخۡشَوۡنِی` → خشی with the whole family of اِفْعَوْا imperatives (weight `اِفْعَ` before و)
- [x] `تَخۡشَىٰ` and the other تَفْعَلُ verbs ending in ی no longer get invented roots (known root wins a tie of the same split)
- [x] Every distinct word compared before and after; tests added

### Corrections: أم / أمم
- [x] `أُمّ` and its plural `أُمَّهَـٰت` on their own page `أمّ`, not mixed with أ م م (أمة، إمام) nor with the particle أَم; tests added

### Fix `jekyll serve` Watcher Crash
- [x] Reproduced the encoding error on a small site with Arabic folder names and fixed it in `_plugins/watch_arabic_paths.rb`

### Nahj al-Balagha, al-Kafi and al-Faqih; Long Texts in Short Lines
Request: "متن نهج البلاغه رو هم اضافه کن. متن های طولانی رو به جمله های کوتاه تر جدا کن تا شبیه ایه های قران بشه" — then also al-Kafi and Man La Yahduruhu al-Faqih (asked for from shialibrary.com; its terms forbid scraping and republishing, so taken from Thaqalayn, CC BY 4.0)
- [x] Sources: WWGTX/NahjulBalaghah (+ sayings 471–480 from OpenShiaLib), Thaqalayn for al-Kafi and al-Faqih; `scripts/fetch-sources.rb` → `sources/*.json.gz`
- [x] Nahj al-Balagha: Subhi al-Salih numbering, split only at sentence ends, one page per sentence, contents and item pages
- [x] Hadith: chain of narrators set apart, text split at sentence ends and speaker changes, one page per hadith, contents per volume
- [x] Quran verses shown in lines after ۚ ۗ ۘ (every verse that has them; numbering unchanged)
- [x] Shared root index: tabs per book; Nahj al-Balagha listed in full, hadith books as count + first 20 lines (full lists would exceed GitHub Pages' 1 GB)
- [x] Fixed the missing `/words/الذی/` page (old ال merge removed)
- [x] Tests (`scripts/test_text_units.rb`), README, CHANGELOG; site built (≈720 MB, ≈55,000 pages) and checked in the browser
- [ ] Root analysis is tuned to the Quran: words found only in the other books get wrong roots more often (مدحته → دحت, لصفته → صفت)

### Names of Several Words
Request: "names like أَمِيرَ الْمُؤْمِنِينَ and أَبُو عَبْدِ الله should have their own page, we dont need their roots"
- [x] Curated list in `lib/names.rb`: titles, frequent kunyas, ابن أبي … narrators, Quran names (بنو إسرائيل، ذو القرنين …)
- [x] One link per name to `/names/<name>/`, every occurrence listed; names index at `/names/`
- [x] Words of names left out of the root counts (Quran included); names in chains of narrators linked and counted
- [x] Matching across cases, spellings and prefixes; kunya after بن/ابن and «أبي» = "my father" excluded; tests in `scripts/test_names.rb`

### A Page for Every Narrator
Request: "all the narators should have their own pages"
- [x] `lib/narrators.rb` cuts each chain of narrators of al-Kafi and al-Faqih into narrators; unnamed people (أبيه، رجل، عدة من أصحابنا) skipped
- [x] One page per narrator at `/names/<narrator>/` (spellings and cases joined, curated names shared), every chain listed; list at `/narrators/`
- [x] Narrators linked in every chain on the hadith pages; rare narrators (< 3 chains) out of the sitemap to stay under 50,000 addresses
- [x] Tests (`scripts/test_narrators.rb`), README, CHANGELOG; regenerated, built (805 MB), checked in the browser
- [ ] A page is per name, not per person: short names (علي، أحمد، حماد) mix different people; telling them apart needs a narrator database (rijal)

### Lines Listed Once
Request: "when a word is repeated more than once in a sentense, it's repeated for every occurance in the page, but it has to be there only once"
- [x] `write_occurrence_pages` lists each line (verse, sentence, chain) once, every occurrence highlighted; counts unchanged
- [x] Regenerated; no list among the 30,994 pages repeats a line

### Form Filter Covers the Books
Request: "when filtering by form, the filter should apply to the books too"
- [x] Book index keeps each word's form; chips cover all sources; form pages show the form's counts per book and its first 5 lines in each book
- [x] Forms found once link straight to their line; form pages out of the sitemap; site 912 MB (a full per-form list in every book would pass 1.1 GB)
- [x] Regenerated, built, checked in the browser
- [ ] Full per-form lists in Nahj al-Balagha (not only 5 lines) would need about 150 MB more

### Hadith Text Under Listed Chains
Request: "under names show the content in the listing too, not just the narator part, maybe show the first part of content and the rest should be expandable"
- [x] Each listed chain shows the first 20 words of its hadith; "Whole hadith" (`<details>`) loads the rest from the hadith page on opening
- [x] Tests, regenerated, built (945 MB), checked in the browser: opening, closing, spacing of the loaded lines

- [x] "show the whole hadith if it's less than a few lines": whole up to 50 words (75% of listings), else 20 words + button
- [x] "words expandable hadith are clickable, but words in shorter already expanded hadith are not, all words should be clickable": the shown text and the 20-word preview link words to roots and names to pages (`link_text_words`); 886 MB of files

### Narrators Index Like the Word Index
Request: "create a page for narators like the page we have for Words"
- [x] `/narrators/`: letter cards with counts + 24 most frequent; letter pages `/narrators/<code>/`, 96 per page, paginated; narrator cards (wider, smaller font, right to left)
- [x] Narrators in the top menu; old `.narrator-list` styles removed
- [x] Regenerated, built (889 MB, sitemap 43,337), checked in the browser: index and a letter page

### Broken Characters in al-Kafi
Request: "can u see the problem with unicode characters in http://127.0.0.1:4000/kafi/4/115/#isnad"
- [x] U+FFFD pairs come from ThaqalaynAPI's data (pinned and latest commit); 45 hadiths, one lost character each
- [x] `lib/source_repairs.rb`: [volume, id] → [broken, repaired], each a single character, chosen by corpus frequency and context; applied in `load_source`; warnings for stale repairs and remaining U+FFFD
- [x] Test `scripts/test_source_repairs.rb`; regenerated, 0 pages with U+FFFD
- [ ] Open: many Thaqalayn addresses in the data use another book number than the volume and some give 404 (kafi 12,796 of 14,245, faqih 4,749 of 6,323 differ) — not yet checked which are wrong

## Current Prompt
**Task**: "can u see the problem with unicode characters in http://127.0.0.1:4000/kafi/4/115/#isnad" — done (see "Broken Characters in al-Kafi")

**Task**: "create a page for narators like the page we have for Words" — done (see "Narrators Index Like the Word Index")

**Task**: "words expandable hadith are clickable, but words in shorter already expanded hadith are not, all words should be clickable" — done (see "Hadith Text Under Listed Chains")

**Task**: "show the whole hadith if it's less than a few lines" — done (see "Hadith Text Under Listed Chains")

**Task**: "when filtering by form, the filter should apply to the books too" — done (see "Form Filter Covers the Books")

**Task**: "when a word is repeated more than once in a sentense, it's repeated for every occurance in the page, but it has to be there only once" — done (see "Lines Listed Once")

**Task**: "all the narators should have their own pages" — done (see "A Page for Every Narrator")

**Task**: "names like أَمِيرَ الْمُؤْمِنِينَ and أَبُو عَبْدِ الله should have their own page, we dont need their roots"
- Asked first: which names (curated list), isnad (linked too), Quran (included), name page (every occurrence)

**Task**: "in many places i see ثُمَّ connected to the word before it"
- [x] The text had its spaces; the hadith splitter broke the line before قَالَ and left ثُمَّ / وَ at the end of the line before. Connectives before a speech verb now move to the new line

**Task**: "in /words/بعدهثم/ the words in books are not clickable like quran"
- [x] بعدهثم was ثُمَّ glued to the word before it in the source: separated before splitting
- [x] Hadith samples on root pages are linked word by word, cut to 10 words around the root to keep the site under 1 GB

## Project Structure
```
/Users/maysam/Workspace/aralel/indented/
├── _layouts/            # Jekyll layouts (default, verse, word)
├── _verses/             # 6,348 verse markdown files (Jekyll collection)
├── _books/              # ~24,000 pages of Nahj al-Balagha, al-Kafi, al-Faqih (Jekyll collection)
├── sources/             # Texts of the books (json.gz, from scripts/fetch-sources.rb)
├── _words/              # ~7,800 root/particle pages (Jekyll collection)
├── words/               # Paginated letter pages
│   ├── 1569/           # Letter ء pages
│   │   ├── index.html  # Page 1
│   │   └── page/       # Pages 2-9
│   ├── 1571/           # Letter أ pages
│   └── ...             # 34 letters total
├── admin/               # Decap CMS admin interface
├── assets/
│   └── css/
│       └── style.css    # Main styles
├── scripts/
│   └── generate-verses.rb  # Ruby script for generation
├── _config.yml          # Jekyll configuration
├── Gemfile              # Ruby dependencies
├── words.html           # Main alphabet index
└── quran-uthmani.txt    # Source Quran text
```

## Commands
- `bundle install` - Install Ruby dependencies
- `ruby scripts/generate-verses.rb` - Generate all content (verses, words, alphabet, letter pages)
- `bundle exec jekyll serve` - Run dev server at http://localhost:4000
- `bundle exec jekyll build` - Build static site to _site/

