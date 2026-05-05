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

# Homebrew Assistant Recipe Format Reference

This document describes the public Homebrew Assistant Recipe format for contributors who want to create or review recipes.

A Homebrew Assistant Recipe is a property list file that describes how Homebrew Assistant should present, download, verify, extract, and install a Wii homebrew package.

Recipes are metadata and workflow instructions. They are not the homebrew app itself. Third-party homebrew files should come from their original source, and recipes should describe how Homebrew Assistant can safely fetch and install those files.

## What recipes are for

Recipes let Homebrew Assistant support homebrew apps without hard-coding every app-specific workflow into the app binary.

A recipe can describe:

- the user-facing name and summary for a homebrew app
- where the app should be downloaded from
- how the download should be verified
- how an archive should be extracted
- which files should be copied to the selected SD card
- what instructions should be shown after installation

A recipe should not contain bundled homebrew binaries or files. It should describe where those files come from and how to install them safely.

## Minimal recipe example

This example shows the basic shape of a recipe. Real recipes should include a checksum for every remote download.

```xml
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>schemaVersion</key>
    <integer>1</integer>

    <key>id</key>
    <string>exampleapp</string>

    <key>nameKey</key>
    <string>recipe.exampleapp.name</string>

    <key>summaryKey</key>
    <string>recipe.exampleapp.summary</string>

    <key>type</key>
    <string>app</string>

    <key>required</key>
    <false/>

    <key>enabledByDefault</key>
    <true/>

    <key>recipeVersion</key>
    <string>1.0.0</string>

    <key>contentVersion</key>
    <string>1.0.0</string>

    <key>recipeSource</key>
    <string>public</string>

    <key>downloads</key>
    <array>
        <dict>
            <key>id</key>
            <string>main</string>

            <key>url</key>
            <string>https://example.com/exampleapp.zip</string>

            <key>filename</key>
            <string>exampleapp.zip</string>

            <key>kind</key>
            <string>archive</string>

            <key>archiveFormat</key>
            <string>zip</string>

            <key>checksum</key>
            <string>sha256:example-checksum-goes-here</string>

            <key>required</key>
            <true/>
        </dict>
    </array>

    <key>extract</key>
    <array>
        <dict>
            <key>downloadID</key>
            <string>main</string>

            <key>destination</key>
            <string>staging/exampleapp</string>
        </dict>
    </array>

    <key>allowedRoots</key>
    <array>
        <string>apps/</string>
    </array>

    <key>copy</key>
    <array>
        <dict>
            <key>from</key>
            <string>staging/exampleapp/apps/exampleapp</string>

            <key>to</key>
            <string>apps/exampleapp</string>

            <key>kind</key>
            <string>directory</string>

            <key>overwrite</key>
            <string>confirm</string>
        </dict>
    </array>
</dict>
</plist>
```

## Top-level keys

| Key | Type | Required | Description |
|---|---:|---:|---|
| `schemaVersion` | Integer | Yes | Version of the recipe format used by this file. Allows Homebrew Assistant to evolve the format over time while still recognizing older recipes. |
| `id` | String | Yes | Stable machine-readable identifier for the recipe. Should be lowercase, unique, and suitable for filenames or paths, such as `usbloadergx`. |
| `nameKey` | String | Yes | Localization key for the user-facing recipe name. |
| `summaryKey` | String | Yes | Localization key for the short user-facing recipe summary. |
| `type` | String | Yes | Declares what kind of item the recipe installs. See `type` values below. |
| `required` | Boolean | Yes | Whether this recipe is mandatory for the workflow. Public homebrew app recipes are usually optional, so this is usually `false`. |
| `enabledByDefault` | Boolean | Yes | Whether this recipe is selected by default when optional. |
| `recipeVersion` | String | Yes | Version of the recipe metadata itself. Increment this when the recipe changes, even if the downloaded homebrew app version does not change. |
| `contentVersion` | String | Yes | Version of the homebrew content this recipe installs. This should match the upstream project version when possible. |
| `recipeSource` | String | Yes | Describes where the recipe definition came from. See `recipeSource` values below. |
| `downloads` | Array of dictionaries | Usually | Download instructions for files needed by the recipe. |
| `extract` | Array of dictionaries | Optional | Extraction instructions for downloaded archives. Required when a recipe downloads an archive that must be extracted. |
| `allowedRoots` | Array of strings | Recommended | SD card root paths this recipe is allowed to write into. |
| `copy` | Array of dictionaries | Usually | Copy/install instructions from staging to the SD card. |
| `postInstallInstructionKeys` | Array of strings | Optional | Localization keys for instructions shown after installation. |

## Allowed string values

### `type`

Describes the kind of thing the recipe installs.

