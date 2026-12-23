# Homebrew Assistant Recipe Format Reference

This document describes the public Homebrew Assistant recipe package format for contributors who want to create or review recipes.

## Package layout

Every item in the `Recipes` folder is a recipe package. A package uses this layout:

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

`Contents/Resources/<language>.lproj/Recipe.strings` contains localized user-facing text referenced by keys in the manifest. English (`en.lproj`) is required. Other languages are optional and can be partial.

The manifest and each `Recipe.strings` must be a regular file, not a symbolic link or anything else in its place. A package contains no other files and no links. File and folder names must match the layout exactly, including uppercase and lowercase letters. The `.DS_Store` files that Finder adds, inside a package or beside it in `Recipes`, are the one exception: they are ignored.

## Recipe purpose

A recipe package is a bundle directory with the `.hbarecipe` extension. Its canonical manifest is `Contents/Recipe.plist`.

Recipes are declarative metadata. They are not the homebrew app itself, and they must not contain bundled homebrew binaries or files. Third-party homebrew files should come from their original source.

Recipes let Homebrew Assistant support homebrew apps without hard-coding every app-specific workflow into the app binary.

A recipe can describe:

- the user-facing app name and summary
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
| `requiredRecipeIDs` | Array of strings | Yes | Recipe IDs that this recipe depends on. Use an empty array when there are none. |
| `recommendedRecipeIDs` | Array of strings | Yes | Optional related recipe IDs Homebrew Assistant should suggest. Use an empty array when there are none. |
| `download` | Dictionary | Yes | The ZIP file Homebrew Assistant should download and verify. |

Keys that this reference does not define are ignored, both here and in the `download` dictionary.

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
| `baseURL` | String | Yes | HTTPS base URL for the download. Must end with `/` and must not contain a query string or a fragment. |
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
| Symbolic links or hard links | Invalid. |

## Versioning rules

`schemaVersion` is the only version key in the recipe format.

A new homebrew release should be represented by an updated recipe with a current `download` dictionary and checksum.

## Recipe requirements

A recipe is invalid if any of these is true, after leaving out Finder's `.DS_Store` files.

A value of the wrong type counts as missing. Text counts as empty when it has only whitespace, such as spaces, tabs, or line breaks.

| Problem | Why it matters |
|---|---|
| The `Recipes` folder contains anything that is not a `.hbarecipe` folder | Every item in the catalog must be a recipe. |
| The package contains anything but folders and the regular files in the [package layout](#package-layout) | Recipes are metadata and must not bundle other files. |
| The package, or anything in it, is a symbolic link | A link could stand in for a file outside the package. |
| `Contents/Recipe.plist` is missing or is not a valid property list with a dictionary at its top level | A recipe cannot be read without its manifest. |
| `schemaVersion` is missing, is not an integer, or is unsupported | Prevents parsing incompatible recipe formats. |
| `id` is missing, is empty, is not unique, or uses unsupported characters | Recipes need stable identifiers. |
| `name` is missing or empty | Recipes need a stable literal display name. |
| `summaryKey` is missing or empty | Recipes need a localized summary for the UI. |
| `Contents/Resources/en.lproj/Recipe.strings` is missing, or its text for `summaryKey` is missing or empty | Every recipe needs at least an English summary. |
| A `Recipe.strings` file is not a valid list of keys and values, or has a value that is not text | These files hold only text for users. |
| `requiredRecipeIDs` is missing or is not an array of strings | Relationship parsing should be simple and consistent. |
| `recommendedRecipeIDs` is missing or is not an array of strings | Relationship parsing should be simple and consistent. |
| A related recipe ID is unknown | Prevents prompts or suggestions from pointing to nonexistent recipes. |
| A related recipe ID references the recipe's own `id` | Prevents self-referential prompts or suggestions. |
| A related recipe array contains duplicate IDs | Prevents duplicate prompts or suggestions. |
| The same ID appears in both `requiredRecipeIDs` and `recommendedRecipeIDs` | A related recipe should not be both required and recommended by the same recipe. |
| `download` is missing or is not a dictionary | Every recipe must reference exactly one ZIP download. |
| `download.baseURL` is missing, is not a valid HTTPS address, does not end with `/`, or contains a user name, a password, a `.` or `..` folder, a query string, or a fragment | Keeps download URL construction simple and safe. |
| `download.filename` is missing, contains `/` or `\`, is not a valid file name, or does not end in `.zip` case-insensitively | Homebrew Assistant supports ZIP downloads only. |
| `download.baseURL` followed by `download.filename` is not a valid address for that file | Homebrew Assistant downloads from exactly that address. |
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
