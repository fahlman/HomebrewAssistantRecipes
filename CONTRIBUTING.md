# Contributing to Homebrew Assistant Recipes

Thank you for helping improve the Homebrew Assistant recipe catalog.

## Before you start

Please read these files before opening a pull request:

- [README.md](README.md) says what recipes are for, and that the app [can't load them yet](README.md#status).
- [SECURITY.md](SECURITY.md) says how recipes are trusted and reviewed.
- [RecipeFormatReference.md](Homebrew%20Assistant%20Recipes/Documents/RecipeFormatReference.md) defines every key and rule of the recipe format.

This guide covers the steps and doesn't repeat the format's rules. If anything here disagrees with the reference, follow the reference and please report the difference.

## Adding a recipe

To add a recipe:

1. Create a new package under `Homebrew Assistant Recipes/Recipes/`, using the reference's [package layout](Homebrew%20Assistant%20Recipes/Documents/RecipeFormatReference.md#package-layout).
2. Add `Contents/Recipe.plist`, starting from the reference's [minimal example](Homebrew%20Assistant%20Recipes/Documents/RecipeFormatReference.md#minimal-recipe-example).
3. Add the English text in `Contents/Resources/en.lproj/Recipe.strings`.
4. Choose a stable upstream [download URL](#download-urls).
5. Add the ZIP file's [checksum](#checksums).
6. [Look inside the ZIP file](#looking-inside-the-zip-file).
7. [Run the recipe check](#checking-your-recipe).
8. Open a pull request with a clear description of the recipe and upstream source.

## Updating a recipe

When the upstream homebrew app has a new version:

- update `baseURL`, `filename`, and `checksumSHA256` in the `download` dictionary together
- [look inside the new ZIP file](#looking-inside-the-zip-file) again
- update localized strings if the user-facing text changes
- explain the reason for the update in the pull request

Keep the recipe's `id` the same, because other recipes can refer to it. Don't change `schemaVersion`, which is the [format's version](Homebrew%20Assistant%20Recipes/Documents/RecipeFormatReference.md#versioning-rules), not the recipe's.

## Recipe requirements

Public recipes must follow the reference's [recipe requirements](Homebrew%20Assistant%20Recipes/Documents/RecipeFormatReference.md#recipe-requirements). They must also:

- download from a source the upstream project controls
- leave Wilbrand, HackMii, and any other exploit setup to the app, which controls them itself

## Download URLs

Prefer official upstream release URLs.

Good sources include:

- the upstream project's official GitHub releases
- the upstream project's official website
- another source clearly controlled by the upstream project

Avoid:

- unofficial mirrors
- temporary file hosts
- links that change contents without changing version numbers
- links that require authentication
- links that require interactive browser behavior

## Checksums

Download the ZIP file from the address in the recipe, and calculate its SHA-256 checksum on macOS:

```zsh
shasum -a 256 usbloadergx_r1283.zip
```

Copy the 64 characters before the file's name into `checksumSHA256`:

```text
83e3fa9e18fd715c9617125d674b4b965eddff2ee8c54f11394c0bbc04a421a2
```

Checksums protect users from corrupted downloads, changed upstream files, and some supply-chain risks.

## Localization

A recipe's summary is the text for its `summaryKey` in each `Recipe.strings` file:

```text
"recipe.usb-loader-gx.summary" = "Install USB Loader GX on your SD card.";
```

The app's name isn't localized; it goes in the manifest's `name`. Languages other than English are welcome. The reference's [localized strings](Homebrew%20Assistant%20Recipes/Documents/RecipeFormatReference.md#localized-strings) section has the rules.

## Looking inside the ZIP file

The ZIP file's own folders decide what is installed and where. Before adding or updating a recipe, list what the file contains:

```zsh
zipinfo usbloadergx_r1283.zip
```

Compare the list with the reference's [archive layout](Homebrew%20Assistant%20Recipes/Documents/RecipeFormatReference.md#archive-layout), and check that:

- every file the homebrew needs is in a place it allows, and there is at least one
- no path is absolute or contains `../`
- no line starts with `l`, which marks a symbolic link

The archive layout also forbids hard links, but they look like ordinary files in this list. You don't need to look for them, and passing this check doesn't mean there are none. Homebrew Assistant must refuse them when it opens the ZIP file.

## Checking your recipe

You need the macOS and Xcode versions under [Toolchain](REPO_AGENTS.md#toolchain), or newer ones. Run this from the top folder of your clone:

```zsh
swift run --package-path "Homebrew Assistant Recipes/Tools/RecipeValidator" validate-recipes "Homebrew Assistant Recipes/Recipes"
```

It checks every recipe against the format reference without downloading anything, and names each recipe that breaks a rule. It can't check the ZIP file itself, so you still need to confirm its source, checksum, and contents.

The reference says which files a [package](Homebrew%20Assistant%20Recipes/Documents/RecipeFormatReference.md#package-layout) may contain, and that [keys it doesn't define](Homebrew%20Assistant%20Recipes/Documents/RecipeFormatReference.md#top-level-keys) are ignored, so check the spelling of any key you add.

## Pull request checklist

Before opening a pull request, check that:

- the recipe check above finds no problems
- the download URL points to the intended upstream source
- `checksumSHA256` matches the file from that source
- you looked inside the ZIP file, and its layout is allowed
- no third-party homebrew binaries are included
- the pull request explains what changed and why

## Security-sensitive changes

Some recipe changes require extra review, especially:

- changing a download's `baseURL` or `filename`
- changing a checksum
- changing which recipes a recipe requires
- adding or updating a ZIP file whose layout changed

If you are unsure whether a change is security-sensitive, mention that in the pull request.

## Reporting security issues

Do not describe a suspected security vulnerability in a public issue or pull request.

[SECURITY.md](SECURITY.md#reporting-a-vulnerability) says how to report one privately, and what to do if the private report button is missing.

## License

By contributing to this repository, you agree that your contributions are licensed under the MIT License. See [LICENSE](LICENSE) for details.
