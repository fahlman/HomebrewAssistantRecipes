# Contributing to Homebrew Assistant Recipes

Thank you for helping improve the Homebrew Assistant recipe catalog.

This repository contains public recipe packages for Homebrew Assistant. Recipes describe how Homebrew Assistant can safely fetch, verify, and install third-party Wii homebrew from its original sources.

Recipes do not contain bundled homebrew binaries.

## Before you start

Please read these files before opening a pull request:

- [README.md](README.md)
- [SECURITY.md](SECURITY.md)
- [RecipeFormatReference.md](Homebrew%20Assistant%20Recipes/Documents/RecipeFormatReference.md)

Homebrew Assistant will load recipes only from its official recipe catalog, and it can't load them yet, as the README's [status](README.md#status) says. Local recipe package import is not supported. Downloading or opening a `.hbarecipe` directory manually is not the supported installation path.

## Recipe package layout

Each recipe should live in its own `.hbarecipe` directory under `Homebrew Assistant Recipes/Recipes/`.

Use this layout:

```text
Homebrew Assistant Recipes/Recipes/
└── USB Loader GX.hbarecipe/
    └── Contents/
        ├── Recipe.plist
        └── Resources/
            └── en.lproj/
                └── Recipe.strings
```

`Recipe.plist` is the recipe's manifest: its name, its related recipes, and the ZIP file to download.

`Recipe.strings` contains localized user-facing strings for the recipe.

At minimum, every recipe must include English strings:

```text
Contents/Resources/en.lproj/Recipe.strings
```

[RecipeFormatReference.md](Homebrew%20Assistant%20Recipes/Documents/RecipeFormatReference.md) defines every key and rule. If anything here disagrees with it, follow the reference and please report the difference.

## Adding a recipe

To add a recipe:

1. Create a new `.hbarecipe` directory under `Homebrew Assistant Recipes/Recipes/`.
2. Add `Contents/Recipe.plist`, starting from the reference's [minimal example](Homebrew%20Assistant%20Recipes/Documents/RecipeFormatReference.md#minimal-recipe-example).
3. Add `Contents/Resources/en.lproj/Recipe.strings`.
4. Use a stable upstream download URL.
5. Add the ZIP file's SHA-256 checksum.
6. Make sure the ZIP file has the [archive layout](Homebrew%20Assistant%20Recipes/Documents/RecipeFormatReference.md#archive-layout) the reference allows.
7. Open a pull request with a clear description of the recipe and upstream source.

## Updating a recipe

When the upstream homebrew app has a new version:

- update `baseURL`, `filename`, and `checksumSHA256` in the `download` dictionary together
- check the new ZIP file's archive layout again
- update localized strings if the user-facing text changes
- explain the reason for the update in the pull request

Keep the recipe's `id` the same, because other recipes can refer to it. Recipes have no version number of their own: `schemaVersion` is the version of the recipe format, not of the recipe or the app.

## Recipe requirements

Public recipes must follow the reference's [recipe requirements](Homebrew%20Assistant%20Recipes/Documents/RecipeFormatReference.md#recipe-requirements). They must also:

- download from a source the upstream project controls
- avoid bundling third-party homebrew binaries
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

Every recipe must include the SHA-256 checksum of its ZIP file as `checksumSHA256`: exactly 64 lowercase hexadecimal characters, with nothing before or after them.

To calculate it on macOS:

```zsh
shasum -a 256 usbloadergx_r1283.zip
```

Example:

```text
83e3fa9e18fd715c9617125d674b4b965eddff2ee8c54f11394c0bbc04a421a2
```

Checksums protect users from corrupted downloads, changed upstream files, and some supply-chain risks.

## Localization

Recipe user-facing strings live in `Recipe.strings` files inside `.lproj` folders.

Example:

```text
Contents/Resources/en.lproj/Recipe.strings
```

Example string:

```text
"recipe.usb-loader-gx.summary" = "Install USB Loader GX on your SD card.";
```

The key must match the manifest's `summaryKey`. The app's name isn't localized; it goes in the manifest's `name`.

Every recipe must include English strings. Additional localizations are welcome.

Do not put install behavior in localization files. Localization files are only for user-facing text.

## Path safety

A recipe doesn't choose where files go. The ZIP file's own folders do: only what is under `apps/` or `wads/` is installed, at the same place on the SD card.

Before adding or updating a recipe, look inside the ZIP file and check that:

- the files to install are under `apps/` or `wads/`
- no path is absolute
- no path contains `../`
- nothing in it is a symbolic link or a hard link

## Checking your recipe

With Xcode installed, run this from the top folder of your clone:

```zsh
swift run --package-path "Homebrew Assistant Recipes/Tools/RecipeValidator" validate-recipes "Homebrew Assistant Recipes/Recipes"
```

It checks every recipe against the format reference without downloading anything, and names each recipe that breaks a rule. It can't check the ZIP file itself, so you still need to confirm its source, checksum, and archive layout.

The reference says which files a [package](Homebrew%20Assistant%20Recipes/Documents/RecipeFormatReference.md#package-layout) may contain, and that [keys it doesn't define](Homebrew%20Assistant%20Recipes/Documents/RecipeFormatReference.md#top-level-keys) are ignored, so check the spelling of any key you add.

## Pull request checklist

Before opening a pull request, check that:

- the recipe check above finds no problems
- the recipe package uses the documented `.hbarecipe/Contents` layout
- `Recipe.plist` is valid plist
- required keys are present and follow the reference
- the download URL points to the intended upstream source
- `checksumSHA256` matches the intended upstream release
- the ZIP file's archive layout is allowed
- English strings are present for the manifest's `summaryKey`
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
