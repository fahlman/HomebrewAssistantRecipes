# Security Policy

This repository contains public recipe packages for Homebrew Assistant.

Recipes are metadata. They describe how Homebrew Assistant can fetch, verify, and install third-party Wii homebrew from its original sources. Recipes do not contain bundled homebrew binaries.

## Supported security model

Homebrew Assistant will load recipes only from its official recipe catalog. It can't load them yet, as the README's [status](README.md#status) says.

Local recipe package import is not supported. Downloading or opening a `.hbarecipe` directory manually is not the supported installation path.

A recipe is not trusted simply because:

- it exists in this repository
- it has a `.hbarecipe` extension
- its manifest follows the recipe format
- it was downloaded from GitHub

Recipe packages must be reviewed, validated, and distributed through the official catalog process before Homebrew Assistant presents them to users.

## Recipe package layout

Recipe packages use this layout:

```text
Homebrew Assistant Recipes/Recipes/
└── USB Loader GX.hbarecipe/
    └── Contents/
        ├── Recipe.plist
        └── Resources/
            └── en.lproj/
                └── Recipe.strings
```

The `.hbarecipe` directory is a repository package format. It is not a user-installable package format.

## Reporting a vulnerability

Please report suspected security issues privately. Do not describe them in a public issue.

Security issues may include:

- a recipe that downloads from an unofficial or compromised source
- a recipe checksum that does not match the intended upstream release
- a download that would write outside `apps/` or `wads/` on the SD card
- path traversal such as `../` in a ZIP file's paths
- absolute paths in a ZIP file
- unexpected archive contents that could affect installation safety
- malicious or misleading recipe metadata
- a supply-chain concern involving an upstream homebrew project
- a flaw in the recipe validation or catalog process

Report a security problem privately with the **Report a vulnerability** button on this repository's [security page](https://github.com/fahlman/HomebrewAssistantRecipes/security), or go straight to the [private report form](https://github.com/fahlman/HomebrewAssistantRecipes/security/advisories/new).

If the button is missing, open an issue that says only that you have a security report, with no details.

In the private report, include as much detail as possible:

- affected recipe name
- affected file path
- download URL involved
- expected behavior
- observed behavior
- why you believe the issue is security-sensitive
- steps to reproduce, if applicable

## Public issues vs. private reports

Use a public issue for ordinary recipe problems, such as:

- typo fixes
- unclear wording
- missing localization strings
- outdated homebrew versions
- broken links that do not appear malicious

Use a private security report for issues that could cause unsafe downloads, unsafe file writes, misleading installation behavior, or supply-chain risk.

## Maintainer review expectations

Maintainers should review recipe changes for both correctness and safety.

Before accepting a recipe, maintainers should check that:

- the download URL points to the intended upstream source
- every remote download has a SHA-256 checksum
- checksums match the intended upstream release
- the download is a ZIP file
- the files to install are under `apps/` or `wads/` in the ZIP file
- paths in the ZIP file are not absolute
- paths in the ZIP file do not contain `../`
- the ZIP file contains no symbolic links or hard links
- the recipe follows the rest of the [format reference](Homebrew%20Assistant%20Recipes/Documents/RecipeFormatReference.md#recipe-requirements)
- English localization strings are present
- the recipe does not bundle third-party homebrew binaries
- the recipe does not provide, replace, or change Wilbrand, HackMii, or another exploit setup

## User guidance

Do not download recipe packages from this repository and attempt to install them manually.

Once Homebrew Assistant can load recipes, you will choose homebrew from its verified catalog in the app and decide when to save it to your SD card.

If you downloaded a `.hbarecipe` directory manually, do not treat it as installable. Homebrew Assistant will trust only recipes from its official recipe catalog.

## Scope

This security policy applies to:

- recipe metadata in this repository
- recipe localization files in this repository
- recipe package layout and validation rules
- the official recipe catalog process

This policy does not apply to vulnerabilities in third-party homebrew projects themselves. If you find a vulnerability in an upstream homebrew project, report it to that project's maintainers. If a recipe in this repository points users to a compromised, malicious, or unsafe upstream release, report that here as a recipe supply-chain issue.
