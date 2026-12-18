# frozen_string_literal: true

# Run: ruby fastlane/test/release_notes_test.rb (from bibliogenius-app/)
require 'minitest/autorun'
require 'tmpdir'
require_relative '../release_notes'

class ReleaseNotesTest < Minitest::Test
  def block(locales, text = 'Fixes.')
    locales.map { |l| "<#{l}>\n#{text}\n</#{l}>" }.join("\n\n")
  end

  def source(short: ReleaseNotes::SOURCE_LOCALES, full: ReleaseNotes::SOURCE_LOCALES, short_text: 'Fixes.', full_text: 'Fixes.')
    "# comment\n=== SHORT ===\n#{block(short, short_text)}\n\n=== FULL ===\n#{block(full, full_text)}\n"
  end

  def test_parses_both_blocks_and_ignores_comments
    notes = ReleaseNotes.parse(source(full_text: "Line 1\nLine 2"))
    assert_equal 'Fixes.', notes[:short]['fr-FR']
    assert_equal "Line 1\nLine 2", notes[:full]['bg']
  end

  def test_complete_source_is_valid
    assert_empty ReleaseNotes.validate(ReleaseNotes.parse(source))
  end

  def test_missing_listing_locale_is_named_per_store
    notes = ReleaseNotes.parse(source(full: ReleaseNotes::SOURCE_LOCALES - ['it-IT']))
    errors = ReleaseNotes.validate(notes)
    assert_includes errors, 'apple: no it-IT text for it (full)'
    assert_includes errors, 'microsoft: no it-IT text for it-it (full)'
    assert(errors.none? { |e| e.start_with?('play') })
  end

  def test_text_over_a_store_limit_is_named
    notes = ReleaseNotes.parse(source(short_text: 'a' * 501))
    errors = ReleaseNotes.validate(notes)
    assert_includes errors, 'play fr-FR: 501 characters, limit 500 (short)'
  end

  def test_limit_counts_characters_not_bytes
    notes = ReleaseNotes.parse(source(short_text: 'é' * 500))
    assert_empty ReleaseNotes.validate(notes)
  end

  def test_play_variants_fall_back_to_their_parent_locale
    notes = ReleaseNotes.parse(source)
    notes[:short]['es-ES'] = 'Correcciones.'
    play = ReleaseNotes.for_store(notes, :play)
    assert_equal 'Correcciones.', play['es-419']
    assert_equal play['en-US'], play['en-GB']
    assert_equal 10, play.size
  end

  def test_explicit_variant_wins_over_the_fallback
    text = source.sub('=== FULL ===', "<en-GB>\nColour fixes.\n</en-GB>\n\n=== FULL ===")
    assert_equal 'Colour fixes.', ReleaseNotes.for_store(ReleaseNotes.parse(text), :play)['en-GB']
  end

  def test_apple_uses_its_own_locale_codes
    apple = ReleaseNotes.for_store(ReleaseNotes.parse(source), :apple)
    assert_equal %w[de-DE en-US es-ES fr-FR it pt-BR tr], apple.keys.sort
  end

  def test_rejects_unknown_locale
    error = assert_raises(ReleaseNotes::Error) { ReleaseNotes.parse(source.sub('<bg>', '<xx>').sub('</bg>', '</xx>')) }
    assert_match(/unknown locale xx/, error.message)
  end

  def test_rejects_duplicate_locale
    text = source.sub('=== FULL ===', "<bg>\nAgain\n</bg>\n=== FULL ===")
    assert_raises(ReleaseNotes::Error) { ReleaseNotes.parse(text) }
  end

  def test_rejects_unclosed_tag
    assert_raises(ReleaseNotes::Error) { ReleaseNotes.parse("=== SHORT ===\n<bg>\nText\n") }
  end

  def test_rejects_text_outside_a_tag
    assert_raises(ReleaseNotes::Error) { ReleaseNotes.parse("=== SHORT ===\nstray\n") }
  end

  def test_rejects_empty_text
    notes = ReleaseNotes.parse(source.sub("<bg>\nFixes.\n</bg>", "<bg>\n\n</bg>"))
    assert_includes ReleaseNotes.validate(notes), 'play bg: empty text (short)'
  end

  def test_missing_file_names_the_expected_path
    Dir.mktmpdir do |dir|
      error = assert_raises(ReleaseNotes::Error) { ReleaseNotes.load('9.9.9', dir: dir) }
      assert_includes error.message, File.join(dir, '9.9.9.txt')
    end
  end

  def test_play_changelogs_are_written_where_supply_reads_them
    Dir.mktmpdir do |dir|
      out = File.join(dir, 'android')
      FileUtils.mkdir_p(File.join(out, 'xx-STALE'))
      ReleaseNotes.write_play_changelogs(ReleaseNotes.parse(source), out, 42)
      assert_equal 'Fixes.', File.read(File.join(out, 'fr-FR', 'changelogs', '42.txt'))
      assert_equal 10, Dir.children(out).size
    end
  end

  def test_microsoft_texts_filter_by_language_prefix
    notes = ReleaseNotes.parse(source)
    assert_equal %w[fr-fr], ReleaseNotes.microsoft_texts(notes, 'fr').keys
    assert_equal %w[pt-br], ReleaseNotes.microsoft_texts(notes, 'PT').keys
    assert_equal %w[bg-bg], ReleaseNotes.microsoft_texts(notes, 'bg-bg').keys
    assert_equal 8, ReleaseNotes.microsoft_texts(notes).size
  end

  def test_microsoft_unknown_language_lists_the_known_ones
    error = assert_raises(ReleaseNotes::Error) { ReleaseNotes.microsoft_texts(ReleaseNotes.parse(source), 'ja') }
    assert_match(/ja.*en-us/, error.message)
  end

  def test_base_version_strips_prerelease_and_build
    Dir.mktmpdir do |dir|
      pubspec = File.join(dir, 'pubspec.yaml')
      File.write(pubspec, "name: app\nversion: 1.8.0-beta.2+441\n")
      assert_equal '1.8.0', ReleaseNotes.base_version(pubspec)
    end
  end
end
