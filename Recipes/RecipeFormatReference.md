#  <#Title#>


# Homebrew Assistant Recipe Reference

A Homebrew Assistant Recipe is a property list file that describes how Homebrew Assistant should present, download, verify, extract, and install a Wii homebrew package.

Recipes are metadata and workflow instructions. They are not the homebrew app itself.

## Top-level keys

| Key | Type | Required | Description |
|---|---:|---:|---|
| `schemaVersion` | Integer | Yes | Version of the recipe schema used by this file. Allows Homebrew Assistant to evolve the format over time. |
| `id` | String | Yes | Stable machine-readable identifier for the recipe. Should be lowercase and unique, such as `usbloadergx`. |
| `nameKey` | String | Yes | Localization key for the user-facing recipe name. |
| `summaryKey` | String | Yes | Localization key for the short user-facing recipe summary. |
| `type` | String | Yes | Declares what kind of item the recipe installs. |
| `required` | Boolean | Yes | Whether this recipe is mandatory for the workflow. |
| `enabledByDefault` | Boolean | Yes | Whether this recipe is selected by default when optional. |
| `recipeVersion` | String | Yes | Version of the recipe metadata itself. |
| `contentVersion` | String | Yes | Version of the homebrew content this recipe installs. |
| `recipeSource` | String | Yes | Describes where the recipe definition came from. |
| `downloads` | Array of dictionaries | Usually | Download instructions for files needed by the recipe. |
| `extract` | Array of dictionaries | Optional | Extraction instructions for downloaded archives. |
| `allowedRoots` | Array of strings | Recommended | SD card root paths this recipe is allowed to write into. |
| `copy` | Array of dictionaries | Usually | Copy/install instructions from staging to the SD card. |
| `postInstallInstructionKeys` | Array of strings | Optional | Localization keys for instructions shown after installation. |

## String values

### `type`

Describes the kind of thing the recipe installs.

| Value | Meaning |
|---|---|
| `app` | Installs a Homebrew Channel app, usually under `apps/<app_id>/`. |

Potential future values could include `asset`, `channel`, `theme`, or `configuration`, but the visible recipe currently uses only `app`.

### `recipeSource`

Describes where the recipe metadata came from.

| Value | Meaning |
|---|---|
| `bundled` | The recipe ships with Homebrew Assistant or is included in the app's curated recipe set. |

Possible future values could include:

| Value | Meaning |
|---|---|
| `remote` | The recipe was loaded from the official Homebrew Assistant Recipe repository. |
| `user` | The recipe was imported or created by the user. |

## `downloads` entries

Each item in the `downloads` array describes one file Homebrew Assistant should download.

| Key | Type | Required | Description |
|---|---:|---:|---|
| `id` | String | Yes | Local identifier for this download. Other sections, such as `extract`, refer to this value. |
| `url` | String | Yes | Source URL for the file. |
| `filename` | String | Yes | Local filename to use after download. |
| `kind` | String | Yes | Describes what kind of downloaded file this is. |
| `archiveFormat` | String | Required when `kind` is `archive` | Archive format used by the downloaded file. |
| `checksum` | String | Strongly recommended | Expected checksum for verification. |
| `required` | Boolean | Yes | Whether installation should fail if this download is unavailable or invalid. |

### `downloads.kind`

| Value | Meaning |
|---|---|
| `archive` | The downloaded file is an archive that must be extracted before installation. |

Possible future values could include:

| Value | Meaning |
|---|---|
| `file` | The downloaded item is a single file copied directly without extraction. |

### `downloads.archiveFormat`

| Value | Meaning |
|---|---|
| `zip` | ZIP archive. |

Possible future values could include:

| Value | Meaning |
|---|---|
| `tar` | TAR archive. |
| `tar.gz` | Gzipped TAR archive. |
| `7z` | 7-Zip archive. |

### `downloads.checksum`

Format:

```text
algorithm:hexDigest
```

Example:

```text
sha256:83e3fa9e18fd715c9617125d674b4b965eddff2ee8c54f11394c0bbc04a421a2
```

| Algorithm | Meaning |
|---|---|
| `sha256` | SHA-256 checksum. Preferred for recipe downloads. |

## `extract` entries

