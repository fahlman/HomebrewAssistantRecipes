# Homebrew Assistant Recipes

This repository contains public recipe packages for Homebrew Assistant.

Recipes describe how Homebrew Assistant can safely fetch, verify, and install third-party Wii homebrew from its original sources. Recipes do not contain bundled homebrew binaries.

## Status

Homebrew Assistant can't load these recipes yet. That is planned for version 1.2 of the app. Until then, this repository is where recipes are written and reviewed.

## Do not install recipe packages manually

Recipe packages in this repository are for Homebrew Assistant's official recipe catalog. They are not installed by downloading or opening a `.hbarecipe` folder directly.

Once Homebrew Assistant can load recipes, you will choose homebrew from its verified catalog in the app and decide when to save it to your SD card.

## Repository layout

```text
Homebrew Assistant Recipes/Recipes/
└── USB Loader GX.hbarecipe/
    └── Contents/
        ├── Recipe.plist
        └── Resources/
            └── en.lproj/
                └── Recipe.strings
```

A `.hbarecipe` directory is a Homebrew Assistant recipe package. It uses a macOS-style `Contents` layout for clarity, but Homebrew Assistant will load recipes only from its official recipe catalog.

## What recipes do

A recipe can describe:

- the user-facing name and summary for a homebrew app
- where the app should be downloaded from
- how the download should be verified
- which other recipes it needs or recommends

The downloaded ZIP file's own folders decide where its files go on the SD card. Recipes are metadata. They are not the homebrew app itself.

## Trust and security model

Homebrew Assistant does not trust a recipe simply because it exists in this repository or because its manifest follows the recipe format.

The app will load recipes only from its official recipe catalog. Local recipe package import is not supported. Downloading a `.hbarecipe` folder manually is not the supported installation path.

Recipe packages should be reviewed, validated, and distributed through the official catalog process before Homebrew Assistant presents them to users.

## Contributing recipes

Recipe contributions are welcome.

Before opening a pull request, read:

- [CONTRIBUTING.md](CONTRIBUTING.md)
- [SECURITY.md](SECURITY.md)
- [RecipeFormatReference.md](Homebrew%20Assistant%20Recipes/Documents/RecipeFormatReference.md)

At minimum, public recipes should:

- use stable upstream download URLs
- include SHA-256 checksums for remote downloads
- use a ZIP file whose files to install are under `apps/` or `wads/`
- avoid ZIP files with absolute paths or parent-directory traversal
- include English recipe strings
- avoid bundling third-party homebrew binaries

## License

This repository is licensed under the MIT License. See [LICENSE](LICENSE) for details.
