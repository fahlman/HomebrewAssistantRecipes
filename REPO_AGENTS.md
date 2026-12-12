# Homebrew Assistant Recipes — Repository Instructions

Read the shared `AGENTS.md` first. This is the recipe catalog repository
`fahlman/HomebrewAssistant-Recipes`, not the Homebrew Assistant app.

## Layout and documentation

- Repository content lives under `Homebrew Assistant Recipes/`. Read its
  `README.md`, `CONTRIBUTING.md`, `SECURITY.md`, and
  `Documents/RecipeFormatReference.md`. The reference is in `Documents/`,
  despite older links calling the folder `Documentation/`.
- Recipes live at `Homebrew Assistant Recipes/Recipes/<name>.hbarecipe/`.
  The canonical manifest is `Contents/Recipe.plist`; localized strings live in
  `Contents/Resources/<language>.lproj/Recipe.strings`.
- Use `Homebrew Assistant Recipes/Schemas/Recipe.schema.json` and the format
  reference for the schema. Preserve this metadata format; the shared SwiftUI
  defaults do not turn recipe packages into Swift applications.

## Recipe rules and verification

- Recipes describe downloads and installation; do not bundle homebrew binaries.
  Distribution goes through the app's official verified catalog, not manual
  opening or import of loose `.hbarecipe` directories.
- Use stable official upstream URLs and SHA-256 checksums for remote downloads.
  Keep extraction and copy sources in staging, and SD destinations relative to
  the selected card and within `allowedRoots`. Reject absolute paths and parent
  traversal. Localization supplies text, never installation behavior.
- Include English strings. Update `contentVersion` when the upstream version
  changes, `recipeVersion` when metadata changes, and checksums whenever the
  downloaded content changes.
- Follow the contribution checklist: validate plist structure and schema fields,
  localization, upstream identity, checksums, and contained paths. Do not claim
  a download or installation was tested without actually verifying it.
- Follow `SECURITY.md` for private vulnerability reporting; do not publish
  sensitive vulnerability details in an ordinary public issue.

## Toolchain applicability

This is a recipe metadata catalog. A Swift compiler, Swift language mode,
Apple SDK, and macOS deployment target do not apply. The root Xcode project
organizes files and has no native build targets. Recipe format requirements
come from the schema and format reference, not an Apple deployment setting.
