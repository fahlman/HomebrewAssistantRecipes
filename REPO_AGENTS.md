# Homebrew Assistant Recipes — Repository Instructions

Read the shared `AGENTS.md` first.

## Purpose

This is the public recipe catalog for the Homebrew Assistant Mac app,
`fahlman/HomebrewAssistantRecipes`, not the app itself. A recipe is metadata that
describes a Wii homebrew download and how to verify it. The one program here is
the recipe validator, a command-line tool for the Mac.

- **Owner:** Ryan.
- **Primary checkout:** `/Users/ryan/Developer/Homebrew Assistant Recipes`.
- **Documents:** `README.md`, `CONTRIBUTING.md`, and `SECURITY.md` are in the top
  folder, where GitHub finds them. Read them and
  `Homebrew Assistant Recipes/Documents/RecipeFormatReference.md`. State each rule
  in full only in its owner, and link to it from the others:
  - the reference owns the recipe format, including the ZIP file's layout;
  - `CONTRIBUTING.md` owns the steps and the choice of a download source;
  - `SECURITY.md` owns how recipes are trusted, reported, and reviewed.
- **Recipes:** at `Homebrew Assistant Recipes/Recipes/<name>.hbarecipe/`. The
  canonical manifest is `Contents/Recipe.plist`; localized strings live in
  `Contents/Resources/<language>.lproj/Recipe.strings`.

## Toolchain

