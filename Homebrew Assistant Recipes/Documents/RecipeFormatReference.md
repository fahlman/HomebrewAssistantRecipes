# Homebrew Assistant Recipe Format Reference

This document describes the public Homebrew Assistant recipe package format for contributors who want to create or review recipes.

## Package layout

A recipe package should use this layout:

```text
USB Loader GX.hbarecipe/
  Contents/
    Recipe.plist
    Resources/
      en.lproj/
        Recipe.strings
      fr.lproj/
        Recipe.strings
```

`Contents/Recipe.plist` is the language-neutral recipe manifest.

`Contents/Resources/<language>.lproj/Recipe.strings` contains localized user-facing text referenced by keys in the manifest.

## Recipe purpose

A recipe package is a bundle directory with the `.hbarecipe` extension. Its canonical manifest is `Contents/Recipe.plist`.

Recipes are declarative metadata and workflow instructions. They are not the homebrew app itself, and they should not contain bundled homebrew binaries or files. Third-party homebrew files should come from their original source.

Recipes let Homebrew Assistant support homebrew apps without hard-coding every app-specific workflow into the app binary.

A recipe can describe:

- the user-facing app name and summary
- the homebrew category
- where Homebrew Assistant can fetch the app or component
- how the download should be verified
- required or recommended related recipes

## Minimal recipe example

This example shows the basic shape of a recipe. Public recipes must include a SHA-256 checksum for the download.

```xml
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>schemaVersion</key>
    <integer>1</integer>

    <key>id</key>
    <string>example-app</string>

    <key>name</key>
    <string>Example App</string>

    <key>summaryKey</key>
    <string>recipe.example-app.summary</string>

    <key>category</key>
    <string>app</string>

    <key>requiredRecipeIDs</key>
    <array/>

    <key>recommendedRecipeIDs</key>
    <array/>

    <key>download</key>
    <dict>
        <key>baseURL</key>
        <string>https://example.com/releases/</string>

        <key>filename</key>
        <string>exampleapp.zip</string>

        <key>checksumSHA256</key>
        <string>83e3fa9e18fd715c9617125d674b4b965eddff2ee8c54f11394c0bbc04a421a2</string>
    </dict>
</dict>
</plist>
```

## Top-level keys

| Key | Type | Required | Description |
|---|---:|---:|---|
| `schemaVersion` | Integer | Yes | Version of the recipe format used by this file. Use whole numbers only. The current schema version is `1`. |
| `id` | String | Yes | Stable machine-readable identifier for the recipe. Use lowercase ASCII letters, numbers, and hyphens only. |
| `name` | String | Yes | Literal display name of the homebrew app or project, such as `USB Loader GX` or `Priiloader`. Homebrew app names are treated as proper names and should not usually be localized. |
| `summaryKey` | String | Yes | Localization key for the short user-facing recipe summary. Match the recipe `id` in localization keys where practical. |
| `category` | String | Yes | Category of homebrew represented by the recipe, such as `app`, `wad`, or `exploit`. This is used for organization and display; the ZIP layout still determines SD card layout. |
| `requiredRecipeIDs` | Array of strings | Yes | Recipe IDs that this recipe depends on. Use an empty array when there are none. |
| `recommendedRecipeIDs` | Array of strings | Yes | Optional related recipe IDs Homebrew Assistant should suggest. Use an empty array when there are none. |
| `download` | Dictionary | Yes | The ZIP file Homebrew Assistant should download and verify. |

## Categories

The `category` key describes the kind of homebrew represented by the recipe.

Common values include:

| Value | Meaning |
|---|---|
| `app` | Homebrew Channel app content. |
| `wad` | WAD file content. |
| `exploit` | Exploit or entry-point files. |

`category` is used for organization and display. It does not declare install paths or copy behavior. The downloaded ZIP file's folder hierarchy still determines the SD card layout.

## Localized strings

Recipe names should be literal, non-localized project names stored in `name`.

Localized user-facing prose should use keys that resolve through `Contents/Resources/<language>.lproj/Recipe.strings`.

| Field | Purpose |
|---|---|
| `summaryKey` | Short description shown during recipe selection. |

Example `Recipe.strings`:

```strings
"recipe.example-app.summary" = "Install Example App to your SD card.";
```

## Related recipes

Every recipe must include `requiredRecipeIDs` and `recommendedRecipeIDs`, even when they are empty.

```xml
<key>requiredRecipeIDs</key>
<array/>

<key>recommendedRecipeIDs</key>
<array/>
```

Both arrays contain recipe `id` values, not display names or filenames.

### `requiredRecipeIDs`

`requiredRecipeIDs` lists recipe IDs that are required for the selected recipe to work correctly.

### `recommendedRecipeIDs`

`recommendedRecipeIDs` lists optional related recipe IDs.

