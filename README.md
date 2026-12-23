# Quran Verses Website

A static website with all verses of the Holy Quran, Nahj al-Balagha, al-Kafi and Man La Yahduruhu al-Faqih in Arabic, with a shared root index, built with Jekyll and Decap CMS.

## Features

- **Individual Verse Pages**: Each verse has its own dedicated page with full navigation; verses with pause marks (ۚ ۗ ۘ) are shown in lines
- **Nahj al-Balagha**: 241 sermons, 79 letters and 480 sayings (Subhi al-Salih numbering), one page per sentence
- **Al-Kafi and Man La Yahduruhu al-Faqih**: one page per hadith, its chain of narrators set apart and its text in short lines
- **Root Index**: Browse the ~2,100 roots and particles of the Quran alphabetically
- **Root Pages**: Each root lists its word forms and all their occurrences across the Quran, every occurrence in Nahj al-Balagha, and the count and first 20 occurrences in al-Kafi and al-Faqih
- **Arabic RTL Support**: Proper right-to-left text rendering with Amiri font
- **Root-Based Indexing**: Prefixes and postfixes stripped and every word reduced to its root using its vowels and weight (وزن)
- **Responsive Design**: Works beautifully on desktop and mobile devices
- **Problem Reports**: A button on every page sends a report about that page to relay.codehospital.com
- **Decap CMS**: Content management interface at `/admin/`
- **Fast Static Site**: Built with Jekyll for optimal performance

## Setup

### Prerequisites
- Ruby (v2.7 or higher)
- Bundler gem (`gem install bundler`)

### Installation

1. Install dependencies:
```bash
bundle install
```

2. Generate verse and word files from quran-uthmani.txt:
```bash
ruby scripts/generate-verses.rb
```

3. Build the site:
```bash
bundle exec jekyll build
```

4. Or serve locally for development:
```bash
bundle exec jekyll serve
```

The site will be available at `http://localhost:4000`

## Project Structure

```
├── _layouts/            # Jekyll layouts
│   ├── default.html     # Base layout
│   ├── verse.html       # Verse page template
│   └── word.html        # Word page template
├── _verses/             # Generated verse markdown files (6348 files)
├── _books/              # Generated pages of Nahj al-Balagha, al-Kafi, al-Faqih (~24,000 files)
├── _words/              # Generated root/particle pages
├── admin/               # Decap CMS admin interface
│   ├── config.yml       # CMS configuration
│   └── index.html       # CMS entry point
├── assets/
│   └── css/
│       └── style.css    # Main styles
├── _data/
│   └── words.json       # Word index data
├── scripts/
│   ├── generate-verses.rb  # Script to generate verse, book and word files
│   └── fetch-sources.rb    # Downloads the texts of the books into sources/
├── lib/
│   ├── arabic_utils.rb     # Root analysis
│   ├── text_units.rb       # Splitting long texts into short lines
│   ├── source_repairs.rb   # Repairs of broken characters in the downloaded texts
│   └── books.rb            # Pages of the books and their words for the root index
├── sources/             # Texts of Nahj al-Balagha, al-Kafi, al-Faqih (json.gz)
├── quran-uthmani.txt    # Source Quran text (Uthmani script)
├── _config.yml          # Jekyll configuration
└── Gemfile              # Ruby dependencies
```

## Generating Content

The `generate-verses.rb` script processes the Quran text and creates:
- **6,348 verse pages** in `_verses/`
- **Surah numbering** in `_data/surahs.json`
- **~2,100 root and particle pages** in `_words/`
- **Word index page** at `/words/`
- **Word occurrence data** in `_data/words.json`

It also writes the pages of Nahj al-Balagha, al-Kafi and al-Faqih to `_books/` (about 24,000 pages) from the
texts in `sources/`, and adds their words to the root pages. A full run takes about three minutes.

To regenerate all content:
```bash
ruby scripts/generate-verses.rb
```

## Nahj al-Balagha and the Hadith Books

