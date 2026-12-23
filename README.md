# Homebrew Assistant Recipes

This repository contains public recipe packages for Homebrew Assistant.

Recipes describe how Homebrew Assistant can safely fetch, verify, and install third-party Wii homebrew from its original sources. Recipes do not contain bundled homebrew binaries.

## Status

Homebrew Assistant can't load these recipes yet. That is planned for version 1.2 of the app. Until then, this repository is where recipes are written and reviewed.

## Do not install recipe packages manually

Downloading or opening a recipe package from this repository doesn't install anything. Homebrew Assistant will load recipes only from its official recipe catalog, as [SECURITY.md](SECURITY.md#supported-security-model) explains.

Once it can, you will choose homebrew from that catalog in the app and decide when to save it to your SD card.

## What recipes do

Each recipe is a folder in [Homebrew Assistant Recipes/Recipes](Homebrew%20Assistant%20Recipes/Recipes) that describes:

- the user-facing name and summary for a homebrew app
- where the app should be downloaded from
- how the download should be verified
- which other recipes it needs or recommends

[RecipeFormatReference.md](Homebrew%20Assistant%20Recipes/Documents/RecipeFormatReference.md) defines the format, including which files in a download are installed.

## Contributing recipes

Recipe contributions are welcome. Start with [CONTRIBUTING.md](CONTRIBUTING.md).

To report a security problem, follow [SECURITY.md](SECURITY.md#reporting-a-vulnerability) instead of opening a public issue.

## License

This repository is licensed under the MIT License. See [LICENSE](LICENSE) for details.
