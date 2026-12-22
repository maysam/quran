#!/usr/bin/env ruby
# Download the texts of Nahj al-Balagha, al-Kafi and Man La Yahduruhu al-Faqih and keep only what the site
# uses, in sources/*.json.gz (committed, so generate-verses.rb and the CI build need no network).
#
#   ruby scripts/fetch-sources.rb
#
# Every download is pinned to a commit, so a run gives the same files until the commits below are changed.
#
# Nahj al-Balagha (Subhi al-Salih numbering: 241 sermons, 79 letters, 480 sayings)
#   WWGTX/NahjulBalaghah: sermons, letters and sayings 1–470 (vowelized and punctuated)
#   OpenShiaLib/nahj-al-balagha (Subhi al-Salih edition, Dar al-Hijra, Qom): sayings 471–480, which WWGTX lacks
# al-Kafi (8 volumes) and Man La Yahduruhu al-Faqih (5 volumes)
#   Thaqalayn (thaqalayn.net, CC BY 4.0), through the data of MohammedArab1/ThaqalaynAPI

require 'fileutils'
require 'json'
require 'net/http'
require 'uri'
require 'zlib'

WWGTX_COMMIT = '79c4ba0e363150eec5d87092fe0a44e472486f16'
OPEN_SHIA_LIB_COMMIT = '242b2af4dff292e672edacd473ef19022c666907'
THAQALAYN_API_COMMIT = '6d50a8635cbbde6ae197be42df0feb1259ff3d33'

WWGTX_BASE = "https://raw.githubusercontent.com/WWGTX/NahjulBalaghah/#{WWGTX_COMMIT}"
OPEN_SHIA_LIB_BASE = "https://raw.githubusercontent.com/OpenShiaLib/nahj-al-balagha/#{OPEN_SHIA_LIB_COMMIT}"
THAQALAYN_BASE = "https://raw.githubusercontent.com/MohammedArab1/ThaqalaynAPI/#{THAQALAYN_API_COMMIT}/V2/ThaqalaynData"

# Thaqalayn book number (its data file and its URLs, thaqalayn.net/hadith/<book>/...) of each volume
KAFI_BOOK_NUMBERS = { 1 => 1, 2 => 2, 3 => 3, 4 => 4, 5 => 5, 6 => 6, 7 => 7, 8 => 8 }.freeze
FAQIH_BOOK_NUMBERS = { 1 => 34, 2 => 35, 3 => 36, 4 => 37, 5 => 38 }.freeze

SOURCES_DIR = File.join(__dir__, '..', 'sources')

def download_json(url)
  uri = URI(url)
  response = Net::HTTP.start(uri.host, uri.port, use_ssl: true, open_timeout: 15, read_timeout: 120) do |http|
    http.get(uri.request_uri)
  end
  abort "Download failed (#{response.code}): #{url}" unless response.is_a?(Net::HTTPSuccess)
  JSON.parse(response.body.force_encoding('utf-8'))
end

def write_source(file_name, data)
  FileUtils.mkdir_p(SOURCES_DIR)
  path = File.join(SOURCES_DIR, file_name)
  Zlib::GzipWriter.open(path) { |gzip| gzip.write(JSON.pretty_generate(data)) }
  puts "Wrote #{path} (#{(File.size(path) / 1024.0).round} KB)"
end

# OpenShiaLib writes Persian ی and ک; WWGTX, whose text these sayings join, writes Arabic ي and ك
def arabic_letters(text)
  text.tr('یک', 'يك').gsub("\u200C", ' ').gsub(/[ \t]+/, ' ').strip
end

def fetch_nahj
  puts 'Nahj al-Balagha…'
  sermons = download_json("#{WWGTX_BASE}/nahj_khutab.json")
  letters = download_json("#{WWGTX_BASE}/nahj_kutub.json")
  sayings = download_json("#{WWGTX_BASE}/nahj_hikam.json")
  abort "Expected 241 sermons, 79 letters, 470 sayings from WWGTX" unless [sermons, letters, sayings].map(&:length) == [241, 79, 470]

  book = download_json("#{OPEN_SHIA_LIB_BASE}/content/ar/book.json")
  # the chapters of the sayings are titled by their number ("471-")
  later_sayings = (471..480).map do |number|
    chapter = book['chapters'].find { |candidate| candidate['title'].strip == "#{number}-" }
    abort "Saying #{number} not found in OpenShiaLib" unless chapter
    text = chapter['blocks'].select { |block| block['type'] == 'p' }.map { |block| arabic_letters(block['text']) }.join("\n")
    { 'number' => number, 'title' => '', 'text' => text, 'source' => 'openshialib' }
  end

  entry = lambda do |item|
    { 'number' => item['number'].to_i, 'title' => item['title'].to_s.strip, 'text' => item['text'].to_s.strip, 'source' => 'wwgtx' }
  end

  write_source('nahj.json.gz', {
    'sources' => {
      'wwgtx' => { 'name' => 'WWGTX/NahjulBalaghah', 'url' => "https://github.com/WWGTX/NahjulBalaghah/tree/#{WWGTX_COMMIT}" },
      'openshialib' => { 'name' => 'OpenShiaLib/nahj-al-balagha', 'url' => "https://github.com/OpenShiaLib/nahj-al-balagha/tree/#{OPEN_SHIA_LIB_COMMIT}" }
    },
    'sermons' => sermons.map(&entry),
    'letters' => letters.map(&entry),
    'sayings' => sayings.map(&entry) + later_sayings
  })
end

# Keep the Arabic text and the place of each hadith (volume, book, chapter) and its Thaqalayn address
def fetch_hadith_book(file_name, title, book_numbers)
  puts "#{title}…"
  volumes = book_numbers.map do |volume, book_number|
    hadiths = download_json("#{THAQALAYN_BASE}/#{book_number}.json")
    abort "#{title} volume #{volume}: unexpected data in #{book_number}.json" unless hadiths.all? { |hadith| hadith['volume'].to_i == volume }
    puts "  volume #{volume}: #{hadiths.length} hadiths"
    {
      'volume' => volume,
      'hadiths' => hadiths.sort_by { |hadith| hadith['id'] }.map do |hadith|
        {
          'id' => hadith['id'],
          'category' => hadith['category'].to_s.strip,
          'categoryId' => hadith['categoryId'],
          'chapter' => hadith['chapter'].to_s.strip,
          'chapterInCategoryId' => hadith['chapterInCategoryId'],
          'arabicText' => hadith['arabicText'].to_s.strip,
          'url' => hadith['URL']
        }
      end
    }
  end

  write_source(file_name, {
    'source' => {
      'name' => 'Thaqalayn',
      'url' => 'https://thaqalayn.net/',
      'licence' => 'CC BY 4.0',
      'licence_url' => 'https://creativecommons.org/licenses/by/4.0/',
      'data' => "https://github.com/MohammedArab1/ThaqalaynAPI/tree/#{THAQALAYN_API_COMMIT}"
    },
    'volumes' => volumes
  })
end

fetch_nahj
fetch_hadith_book('kafi.json.gz', 'al-Kafi', KAFI_BOOK_NUMBERS)
fetch_hadith_book('faqih.json.gz', 'Man La Yahduruhu al-Faqih', FAQIH_BOOK_NUMBERS)