| Value | Meaning |
|---|---|
| `app` | Installs a Homebrew Channel app, usually under `apps/<app_id>/`. |

Only documented values should be used. Do not invent new `type` values in public recipes unless Homebrew Assistant has added support for them.

### `recipeSource`

Describes where the recipe metadata came from.

| Value | Meaning |
|---|---|
| `bundled` | The recipe ships with Homebrew Assistant or is included in the app's curated built-in recipe set. |
| `public` | The recipe came from the public Homebrew Assistant Recipes repository. |
| `user` | The recipe was imported or created locally by the user. |

Public recipe submissions should normally use `public`.

## `downloads` entries

Each item in the `downloads` array describes one file Homebrew Assistant should download.

| Key | Type | Required | Description |
|---|---:|---:|---|
| `id` | String | Yes | Local identifier for this download. Other sections, such as `extract`, refer to this value. |
| `url` | String | Yes | Source URL for the file. Prefer stable upstream release URLs. |
| `filename` | String | Yes | Local filename to use after download. |
| `kind` | String | Yes | Describes what kind of downloaded file this is. See `downloads.kind` values below. |
| `archiveFormat` | String | Required when `kind` is `archive` | Archive format used by the downloaded file. |
| `checksum` | String | Strongly recommended | Expected checksum for verification. Public recipes should include this for every remote download. |
| `required` | Boolean | Yes | Whether installation should fail if this download is unavailable or invalid. |

### `downloads.kind`

| Value | Meaning |
|---|---|
| `archive` | The downloaded file is an archive that must be extracted before installation. |
| `file` | The downloaded item is a single file copied directly without extraction. |

### `downloads.archiveFormat`

| Value | Meaning |
|---|---|
| `zip` | ZIP archive. |

Only documented archive formats should be used. Additional archive formats require explicit app support before they can be used in public recipes.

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

Public recipes should use SHA-256 checksums for remote downloads whenever possible.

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

The exact allowed values should stay intentionally narrow. Recipes should not be allowed to write arbitrary root-level paths unless the app explicitly supports and validates them.

## `copy` entries

Each item in the `copy` array describes one filesystem copy operation from staging to the SD card.

| Key | Type | Required | Description |
|---|---:|---:|---|
| `from` | String | Yes | Source path, usually inside `staging/`. |
| `to` | String | Yes | Destination path relative to the SD card root. Must be under one of the paths listed in `allowedRoots`. |
| `kind` | String | Yes | Type of item being copied. See `copy.kind` values below. |
| `overwrite` | String | Yes | Defines behavior when the destination already exists. See `copy.overwrite` values below. |

### `copy.kind`

| Value | Meaning |
|---|---|
| `directory` | Copy a directory and its contents. |
| `file` | Copy a single file. |

### `copy.overwrite`

| Value | Meaning |
|---|---|
| `confirm` | Ask the user before replacing an existing destination. |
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

## Path rules

Recipe paths should be predictable, root-relative, and constrained.

- `extract.destination` should point into a staging directory, such as `staging/exampleapp`.
- `copy.from` should usually point somewhere inside staging.
- `copy.to` should be relative to the SD card root.
- `copy.to` must be under one of the directories listed in `allowedRoots`.
- Public recipes should not use absolute paths.
- Public recipes should not use parent-directory traversal such as `../`.

## Versioning rules

Use `recipeVersion` and `contentVersion` for different purposes.

| Key | Meaning | When to change it |
|---|---|---|
| `recipeVersion` | Version of the recipe metadata. | Change this when the recipe changes, such as a new download URL, checksum, copy path, or post-install instruction. |
| `contentVersion` | Version of the upstream homebrew content. | Change this when the homebrew app version changes. |

For example, if the USB Loader GX download URL changes but still points to the same USB Loader GX release, increment `recipeVersion` but keep `contentVersion` the same.

## Validation checklist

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
| A path is absolute or contains `../` | Prevents recipes from escaping the intended staging or SD card directories. |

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

# Homebrew Assistant Recipe Format Reference

This document describes the public Homebrew Assistant Recipe format for contributors who want to create or review recipes.

A Homebrew Assistant Recipe is a property list file that describes how Homebrew Assistant should present, download, verify, extract, and install a Wii homebrew package.

Recipes are metadata and workflow instructions. They are not the homebrew app itself. Homebrew Assistant does not bundle public recipes with the app, and the security model does not allow users to import local recipes. Public recipes are expected to come from the Homebrew Assistant Recipes repository.

Third-party homebrew files should come from their original source. Recipes should describe how Homebrew Assistant can safely fetch, verify, and install those files.

## What recipes are for

Recipes let Homebrew Assistant support homebrew apps without hard-coding every app-specific workflow into the app binary.

