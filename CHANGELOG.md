# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/), and this project adheres to [Break Versioning](https://www.taoensso.com/break-versioning).

## [Unreleased]

### Added

### Changed

### Deprecated

### Removed

### Fixed

### Security

[Unreleased]: https://github.com/hanami/hanami-minitest/compare/v3.1.0...main

## [3.1.0] - 2026-12-21

### Changed

- Declare the `--skip-tests` option for each `hanami generate` command that hanami-minitest hooks into, using Dry CLI's `Registry#option`. hanami-minitest no longer depends on hanami-cli to declare this option. The `--skip-tests` flag works as before. (@timriley in #12)

### Fixed

- Generate `FeatureTest` and `RequestTest` base classes in `test/support/features.rb` and `test/support/requests.rb`, as the README describes. The generated `test/requests/root_test.rb` now inherits from `RequestTest`. (@mddelk in #9, #10)

  Before this fix, feature tests got no database cleaning. The generated `test/support/db.rb` adds cleaning to a top-level `FeatureTest` class, but no tests inherited from that class. No error or warning showed this.

  **Upgrade note:** upgrading the gem does not change the files in your existing 3.0 app. Edit them by hand:

  ```ruby
  # test/support/features.rb
  class FeatureTest < Hanami::Minitest::FeatureTest
    # Add custom feature test helpers here.
  end

  # test/support/requests.rb
  class RequestTest < Hanami::Minitest::RequestTest
    # Add custom request test helpers here.
  end
  ```

  Then make your feature tests inherit from `FeatureTest` (not `Hanami::Minitest::FeatureTest`), and your request tests inherit from `RequestTest` (not `Hanami::Minitest::RequestTest`). This includes `test/requests/root_test.rb`.
- Use the app's inflector when generating tests for `hanami generate slice`, so the module name in the generated test respects the app's custom inflections (such as acronyms). (@timriley in #12)
- Make the `install` hook safe to run more than once by skipping existing files and duplicate additions to `Gemfile` and `.gitignore`. (@timriley in #15)
- Skip existing test files in `hanami generate` commands, instead of overwriting them. A "skip" message is printed for each skipped file. Pass `--force` to overwrite them. (@timriley in #16)

[3.1.0]: https://github.com/hanami/hanami-minitest/compare/v3.0.0...v3.1.0

## [3.1.0.rc1] - 2026-11-27

Pre-release. All changes are included in the 3.1.0 notes above. See the [3.1.0.rc1 CHANGELOG](https://github.com/hanami/hanami-minitest/blob/v3.1.0.rc1/CHANGELOG.md) for the notes as released.

[3.1.0.rc1]: https://github.com/hanami/hanami-minitest/compare/v3.0.0...v3.1.0.rc1

## [3.0.0] - 2026-06-30

### Added

- Create the gem. (@timriley)

[3.0.0]: https://github.com/hanami/hanami-minitest/releases/tag/v3.0.0

## [3.0.0.rc1] - 2026-06-16

### Added

- Create the gem. (@timriley)

[3.0.0.rc1]: https://github.com/hanami/hanami-minitest/releases/tag/v3.0.0.rc1
