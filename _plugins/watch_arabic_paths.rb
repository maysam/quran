# frozen_string_literal: true

# `jekyll serve` / `build --watch` on macOS: rb-fsevent reports the changed folders as raw bytes without an
# encoding, so joining one with an Arabic file name (_words/خشی/…) raised Encoding::CompatibilityError and killed
# the file watcher. Mark the reported paths as the UTF-8 they are.
if RUBY_PLATFORM.include?('darwin')
  require 'listen'
  require 'listen/adapter/darwin'

  module Utf8WatchedPaths
    private

    def _process_changes(changed_folders)
      super(changed_folders.map { |changed_folder| changed_folder.dup.force_encoding(Encoding::UTF_8) })
    end
  end

  Listen::Adapter::Darwin.prepend(Utf8WatchedPaths)
end