A recipe can describe:

- the user-facing name and summary for a homebrew app
- where the app should be downloaded from
- how the download should be verified
- how an archive should be extracted
- which files should be copied to the selected SD card
- what instructions should be shown after installation

A recipe should not contain bundled homebrew binaries or files. It should describe where those files come from and how to install them safely.

## Minimal recipe example

This example shows the basic shape of a recipe. Real recipes should include a checksum for every remote download.

```xml
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>schemaVersion</key>
    <integer>1</integer>

    <key>id</key>
    <string>exampleapp</string>

    <key>nameKey</key>
    <string>recipe.exampleapp.name</string>

    <key>summaryKey</key>
    <string>recipe.exampleapp.summary</string>

    <key>type</key>
    <string>app</string>

    <key>required</key>
    <false/>

    <key>enabledByDefault</key>
    <true/>

    <key>recipeVersion</key>
    <string>1.0.0</string>

    <key>contentVersion</key>
    <string>1.0.0</string>

    <key>recipeSource</key>
    <string>public</string>

    <key>downloads</key>
    <array>
        <dict>
            <key>id</key>
            <string>main</string>

            <key>url</key>
            <string>https://example.com/exampleapp.zip</string>

            <key>filename</key>
            <string>exampleapp.zip</string>

            <key>kind</key>
            <string>archive</string>

            <key>archiveFormat</key>
            <string>zip</string>

            <key>checksum</key>
            <string>sha256:example-checksum-goes-here</string>

            <key>required</key>
            <true/>
        </dict>
    </array>

    <key>extract</key>
    <array>
        <dict>
            <key>downloadID</key>
            <string>main</string>

            <key>destination</key>
            <string>staging/exampleapp</string>
        </dict>
    </array>

    <key>allowedRoots</key>
    <array>
        <string>apps/</string>
    </array>

    <key>copy</key>
    <array>
        <dict>
            <key>from</key>
            <string>staging/exampleapp/apps/exampleapp</string>

            <key>to</key>
            <string>apps/exampleapp</string>

            <key>kind</key>
            <string>directory</string>

            <key>overwrite</key>
            <string>confirm</string>
        </dict>
    </array>
</dict>
</plist>
```

## Top-level keys

| Key | Type | Required | Description |
|---|---:|---:|---|
| `schemaVersion` | Integer | Yes | Version of the recipe format used by this file. Allows Homebrew Assistant to evolve the format over time while still recognizing older recipes. |
| `id` | String | Yes | Stable machine-readable identifier for the recipe. Should be lowercase, unique, and suitable for filenames or paths, such as `usbloadergx`. |
| `nameKey` | String | Yes | Localization key for the user-facing recipe name. |
| `summaryKey` | String | Yes | Localization key for the short user-facing recipe summary. |
| `type` | String | Yes | Declares what kind of item the recipe installs. See `type` values below. |
| `required` | Boolean | Yes | Whether this recipe is mandatory for the workflow. Public homebrew app recipes are usually optional, so this is usually `false`. |
| `enabledByDefault` | Boolean | Yes | Whether this recipe is selected by default when optional. |
| `recipeVersion` | String | Yes | Version of the recipe metadata itself. Increment this when the recipe changes, even if the downloaded homebrew app version does not change. |
| `contentVersion` | String | Yes | Version of the homebrew content this recipe installs. This should match the upstream project version when possible. |
| `recipeSource` | String | Yes | Describes where the recipe definition came from. Public recipes should use `public`. |
| `downloads` | Array of dictionaries | Usually | Download instructions for files needed by the recipe. |
| `extract` | Array of dictionaries | Optional | Extraction instructions for downloaded archives. Required when a recipe downloads an archive that must be extracted. |
| `allowedRoots` | Array of strings | Recommended | SD card root paths this recipe is allowed to write into. |
| `copy` | Array of dictionaries | Usually | Copy/install instructions from staging to the SD card. |
| `postInstallInstructionKeys` | Array of strings | Optional | Localization keys for instructions shown after installation. |

## Allowed string values

### `type`

Describes the kind of thing the recipe installs.

| Value | Meaning |
|---|---|
| `app` | Installs a Homebrew Channel app, usually under `apps/<app_id>/`. |

Only documented values should be used. Do not invent new `type` values in public recipes unless Homebrew Assistant has added support for them.

### `recipeSource`

Describes where the recipe metadata came from.

| Value | Meaning |
|---|---|
| `public` | The recipe came from the public Homebrew Assistant Recipes repository. |

Public recipe submissions should use `public`. Homebrew Assistant does not support bundled public recipes or user-imported local recipes.

## `downloads` entries