Each item in the `extract` array describes how to extract a downloaded archive.

| Key | Type | Required | Description |
|---|---:|---:|---|
| `downloadID` | String | Yes | Refers to the `id` of a download entry. |
| `destination` | String | Yes | Internal staging destination where the archive should be extracted. |

Example:

```xml
<key>downloadID</key>
<string>main</string>

<key>destination</key>
<string>staging/usbloadergx</string>
```

`destination` should point to a staging path, not directly to the SD card.

## `allowedRoots`

`allowedRoots` is an array of SD card root-relative paths the recipe is permitted to write into.

Example:

```xml
<key>allowedRoots</key>
<array>
    <string>apps/</string>
</array>
```

| Value | Meaning |
|---|---|
| `apps/` | The recipe may install files under the Homebrew Channel apps directory. |

Possible future values could include:

| Value | Meaning |
|---|---|
| `private/` | Wii private data directory. |
| `wad/` | WAD storage directory. |
| `config/` | Configuration directory. |
| `usb-loader/` | USB loader configuration or asset directory. |

The exact allowed values should stay intentionally narrow. Recipes should not be allowed to write arbitrary root-level paths unless the app explicitly supports and validates them.

## `copy` entries

Each item in the `copy` array describes one filesystem copy operation from staging to the SD card.

| Key | Type | Required | Description |
|---|---:|---:|---|
| `from` | String | Yes | Source path, usually inside `staging/`. |
| `to` | String | Yes | Destination path relative to the SD card root. |
| `kind` | String | Yes | Type of item being copied. |
| `overwrite` | String | Yes | Defines behavior when the destination already exists. |

### `copy.kind`

| Value | Meaning |
|---|---|
| `directory` | Copy a directory and its contents. |

Possible future values could include:

| Value | Meaning |
|---|---|
| `file` | Copy a single file. |

### `copy.overwrite`

| Value | Meaning |
|---|---|
| `confirm` | Ask the user before replacing an existing destination. |

Possible future values could include:

| Value | Meaning |
|---|---|
| `never` | Do not overwrite an existing file or directory. Treat the existing destination as a conflict. |
| `always` | Replace the existing destination without asking. Should be used sparingly. |
| `merge` | Merge directory contents without deleting unrelated existing files. |
| `backup` | Preserve the existing destination by renaming or copying it before installing the new content. |

For safety, `confirm` is a good default for third-party homebrew apps.

## `postInstallInstructionKeys`

An array of localization keys for follow-up instructions shown after the recipe is installed.

Example:

```xml
<key>postInstallInstructionKeys</key>
<array>
    <string>recipe.usbloadergx.postinstall.1</string>
</array>
```

Each string should correspond to a localized user-facing instruction.

Example meaning:

| Key | Meaning |
|---|---|
| `recipe.usbloadergx.postinstall.1` | First post-install instruction for USB Loader GX. |

## Recommended validation rules

A recipe should be rejected or marked invalid if:

| Rule | Reason |
|---|---|
| `schemaVersion` is missing or unsupported | Prevents parsing incompatible recipe formats. |
| `id` is missing or not unique | Recipes need stable identifiers. |
| `downloads[].checksum` is missing for remote downloads | Prevents silent tampering or corrupted downloads. |
| `extract[].downloadID` does not match a download `id` | Extraction would reference a nonexistent file. |
| `copy[].to` is outside `allowedRoots` | Prevents recipes from writing unexpected SD card paths. |
| `copy[].from` does not point inside staging | Prevents recipes from copying arbitrary local files. |
| `overwrite` uses an unknown value | Prevents unsafe default behavior. |
| `archiveFormat` uses an unsupported value | Prevents failed or unsafe extraction. |

## Example: USB Loader GX

```xml
<key>id</key>
<string>usbloadergx</string>

<key>type</key>
<string>app</string>

<key>contentVersion</key>
<string>4.0-r1283</string>

<key>recipeSource</key>
<string>bundled</string>
```

This describes an optional Homebrew Channel app recipe for USB Loader GX. It downloads a ZIP archive, verifies it with SHA-256, extracts it into staging, and copies the app directory to:

```text
apps/usbloader_gx
```

on the selected SD card.
