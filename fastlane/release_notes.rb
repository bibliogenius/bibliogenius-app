# frozen_string_literal: true

# Store release notes: one source file per version, checked against each
# store's languages and limits, then cut to each store's format.
#
# Source: fastlane/release_notes/<x.y.z>.txt, with a SHORT block (Google Play,
# TestFlight "What to Test") and a FULL block (App Store "What's New",
# Microsoft Store), each holding one <locale>...</locale> tag per language.
# Lines starting with # outside a tag are comments.
#
# Command line (from bibliogenius-app/):
#   ruby fastlane/release_notes.rb check [x.y.z]      validate, write build/release_notes/
#   ruby fastlane/release_notes.rb microsoft [lang] [x.y.z]
#       copy each Microsoft Store text in turn, or only the languages whose
#       code starts with lang (fr, pt, bg-bg...)
# The version defaults to the one in pubspec.yaml, without its pre-release
# suffix and build number.

require 'fileutils'

module ReleaseNotes
  class Error < StandardError; end

  APP_ROOT = File.expand_path('..', __dir__)
  SOURCE_DIR = File.join(__dir__, 'release_notes')
  OUTPUT_DIR = File.join(APP_ROOT, 'build', 'release_notes')

  # Languages the source must hold: the Play codes of the store listings.
  SOURCE_LOCALES = %w[en-US fr-FR de-DE es-ES it-IT pt-BR tr-TR bg].freeze
  # Play variants: optional in the source, they reuse their parent's text.
  VARIANTS = { 'en-GB' => 'en-US', 'es-419' => 'es-ES' }.freeze
  BLOCKS = { 'SHORT' => :short, 'FULL' => :full }.freeze

  # Store locale code => source locale, per store.
  STORES = {
    play: {
      block: :short, limit: 500,
      locales: (SOURCE_LOCALES + VARIANTS.keys).map { |l| [l, l] }.to_h
    },
    apple: {
      block: :full, limit: 4000,
      locales: { 'en-US' => 'en-US', 'fr-FR' => 'fr-FR', 'de-DE' => 'de-DE', 'es-ES' => 'es-ES',
                 'it' => 'it-IT', 'pt-BR' => 'pt-BR', 'tr' => 'tr-TR' }
    },
    microsoft: {
      block: :full, limit: 1500,
      locales: SOURCE_LOCALES.map { |l| [l == 'bg' ? 'bg-bg' : l.downcase, l] }.to_h
    },
    testflight: {
      block: :short, limit: 4000,
      locales: { 'en-US' => 'en-US' }
    }
  }.freeze

  module_function

  def source_path(version, dir: SOURCE_DIR)
    File.join(dir, "#{version}.txt")
  end

  def load(version, dir: SOURCE_DIR)
    path = source_path(version, dir: dir)
    raise Error, "No release notes for #{version}: write #{path}" unless File.exist?(path)

    parse(File.read(path, encoding: 'UTF-8'))
  end

  # Returns { short: { locale => text }, full: { locale => text } }.
  def parse(text)
    notes = { short: {}, full: {} }
    block = nil
    locale = nil
    lines = []
    known = SOURCE_LOCALES + VARIANTS.keys

    text.each_line.with_index(1) do |raw, number|
      line = raw.chomp
      if locale
        if line.strip == "</#{locale}>"
          raise Error, "line #{number}: #{locale} appears twice in #{block}" if notes[block].key?(locale)

          notes[block][locale] = lines.join("\n").strip
          locale = nil
        else
          lines << line
        end
      elsif (m = line.strip.match(/\A=== (\w+) ===\z/))
        block = BLOCKS[m[1]] or raise Error, "line #{number}: unknown block #{m[1]}"
      elsif (m = line.strip.match(/\A<([A-Za-z0-9-]+)>\z/))
        raise Error, "line #{number}: <#{m[1]}> before any === SHORT === or === FULL ===" unless block
        raise Error, "line #{number}: unknown locale #{m[1]}" unless known.include?(m[1])

        locale = m[1]
        lines = []
      elsif !(line.strip.empty? || line.start_with?('#'))
        raise Error, "line #{number}: text outside a <locale> tag"
      end
    end
    raise Error, "<#{locale}> is not closed" if locale

    notes
  end

  def source_text(notes, block, source_locale)
    notes[block][source_locale] || notes[block][VARIANTS[source_locale]]
  end

  # Returns { store_locale => text } for one store.
  def for_store(notes, store)
    spec = STORES.fetch(store)
    spec[:locales].map { |store_locale, src| [store_locale, source_text(notes, spec[:block], src)] }.to_h
  end

  # Returns the list of problems, empty when every store can be served.
  def validate(notes)
    errors = []
    STORES.each do |store, spec|
      spec[:locales].each do |store_locale, src|
        text = source_text(notes, spec[:block], src)
        if text.nil?
          errors << "#{store}: no #{src} text for #{store_locale} (#{spec[:block]})"
        elsif text.empty?
          errors << "#{store} #{store_locale}: empty text (#{spec[:block]})"
        elsif text.length > spec[:limit]
          errors << "#{store} #{store_locale}: #{text.length} characters, limit #{spec[:limit]} (#{spec[:block]})"
        end
      end
    end
    errors.uniq
  end

  # Writes the layout supply reads: <dir>/<locale>/changelogs/<version_code>.txt.
  # The folder is emptied first: supply sends a blank changelog for any
  # language folder it finds without one.
  def write_play_changelogs(notes, dir, version_code)
    FileUtils.rm_rf(dir)
    for_store(notes, :play).each do |locale, text|
      path = File.join(dir, locale, 'changelogs', "#{version_code}.txt")
      FileUtils.mkdir_p(File.dirname(path))
      File.write(path, text)
    end
    dir
  end

  def microsoft_text(notes)
    for_store(notes, :microsoft).map { |locale, text| "=== #{locale} ===\n#{text}\n" }.join("\n")
  end

  # Microsoft Store texts, all of them or those whose locale starts with prefix.
  def microsoft_texts(notes, prefix = nil)
    texts = for_store(notes, :microsoft)
    return texts if prefix.nil?

    selected = texts.select { |locale, _| locale.start_with?(prefix.downcase) }
    raise Error, "No Microsoft Store language starts with #{prefix} (#{texts.keys.join(', ')})" if selected.empty?

    selected
  end

  def base_version(pubspec = File.join(APP_ROOT, 'pubspec.yaml'))
    m = File.read(pubspec).match(/^version:\s*(\S+)/)
    raise Error, "version: not found in #{pubspec}" unless m

    m[1].split('+', 2).first.split('-', 2).first
  end

  def summary(notes)
    STORES.map do |store, spec|
      longest = for_store(notes, store).values.compact.map(&:length).max
      format('  %-10s %2d languages, longest %4d / %d characters (%s)',
             store, spec[:locales].size, longest, spec[:limit], spec[:block])
    end
  end

  def check!(version)
    notes = load(version)
    errors = validate(notes)
    raise Error, "Release notes #{version} refused:\n  #{errors.join("\n  ")}" unless errors.empty?

    notes
  end

  def cli(args)
    command = args[0]
    # A version looks like x.y.z; any other argument is a language prefix.
    version = args[1..-1].find { |a| a =~ /\A\d+\.\d+\.\d+\z/ } || base_version
    lang = args[1..-1].find { |a| a !~ /\A\d+\.\d+\.\d+\z/ }
    case command
    when 'check'
      notes = check!(version)
      out = File.join(OUTPUT_DIR, version)
      FileUtils.mkdir_p(out)
      File.write(File.join(out, 'microsoft-store.txt'), microsoft_text(notes))
      puts "Release notes #{version}: OK (#{source_path(version)})"
      puts summary(notes)
      puts "  Microsoft Store texts: #{File.join(out, 'microsoft-store.txt')}"
    when 'microsoft'
      notes = check!(version)
      texts = microsoft_texts(notes, lang)
      texts.each_with_index do |(locale, text), i|
        IO.popen('pbcopy', 'w') { |io| io.write(text) }
        print "#{locale} copied (#{text.length} characters)."
        if i < texts.size - 1
          print ' Paste it, then press Enter... '
          $stdin.gets
        else
          puts
        end
      end
    else
      warn 'Usage: ruby fastlane/release_notes.rb check [x.y.z] | microsoft [lang] [x.y.z]'
      return 2
    end
    0
  rescue Error => e
    warn e.message
    1
  end
end

exit(ReleaseNotes.cli(ARGV)) if $PROGRAM_NAME == __FILE__