Each item in the `downloads` array describes one file Homebrew Assistant should download.

| Key | Type | Required | Description |
|---|---:|---:|---|
| `id` | String | Yes | Local identifier for this download. Other sections, such as `extract`, refer to this value. |
| `url` | String | Yes | Source URL for the file. Prefer stable upstream release URLs. |
| `filename` | String | Yes | Local filename to use after download. |
| `kind` | String | Yes | Describes what kind of downloaded file this is. See `downloads.kind` values below. |
| `archiveFormat` | String | Required when `kind` is `archive` | Archive format used by the downloaded file. |
| `checksum` | String | Strongly recommended | Expected checksum for verification. Public recipes should include this for every remote download. |
| `required` | Boolean | Yes | Whether installation should fail if this download is unavailable or invalid. |

### `downloads.kind`

| Value | Meaning |
|---|---|
| `archive` | The downloaded file is an archive that must be extracted before installation. |
| `file` | The downloaded item is a single file copied directly without extraction. |

### `downloads.archiveFormat`

| Value | Meaning |
|---|---|
| `zip` | ZIP archive. |

Only documented archive formats should be used. Additional archive formats require explicit app support before they can be used in public recipes.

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

Public recipes should use SHA-256 checksums for remote downloads whenever possible.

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

The exact allowed values should stay intentionally narrow. Recipes should not be allowed to write arbitrary root-level paths unless the app explicitly supports and validates them.

## `copy` entries

Each item in the `copy` array describes one filesystem copy operation from staging to the SD card.

| Key | Type | Required | Description |
|---|---:|---:|---|
| `from` | String | Yes | Source path, usually inside `staging/`. |
| `to` | String | Yes | Destination path relative to the SD card root. Must be under one of the paths listed in `allowedRoots`. |
| `kind` | String | Yes | Type of item being copied. See `copy.kind` values below. |
| `overwrite` | String | Yes | Defines behavior when the destination already exists. See `copy.overwrite` values below. |

### `copy.kind`

| Value | Meaning |
|---|---|
| `directory` | Copy a directory and its contents. |
| `file` | Copy a single file. |

### `copy.overwrite`

| Value | Meaning |
|---|---|
| `confirm` | Ask the user before replacing an existing destination. |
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

## Path rules

Recipe paths should be predictable, root-relative, and constrained.

- `extract.destination` should point into a staging directory, such as `staging/exampleapp`.
- `copy.from` should usually point somewhere inside staging.
- `copy.to` should be relative to the SD card root.
- `copy.to` must be under one of the directories listed in `allowedRoots`.
- Public recipes should not use absolute paths.
- Public recipes should not use parent-directory traversal such as `../`.

## Versioning rules

Use `recipeVersion` and `contentVersion` for different purposes.

| Key | Meaning | When to change it |
|---|---|---|
| `recipeVersion` | Version of the recipe metadata. | Change this when the recipe changes, such as a new download URL, checksum, copy path, or post-install instruction. |
| `contentVersion` | Version of the upstream homebrew content. | Change this when the homebrew app version changes. |

For example, if the USB Loader GX download URL changes but still points to the same USB Loader GX release, increment `recipeVersion` but keep `contentVersion` the same.

## Validation checklist

A recipe should be rejected or marked invalid if:

| Rule | Reason |
|---|---|
| `schemaVersion` is missing or unsupported | Prevents parsing incompatible recipe formats. |
| `id` is missing or not unique | Recipes need stable identifiers. |
| `recipeSource` is not `public` | Homebrew Assistant only accepts recipes from the public recipe repository. |
| `downloads[].checksum` is missing for remote downloads | Prevents silent tampering or corrupted downloads. |
| `extract[].downloadID` does not match a download `id` | Extraction would reference a nonexistent file. |
| `copy[].to` is outside `allowedRoots` | Prevents recipes from writing unexpected SD card paths. |
| `copy[].from` does not point inside staging | Prevents recipes from copying arbitrary local files. |
| `overwrite` uses an unknown value | Prevents unsafe default behavior. |
| `archiveFormat` uses an unsupported value | Prevents failed or unsafe extraction. |
| A path is absolute or contains `../` | Prevents recipes from escaping the intended staging or SD card directories. |

## Example: USB Loader GX

```xml
<key>id</key>
<string>usbloadergx</string>

<key>type</key>
<string>app</string>

<key>contentVersion</key>
<string>4.0-r1283</string>

<key>recipeSource</key>
<string>public</string>
```

This describes an optional Homebrew Channel app recipe for USB Loader GX. It downloads a ZIP archive, verifies it with SHA-256, extracts it into staging, and copies the app directory to:

```text
apps/usbloader_gx
```

on the selected SD card.
