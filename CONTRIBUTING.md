# Contributing to CSV2URLs

## Scope

This project aims to stay small, local-first, and predictable.

Good contributions:

- bug fixes
- importer reliability improvements
- test coverage improvements
- accessibility improvements
- UI polish that does not complicate the workflow
- packaging and documentation improvements

Please avoid large architectural rewrites unless there is a clear functional need.

## Development Setup

Requirements:

- macOS 14.0 or later
- Xcode 26.3 or later

Run locally:

```bash
./script/build_and_run.sh
```

Run tests:

```bash
xcodebuild -project CSV2URLs.xcodeproj -scheme CSV2URLs -destination 'platform=macOS' test
```

## Code Guidelines

- Keep responsibilities narrow and explicit.
- Prefer simple data flow over deep abstraction.
- Preserve deterministic output ordering.
- Avoid introducing external dependencies unless clearly justified.
- Add or update tests for behavior changes in parsing or importing.
- Keep comments in English and only where they add value.

## Pull Requests

Before opening a pull request:

1. Make sure the app builds.
2. Run the unit tests.
3. Keep the change focused.
4. Update documentation if behavior changed.

In your pull request, describe:

- what changed
- why it changed
- how it was tested

## Reporting Issues

When filing a bug report, include:

- macOS version
- Xcode version if relevant
- sample CSV shape
- expected behavior
- actual behavior

If the issue is related to parsing, include a minimal reproducible CSV example when possible.