| Book | Pages | Source |
|---|---|---|
| Nahj al-Balagha | `/nahj/`, `/nahj/sermon/1/`, `/nahj/sermon/1/2/` (sentence 2 of sermon 1); also `letter`, `saying` | [WWGTX/NahjulBalaghah](https://github.com/WWGTX/NahjulBalaghah); sayings 471–480 from [OpenShiaLib/nahj-al-balagha](https://github.com/OpenShiaLib/nahj-al-balagha) (Subhi al-Salih edition) |
| Al-Kafi (8 volumes, 14,245 hadiths) | `/kafi/`, `/kafi/1/` (contents of volume 1), `/kafi/1/7/` (hadith 7 of volume 1) | [Thaqalayn](https://thaqalayn.net/), CC BY 4.0 |
| Man La Yahduruhu al-Faqih (5 volumes, 6,323 hadiths) | `/faqih/`, `/faqih/1/`, `/faqih/1/7/` | [Thaqalayn](https://thaqalayn.net/), CC BY 4.0 |

Hadith addresses use Thaqalayn's place of the hadith in its volume; the page shows the hadith's own number in
its chapter and links to it on Thaqalayn. Nahj al-Balagha follows the numbering of Subhi al-Salih (241 sermons,
79 letters, 480 sayings). WWGTX has no sayings after 470, so 471–480 come from OpenShiaLib, whose vowels are
less reliable.

The texts are kept, trimmed to what the site uses, in `sources/*.json.gz` (committed, so builds need no
network). To download them again, from the commits pinned in the script:

```bash
ruby scripts/fetch-sources.rb
```

In Thaqalayn's data of al-Kafi 45 hadiths have a letter or vowel mark broken into two U+FFFD replacement
characters (يُونُ��َ). `lib/source_repairs.rb` restores each word when the texts are loaded, leaving the files as
downloaded; the generator warns if a repair no longer matches or a text still has U+FFFD
(test: `ruby scripts/test_source_repairs.rb`).

Thaqalayn's texts are licensed CC BY 4.0: every hadith page names Thaqalayn, links to the hadith there and to
the licence, and lists the changes (lines, chain of narrators set apart, word links). Keep that note when
changing the pages. WWGTX/NahjulBalaghah publishes no licence; the text is the classical Arabic of the book.

### Short lines

Long texts are shown in short lines, like verses (`lib/text_units.rb`, tests in `scripts/test_text_units.rb`):

- **Quran**: a verse goes on in a new line after the pause marks ۚ (permitted stop), ۗ (stop preferred) and ۘ
  (stop required). The verse keeps its number and address; only its display changes.
- **Nahj al-Balagha**: a new sentence after `.` `!` `?` `؟` and at a new paragraph. Each sentence has its own page.
  Some sentences stay long (up to 275 words) where the source has no punctuation.
- **Hadith**: the chain of narrators (isnad) gets a line of its own and is not linked or counted in the root
  index. It ends at the speech verb after the Prophet or an Imam (`… (عَلَيْهِ السَّلام) قَالَ`), at a colon
  (al-Faqih), at the last narrator's `قَالَ` a few words after the last `عَنْ`, or at the Imam's honorific; it is
  found for 97% of al-Kafi and 87% of al-Faqih. The text then breaks at the end of a sentence and where the
  speaker changes (`فَقَالَ`, `قُلْتُ`, `قَالَ` …, after at least three words). Hadiths have little punctuation,
  so some lines stay long.

## Verse Numbering

The Bismillah is verse 1 of every surah except At-Tawbah, which has none. In all surahs but Al-Fatihah and
At-Tawbah the numbers are therefore one higher than in editions that leave the Bismillah unnumbered:
`الۤمۤ` is 2:2 here and 2:1 there. `quran-uthmani.txt` keeps the Bismillah on the line of the verse after it;
`number_surah_verses` in `lib/arabic_utils.rb` separates the two.

## Word Indexing

The word index is organised by root (جذر), like a Quran concordance (المعجم المفهرس):
- Every word is stripped of its prefixes (وَ فَ بِ لِ كَ سَ ال …) and postfixes (pronouns, plural/dual and
  verb endings) and reduced to its root, e.g. `بِأَحۡكَمِ` and `ٱلۡحَـٰكِمِینَ` both go to the page of `ح ك م`
- Each root page lists the word forms built on it (أحكم، حاكم، حكیم، حكمة … with counts) and every verse
  where they occur, with those words highlighted
- The word forms are filters: clicking one (e.g. أحكم) shows only its occurrences at `/words/<root>/<form>/`,
  and "All" returns to the whole root. The forms and their counts cover the Quran and the books together, and the
  filter applies to the books too: the form's page has the tabs with that form's counts in each book, every verse
  of the form, then its first 5 lines in Nahj al-Balagha, al-Kafi and al-Faqih. A form found only once has no page:
  its chip leads straight to that line. Form pages are left out of the sitemap (the root pages are in it); with
  them the site is about 946 MB
- Particles and pronouns (من، على، الذین، هم …) have no root and keep their own pages
- Roots and particles are organised alphabetically by their first letter
- Tabs on each root page give the number of occurrences in each book. The Quran's occurrences are at
  `/words/<root>/` and Nahj al-Balagha's at `/words/<root>/nahj/`, both complete. For al-Kafi and al-Faqih the
  page shows the count and the first 20 lines (`/words/<root>/#kafi`): their full lists would be about 4–5 GB,
  over the 1 GB limit of GitHub Pages
- A root found only in the other books still gets a page ("does not appear in the Quran")
- Names and titles of several words have their own page at `/names/<name>/` (index at `/names/`) listing every
  occurrence in all books, chains of narrators included: أمير المؤمنين، رسول الله، علي بن أبي طالب، kunyas such as
  أبو عبد الله، أبو جعفر، أبو الحسن، narrators like ابن أبي عمير, and in the Quran بنو إسرائيل، ذو القرنين … Their
  words link to the name as one link and are not counted under their roots. A name matches in every case and
  with a prefix on its first word (وَأَمِيرُ، لابِي، یَـٰبَنِیۤ); a kunya right after بن/ابن belongs to a longer name
  and is not linked. The list is curated in `lib/names.rb`, since «أَبِي» alone often means "my father"; add a name
  there (tests: `ruby scripts/test_names.rb`). A page is per name, not per person: أبو عبد الله is usually Imam
  al-Sadiq but not always
- Every narrator of the chains of narrators of al-Kafi and al-Faqih has a page at `/names/<narrator>/` with
  every chain they are in (4,455 narrators; index at `/narrators/` like the word index: a card per first letter, the 24 most frequent, then each letter's narrators alphabetically at `/narrators/<letter code>/`, 96 to a page, also in the top menu), and each narrator in a chain links to it.
  `lib/narrators.rb` cuts a chain at عَنْ, commas, a joined وَ between two narrators (وَالْحُسَيْنِ، وَزُرَارَةَ), the
  verbs of narrating (حَدَّثَنِي، رَوَى، سَمِعْتُ …) and the honorifics; people named only by a relation or not at all
  (أَبِيهِ، عَنْ رَجُلٍ، عِدَّةٌ مِنْ أَصْحَابِنَا، عَمَّنْ أَخْبَرَهُ) get no page. Spellings and cases join one page
  (أَبُو / أَبِي / أَبَا، ابْن / بْن، عبدالله); a narrator in the curated name list is that name's page. As with
  names, a page is per name, not per person (علي may be علي بن إبراهيم or Imam Ali). Narrators found in fewer
  than 3 chains are left out of the sitemap to keep it under 50,000 addresses (tests:
  `ruby scripts/test_narrators.rb`)
- On name and narrator pages each listed chain shows its hadith under it: whole when it has up to 50 words (three
  or four lines, three listings in four), else its first 20 words, and "Whole hadith" opens the rest, loaded from the hadith's page when opened (`assets/js/chain-text.js`). Every word shown, from the start or
  loaded, links to its root and every name to its page. The whole texts are not written into the listings: that would add some 60 MB to the 73,000 listed chains

The analysis was built and measured on the Uthmani Quran. It reads the ordinary spelling of the other books
(ي, ْ, ا for ٱ) as well, but words that do not occur in the Quran get wrong roots more often, e.g. `مِدْحَتَهُ`
→ دحت instead of مدح, `لِصِفَتِهِ` → صفت instead of وصف.

### Root extraction

`lib/arabic_utils.rb` analyses each vowelized Uthmani word as prefixes + a weight (وزن) + postfixes.
The word is split into letters with their vowels; prefixes are peeled off only when their vowel fits
(بِ with kasra, وَ/فَ with fatha, the article with a silent or sukun lam …); the stem is matched
against vowelized weights built on ف ع ل (فَاعِل, مَفْعُول, أَفْعَل, اِسْتَفْعَلَ, یَفْعُلُ, hollow, defective,
geminate and assimilated variants). A weight whose vowels clash with the word is ruled out, a long
vowel must match the vowel before it, an imperfect prefix never takes kasra, tanwin or the article rule
out verb weights, and the ت of اِفْتَعَلَ may appear as ط or د (اِصۡطَفَى ← ص ف و). A list of
frequent Quranic roots breaks ties between equally good readings (قال → قول, not قیل).

```ruby
remove_arabic_diacritics("بِأَحۡكَمِ ٱلۡحَـٰكِمِینَ")              # => "حكم حكم"   (roots)
remove_arabic_diacritics("بِأَحۡكَمِ ٱلۡحَـٰكِمِینَ", root: false) # => "أحكم حاكم" (prefixes/postfixes stripped only)
strip_arabic_diacritics("بِأَحۡكَمِ ٱلۡحَـٰكِمِینَ")               # => "بأحكم حاكمین" (diacritics only, as before)
analyze_arabic_word("بِـَٔایَـٰتِنَا")
# => { root: "أیی", stem: "آیة", kind: :root, weight: "فَعل", proclitics: ["ب"], suffix: "اتنا" }
```

Measured against the Quranic Arabic Corpus segmentation: prefixes are stripped correctly for 99.5% of
words, postfixes for 96.9%, and 95.3% of root-bearing words get the corpus root.

Run the tests with `ruby scripts/test_remove_arabic_diacritics.rb`.

A word that no weight explains is returned whole as its own "root" (`kind: :unknown`). The tests read the whole
corpus and fail when any word other than a short, documented list is left unanalysed, so a new grammatical
error class shows up as a failing test instead of a silent wrong root. Proper names, loanwords and a few
irregular nouns live in `ARABIC_NAME_AND_LOANWORD_ENTRIES` in `lib/arabic_utils.rb`.

Access the word index at: `/words/`

## Decap CMS

The Decap CMS loads directly from CDN and works out of the box.

To use Decap CMS locally with authentication:

1. Run Jekyll server:
```bash
bundle exec jekyll serve
```

2. Access the admin at `http://localhost:4000/admin/`

For production deployment with Netlify, configure Git Gateway in Netlify Identity settings.

## Problem Reports

Every page has a "Report a problem with this page" button. It sends the page title, its address and an
optional note to [relay.codehospital.com](https://relay.codehospital.com), which forwards them to the
recipients of one observer. To turn it on, create an observer there and put the token from its endpoint
URL (`https://relay.codehospital.com/callback/<token>`) in `_config.yml`:

```yaml
relay_callback_token: "<token>"
```

The token is visible in the published pages, so use an observer made only for these reports. While the
setting is empty, the button is left out.

## Deployment

This site can be deployed to any static hosting service that supports Jekyll.

### Netlify
1. Connect your repository
2. Build command: `ruby scripts/generate-verses.rb && bundle exec jekyll build`
3. Publish directory: `_site`

### GitHub Pages
The workflow in `.github/workflows/deploy.yml` runs `ruby scripts/generate-verses.rb` and `bundle exec jekyll build`
and publishes `_site`. The texts come from the committed `sources/` folder, so the build needs no download.
The built site is about 700 MB in about 55,000 pages, under the 1 GB limit of GitHub Pages; adding more
books to the root index in full would pass it.

## Development

Common commands:
```bash
# Install dependencies
bundle install

# Generate verse and word content
ruby scripts/generate-verses.rb

# Build the site
bundle exec jekyll build

# Serve locally with live reload
bundle exec jekyll serve

# Serve with drafts
bundle exec jekyll serve --drafts
```