| Toolchain | Checked 2026-12-21 |
| --- | --- |
| Xcode | 27.3 (`27C47`) |
| Swift | 6.4.4, language mode 6 |
| SDK | macOS 27.3 |
| Minimum macOS | 27.3; 27.3.1 is newer, and moving to it is a separate task, [fahlman/HomebrewAssistantRecipes#13](https://github.com/fahlman/HomebrewAssistantRecipes/issues/13) |

The block covers the validator, which no app uses. Recipes are metadata, so no
compiler or deployment target applies to them, and the root Xcode project only
organizes files; it has no targets. The release pages are Apple's
[releases](https://developer.apple.com/news/releases/) and
[Swift.org](https://www.swift.org/install/macos/).

## Commands

Run from the repository root.

```sh
# Build and test the validator
swift test --package-path "Homebrew Assistant Recipes/Tools/RecipeValidator"

# Check every recipe
swift run --package-path "Homebrew Assistant Recipes/Tools/RecipeValidator" validate-recipes "Homebrew Assistant Recipes/Recipes"
```

The recipe check works offline. It ends with `No problems found.` and exit code
0; exit code 1 means a recipe breaks a rule, and 2 that the check couldn't run,
for example because it couldn't open a file. There is no app to launch and no
release command.

## Checks

Run what the row says from the repository root. A change that fits several rows
needs the checks from each, once.

| Change | Checks |
| --- | --- |
| Documents, `LICENSE`, or `.gitignore` | `git diff --check <base> <head>`, then by hand: changed links resolve |
| The format reference's rules | The documents row, then the source row |
| Settings or toolchain: `Package.swift`, or the versions under [Toolchain](#toolchain) | The source row |
| The Xcode project | `xcodebuild -list -project HomebrewAssistantRecipes.xcodeproj`, which must read it without an error |
| Source: the validator or its tests | `swift test --package-path "Homebrew Assistant Recipes/Tools/RecipeValidator"`, then the recipe check: `swift run --package-path "Homebrew Assistant Recipes/Tools/RecipeValidator" validate-recipes "Homebrew Assistant Recipes/Recipes"` |
| A recipe | `swift run --package-path "Homebrew Assistant Recipes/Tools/RecipeValidator" validate-recipes "Homebrew Assistant Recipes/Recipes"` |
| A recipe's download | The recipe row, then by hand: the source is official, the checksum matches the file (`shasum -a 256 <file>`), and the ZIP layout is allowed (`zipinfo <file>`) |
| A release | None: this repository has no release process, as [Releases](#releases) says |

The recipe check can't tell whether an upstream source is official, whether a
checksum matches its file, or what a ZIP file contains. Say which of those were
checked by hand. To check a pull request from outside, build the checker from
`main`, as `SECURITY.md`'s
[review expectations](SECURITY.md#maintainer-review-expectations) say.

Nothing runs automatically: the repository has no GitHub workflows and no commit
or push hooks. Run the checks above before asking for review.

## Modules

The Swift package `Homebrew Assistant Recipes/Tools/RecipeValidator/` has no
dependencies on other packages. Each part may depend only on what its row names.

| Module | Responsible for | Depends on |
| --- | --- | --- |
| `RecipeValidator` | Reading recipe packages and finding every broken format rule, except those that need the ZIP file | Foundation |
| `validate-recipes` | The command: its argument, printed results, and exit code | `RecipeValidator` |
| `RecipeValidatorTests` | Tests on temporary catalogs, through the library's public interface and the built command | `RecipeValidator`, `validate-recipes` |

The validator reads the recipes; the recipes and the format reference don't
depend on it. The reference owns the rules: change a rule there and in the
validator in the same pull request, unless the reference marks it as checked by
hand.

## Tools

| Tool | Needed for | Where it is |
| --- | --- | --- |
| `swift` | Building, testing, and running the validator | `/usr/bin/swift`, which runs the selected Xcode's copy |
| `git` | Source | `/usr/bin/git`, which runs the selected Xcode's copy |
| `xcodebuild` | Reading the Xcode project | `/usr/bin/xcodebuild`, which runs the selected Xcode's copy |
| `shasum` | Checking a download's checksum by hand | `/usr/bin/shasum`, part of macOS |
| `zipinfo` | Listing a ZIP file's contents by hand | `/usr/bin/zipinfo`, part of macOS |
| `gh` | GitHub | `/opt/local/bin/gh`, installed with MacPorts |

`xcode-select -p` should print `/Applications/Xcode.app/Contents/Developer`, with
`TOOLCHAINS` unset. If something is missing or doesn't match:

- **Another Swift or Xcode version answers:** unset `TOOLCHAINS`, and put
  `DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer` before the command.
  To select that Xcode for good, ask Ryan to run
  `sudo xcode-select --switch /Applications/Xcode.app`.
- **Xcode is missing, so `swift`, `git`, or `xcodebuild` fails:** ask Ryan to
  install the version above from Apple's [downloads](https://developer.apple.com/download/all/)
  into `/Applications`.
- **The shell can't find `shasum` or `zipinfo`:** use its full path above. If the
  file itself is gone, `/usr/bin/openssl dgst -sha256 <file>` gives the same
  checksum and `/usr/bin/unzip -Z <file>` the same list. If those are gone too,
  tell Ryan that macOS needs repair, and don't report the check as done.
- **`gh` is missing or signed out:** ask Ryan to run `sudo port install gh` or
  `gh auth login`.

The validator's build output stays in its ignored `.build/` folder.

## Releases

None yet: there are no release tags, GitHub releases, or workflows, and no
release process is approved. No release-tag style is chosen. Merging to `main`
makes a recipe public on GitHub, but it doesn't put it in the app, which takes
recipes only from its official verified catalog.

## Project rules

- Preserve the recipe metadata format; the shared SwiftUI defaults do not turn
  recipe packages into Swift applications.
- Recipes describe what to download and verify; do not bundle homebrew binaries.
  Distribution goes through the app's official verified catalog, not manual
  opening or import of loose `.hbarecipe` directories.
- Use stable official upstream URLs and SHA-256 checksums for remote downloads.
  Reject a ZIP file that the reference's
  [archive layout](Homebrew%20Assistant%20Recipes/Documents/RecipeFormatReference.md#archive-layout)
  calls invalid.
- When the upstream version changes, follow
  [Updating a recipe](CONTRIBUTING.md#updating-a-recipe).
- Follow the [contribution checklist](CONTRIBUTING.md#pull-request-checklist). Do
  not claim a download or installation was tested without actually verifying it.
- Follow `SECURITY.md` for private vulnerability reporting; do not publish
  sensitive vulnerability details in an ordinary public issue.
