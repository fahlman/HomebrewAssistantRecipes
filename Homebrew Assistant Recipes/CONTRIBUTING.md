# Contributing to Homebrew Assistant Recipes

Thank you for helping improve the Homebrew Assistant recipe catalog.

This repository contains public recipe packages used by Homebrew Assistant. Recipes describe how Homebrew Assistant can safely fetch, verify, extract, and install third-party Wii homebrew from its original sources.

Recipes do not contain bundled homebrew binaries.

## Before you start

Please read these files before opening a pull request:

- `README.md`
- `SECURITY.md`
- `Documentation/RecipeFormatReference.md`

Homebrew Assistant installs recipes through its official recipe catalog. Local recipe package import is not supported. Downloading or opening a `.hbarecipe` directory manually is not the supported installation path.

## Recipe package layout

Each recipe should live in its own `.hbarecipe` directory under `Recipes/`.

Use this layout:

```text
Recipes/
└── USB Loader GX.hbarecipe/
    └── Contents/
        ├── Recipe.plist
        └── Resources/
            └── en.lproj/
                └── Recipe.strings
```

`Recipe.plist` contains the install metadata and workflow.

`Recipe.strings` contains localized user-facing strings for the recipe.

At minimum, every recipe must include English strings:

```text
Contents/Resources/en.lproj/Recipe.strings
```

## Adding a recipe

To add a recipe:

1. Create a new `.hbarecipe` directory under `Recipes/`.
2. Add `Contents/Recipe.plist`.
3. Add `Contents/Resources/en.lproj/Recipe.strings`.
4. Use stable upstream download URLs.
5. Add SHA-256 checksums for every remote download.
6. Make sure copy destinations stay within documented allowed roots.
7. Open a pull request with a clear description of the recipe and upstream source.

## Updating a recipe

When updating an existing recipe:

- update `contentVersion` if the upstream homebrew app version changed
- update `recipeVersion` if the recipe metadata changed
- update checksums when download contents change
- update localized strings if the user-facing text changes
- explain the reason for the update in the pull request

If only the recipe metadata changed and the upstream app version did not change, increment `recipeVersion` but leave `contentVersion` unchanged.

## Recipe requirements

Public recipes should:

- use `recipeSource = public`
- use documented string values only
- use stable upstream download URLs
- include SHA-256 checksums for remote downloads
- install only to documented SD card paths
- avoid absolute paths
- avoid parent-directory traversal such as `../`
- keep extraction destinations inside staging
- keep copy sources inside staging whenever possible
- include English localization strings
- avoid bundling third-party homebrew binaries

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

Every remote download should include a SHA-256 checksum.

Use this format:

```text
sha256:hexDigest
```

Example:

```text
sha256:83e3fa9e18fd715c9617125d674b4b965eddff2ee8c54f11394c0bbc04a421a2
```

Checksums protect users from corrupted downloads, changed upstream files, and some supply-chain risks.

## Localization

Recipe user-facing strings live in `Recipe.strings` files inside `.lproj` folders.

Example:

```text
Contents/Resources/en.lproj/Recipe.strings
```

Example strings:

```text
"recipe.usbloadergx.name" = "USB Loader GX";
"recipe.usbloadergx.summary" = "Install USB Loader GX on your SD card.";
"recipe.usbloadergx.postinstall.1" = "Launch USB Loader GX from the Homebrew Channel.";
```

Every recipe must include English strings. Additional localizations are welcome.

Do not put install behavior in localization files. Localization files are only for user-facing text.

## Path safety

Recipe paths must be predictable, root-relative, and constrained.

Rules:

- `extract.destination` should point into a staging directory.
- `copy.from` should usually point somewhere inside staging.
- `copy.to` must be relative to the SD card root.
- `copy.to` must be under one of the directories listed in `allowedRoots`.
- paths must not be absolute.
- paths must not contain `../`.

## Pull request checklist

Before opening a pull request, check that:

- the recipe package uses the documented `.hbarecipe/Contents` layout
- `Recipe.plist` is valid plist
- required keys are present
- string values are documented values
- download URLs point to intended upstream sources
- SHA-256 checksums are present for remote downloads
- checksums match the intended upstream release
- paths are relative and do not contain `../`
- copy destinations stay inside `allowedRoots`
- English strings are present
- no third-party homebrew binaries are included
- the pull request explains what changed and why

## Security-sensitive changes

Some recipe changes require extra review, especially:

- changing a download URL
- changing a checksum
- changing extraction paths
- changing copy destinations
- changing overwrite behavior
- adding a new allowed root

If you are unsure whether a change is security-sensitive, mention that in the pull request.

## Reporting security issues

Do not open a public issue for suspected security vulnerabilities.

See `SECURITY.md` for private reporting guidance.

## License

By contributing to this repository, you agree that your contributions are licensed under the MIT License. See [LICENSE](../LICENSE) for details.