### Related recipe rules

- Referenced IDs must match known recipe `id` values.
- A recipe must not reference its own `id`.
- Duplicate IDs in the same array are invalid.
- The same ID must not appear in both `requiredRecipeIDs` and `recommendedRecipeIDs` for the same recipe.

## `download` dictionary

The `download` dictionary describes the ZIP file Homebrew Assistant should download.

Homebrew Assistant forms the download URL by appending `filename` to `baseURL`.

```xml
<key>download</key>
<dict>
    <key>baseURL</key>
    <string>https://example.com/releases/</string>

    <key>filename</key>
    <string>exampleapp.zip</string>

    <key>checksumSHA256</key>
    <string>83e3fa9e18fd715c9617125d674b4b965eddff2ee8c54f11394c0bbc04a421a2</string>
</dict>
```

| Key | Type | Required | Description |
|---|---:|---:|---|
| `baseURL` | String | Yes | HTTPS base URL for the download. Must end with `/` and must not contain a query string. |
| `filename` | String | Yes | ZIP filename exactly as it appears in the valid download URL. Must be a filename only, not a path. |
| `checksumSHA256` | String | Yes | Lowercase SHA-256 checksum for the downloaded ZIP file. Must be exactly 64 hexadecimal characters. |

`filename` must end in `.zip`, case-insensitively.

`checksumSHA256` must match the downloaded ZIP file.

To generate a SHA-256 checksum on macOS:

```zsh
shasum -a 256 exampleapp.zip
```

Use the 64-character hexadecimal digest as `checksumSHA256`.

## Archive layout

The downloaded ZIP file determines the SD card layout.

| ZIP content | Behavior |
|---|---|
| `apps/<homebrew-app-folder>/...` | Copied to the same relative path on the SD card. |
| `wads/<file>.wad` | Copied to the same relative path on the SD card. |
| Anything outside `apps/` or `wads/` | Not treated as installable recipe content. |
| Absolute paths or paths containing `../` | Invalid. |

## Versioning rules

`schemaVersion` is the only version key in the recipe format.

A new homebrew release should be represented by an updated recipe with a current `download` dictionary and checksum.

## Recipe requirements

A recipe must satisfy these requirements:

| Rule | Reason |
|---|---|
| `schemaVersion` is missing, is not an integer, or is unsupported | Prevents parsing incompatible recipe formats. |
| `id` is missing, is not unique, or uses unsupported characters | Recipes need stable identifiers. |
| `name` is missing or empty | Recipes need a stable literal display name. |
| `summaryKey` is missing or empty | Recipes need a localized summary for the UI. |
| `category` is missing, empty, or unsupported | Recipes need a valid category for organization and display. |
| `requiredRecipeIDs` is missing or is not an array | Relationship parsing should be simple and consistent. |
| `recommendedRecipeIDs` is missing or is not an array | Relationship parsing should be simple and consistent. |
| A related recipe ID is unknown | Prevents prompts or suggestions from pointing to nonexistent recipes. |
| A related recipe ID references the recipe's own `id` | Prevents self-referential prompts or suggestions. |
| A related recipe array contains duplicate IDs | Prevents duplicate prompts or suggestions. |
| The same ID appears in both `requiredRecipeIDs` and `recommendedRecipeIDs` | A related recipe should not be both required and recommended by the same recipe. |
| `download` is missing or is not a dictionary | Every recipe must reference exactly one ZIP download. |
| `download.baseURL` is missing, is not HTTPS, does not end with `/`, or contains a query string | Keeps download URL construction simple and safe. |
| `download.filename` is missing, contains `/` or `\\`, begins with `/`, or does not end in `.zip` case-insensitively | Homebrew Assistant supports ZIP downloads only. |
| `download.checksumSHA256` is missing, is not lowercase hexadecimal, or is not exactly 64 characters | Prevents silent tampering or corrupted downloads. |

## Example: Priiloader Launcher requires Priiloader Installer

Priiloader Launcher will not be useful unless Priiloader is installed on the Wii. Priiloader Installer can help the user satisfy that requirement.

```xml
<key>id</key>
<string>priiloader-launcher</string>

<key>name</key>
<string>Priiloader Launcher</string>

<key>requiredRecipeIDs</key>
<array>
    <string>priiloader-installer</string>
</array>

<key>recommendedRecipeIDs</key>
<array/>
```

## Example: Priiloader Installer recommends Priiloader Launcher

Priiloader Installer does not require Priiloader Launcher, but Priiloader Launcher is useful after Priiloader is installed.

```xml
<key>id</key>
<string>priiloader-installer</string>

<key>name</key>
<string>Priiloader Installer</string>

<key>requiredRecipeIDs</key>
<array/>

<key>recommendedRecipeIDs</key>
<array>
    <string>priiloader-launcher</string>
</array>
```
