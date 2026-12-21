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

## Toolchain applicability

This is a recipe metadata catalog. A Swift compiler, Swift language mode,
Apple SDK, and macOS deployment target do not apply. The root Xcode project
organizes files and has no native build targets. Recipe format requirements
come from the format reference, not an Apple deployment setting.
