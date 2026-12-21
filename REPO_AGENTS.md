# Homebrew Assistant Recipes — Repository Instructions

Read the shared `AGENTS.md` first. This is the recipe catalog repository
`fahlman/HomebrewAssistantRecipes`, not the Homebrew Assistant app.

## Layout and documentation

- Repository content lives under `Homebrew Assistant Recipes/`. Read its
  `README.md`, `CONTRIBUTING.md`, `SECURITY.md`, and
  `Documents/RecipeFormatReference.md`.
- Recipes live at `Homebrew Assistant Recipes/Recipes/<name>.hbarecipe/`.
  The canonical manifest is `Contents/Recipe.plist`; localized strings live in
  `Contents/Resources/<language>.lproj/Recipe.strings`.
- `Homebrew Assistant Recipes/Tools/RecipeValidator/` is a Swift package that checks
  recipes against the format reference. The reference owns the rules; change a rule
  there and in the validator in the same pull request.
- The format reference owns the recipe format; the other documents point to it.
  `Homebrew Assistant Recipes/Schemas/Recipe.schema.json` is an empty file and
  defines nothing. Preserve this metadata format; the shared SwiftUI defaults do
  not turn recipe packages into Swift applications.

## Recipe rules and verification

- Recipes describe what to download and verify; do not bundle homebrew binaries.
  Distribution goes through the app's official verified catalog, not manual
  opening or import of loose `.hbarecipe` directories.
- Use stable official upstream URLs and SHA-256 checksums for remote downloads.
  The ZIP file's own folders decide where files go: only `apps/` and `wads/` are
  installed. Reject ZIP files with absolute paths or parent traversal.
  Localization supplies text, never installation behavior.
- Include English strings. When the upstream version changes, update `baseURL`,
  `filename`, and `checksumSHA256` together, and check the ZIP layout again.
  `schemaVersion` is the only version key; it changes only with the format.
- Follow the contribution checklist: validate plist structure and schema fields,
  localization, upstream identity, checksums, and the ZIP layout. Do not claim
  a download or installation was tested without actually verifying it.
- Follow `SECURITY.md` for private vulnerability reporting; do not publish
  sensitive vulnerability details in an ordinary public issue.

## Checks

Run from the repository root. Choose by what changed:

| Change | Check |
| --- | --- |
| A recipe, or the format reference's rules | `swift run --package-path "Homebrew Assistant Recipes/Tools/RecipeValidator" validate-recipes "Homebrew Assistant Recipes/Recipes"` |
| The validator, or the format reference's rules | `swift test --package-path "Homebrew Assistant Recipes/Tools/RecipeValidator"`, then the recipe check above |
| Other documents only | `git diff --check`, and that changed links resolve |

The recipe check works offline. It ends with `No problems found.` and exit code
0; exit code 1 means a recipe breaks a rule, and 2 that the check couldn't run.
It can't tell whether an upstream source is official, whether a checksum matches
its file, or what a ZIP file contains. Say which of those were checked by hand.

## Toolchain

Recipes are metadata, so no compiler or deployment target applies to them, and
the root Xcode project only organizes files; it has no targets. The settings
below are for the Swift package `Homebrew Assistant Recipes/Tools/RecipeValidator`,
which no app uses. Checked 2026-12-21 on Apple's
[releases](https://developer.apple.com/news/releases/) and
[Swift.org](https://www.swift.org/install/macos/):

| Setting | Value |
| --- | --- |
| Swift compiler | Apple Swift 6.4.4 (`swiftlang-6.4.4.3.6`), from Xcode 27.3 (`27C47`); Swift.org's newest is also 6.4.4 |
| Swift language mode | 6, tools version 6.4 |
| macOS SDK | 27.3 |
| Minimum macOS | 27.3 |

macOS 27.3.1 is newer than this minimum. The development Mac still runs 27.3, so
the package keeps 27.3 until the next toolchain upgrade.

`swift` is `/usr/bin/swift`, which runs the Xcode chosen with `xcode-select`, with
`TOOLCHAINS` unset. If it goes missing, install that Xcode from Apple and select it
with `xcode-select`. The package has no dependencies, and its build output stays in
its ignored `.build/` folder.
