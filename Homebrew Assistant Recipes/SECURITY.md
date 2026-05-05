# Security Policy

This repository contains public recipe packages used by Homebrew Assistant.

Recipes are metadata and workflow instructions. They describe how Homebrew Assistant can fetch, verify, extract, and install third-party Wii homebrew from its original sources. Recipes do not contain bundled homebrew binaries.

## Supported security model

Homebrew Assistant installs recipes through its official recipe catalog.

Local recipe package import is not supported. Downloading or opening a `.hbarecipe` directory manually is not the supported installation path.

A recipe is not trusted simply because:

- it exists in this repository
- it has a `.hbarecipe` extension
- its plist contains `recipeSource = public`
- it was downloaded from GitHub

Recipe packages must be reviewed, validated, and distributed through the official catalog process before Homebrew Assistant presents them to users.

## Recipe package layout

Recipe packages use this layout:

```text
Recipes/
└── USB Loader GX.hbarecipe/
    └── Contents/
        ├── Recipe.plist
        └── Resources/
            └── en.lproj/
                └── Recipe.strings
```

The `.hbarecipe` directory is a repository package format. It is not a user-installable package format.

## Reporting a vulnerability

Please report suspected security issues privately instead of opening a public issue.

Security issues may include:

- a recipe that downloads from an unofficial or compromised source
- a recipe checksum that does not match the intended upstream release
- a recipe that writes outside documented SD card paths
- path traversal such as `../` in recipe paths
- absolute paths in recipe copy or extraction rules
- unexpected archive contents that could affect installation safety
- malicious or misleading recipe metadata
- a supply-chain concern involving an upstream homebrew project
- a flaw in the recipe validation or catalog process

To report a vulnerability, use GitHub's private vulnerability reporting for this repository if available. If private vulnerability reporting is not available, contact the maintainers using the contact method listed in the repository README or project website.

Please include as much detail as possible:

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
- extraction rules reference valid download IDs
- copy destinations are relative to the SD card root
- copy destinations stay within documented allowed roots
- paths are not absolute
- paths do not contain `../`
- archive formats are supported
- overwrite behavior is explicit and safe
- English localization strings are present
- the recipe does not bundle third-party homebrew binaries

## User guidance

Do not download recipe packages from this repository and attempt to install them manually.

To install homebrew, open Homebrew Assistant and select the app you want in the Choose Homebrew step.

If you downloaded a `.hbarecipe` directory manually, do not treat it as installable. Homebrew Assistant uses the official recipe catalog as the trusted installation path.

## Scope

This security policy applies to:

- recipe metadata in this repository
- recipe localization files in this repository
- recipe package layout and validation rules
- the official recipe catalog process

This policy does not apply to vulnerabilities in third-party homebrew projects themselves. If you find a vulnerability in an upstream homebrew project, report it to that project's maintainers. If a recipe in this repository points users to a compromised, malicious, or unsafe upstream release, report that here as a recipe supply-chain issue.
