# Homebrew Assistant Recipe Development Notes

This document captures developer-facing recipe parser, validation, and app-behavior decisions that should not appear in the contributor-facing recipe format reference.

The contributor reference should describe only the current public recipe schema. This document records app-owned behavior, rejected schema keys, and parser rules that support that schema.

## Current public recipe schema

A public recipe currently contains these top-level keys:

```text
schemaVersion
id
name
summaryKey
requiredRecipeIDs
recommendedRecipeIDs
download
```

The `download` dictionary contains:

```text
baseURL
filename
checksumSHA256
```

A recipe package must not contain bundled homebrew binaries or files. Public recipes reference one remote ZIP download.

## App-owned behavior

The recipe format is intentionally declarative. Recipes describe metadata and a verified remote ZIP source. Homebrew Assistant owns the behavior around that data.

Homebrew Assistant owns:

- recipe trust and provenance
- default selection behavior
- built-in required workflow components
- prompting and UI action behavior
- overwrite behavior
- download cache location
- extraction location
- temporary staging or prepared-download locations
- ZIP path discovery
- SD card copy planning
- archive entry validation
- checksum verification

Recipes must not decide those behaviors.

## Removed or rejected public recipe keys

The following keys were considered or previously appeared in draft recipe examples, but are not part of the public recipe schema.

### App policy keys

```text
required
enabledByDefault
recipeSource
```

These are app or trusted-index policy decisions, not recipe metadata.

### Version keys

```text
recipeVersion
contentVersion
upstreamVersion
appVersion
artifactVersion
fileVersion
```

The recipe format keeps only `schemaVersion`.

A new homebrew release is represented by an updated recipe with a new `download` dictionary and checksum. The app does not need a separate upstream-content version key in the recipe schema for now.

### Content type keys

```text
type
kind
archiveFormat
```

The public format supports one ZIP download. Homebrew Assistant discovers installable content from the ZIP hierarchy instead of relying on a recipe-declared type.

### Download collection keys

```text
downloads
downloads[].id
downloads[].required
```

The public format supports exactly one ZIP download per recipe, represented by the singular `download` dictionary. Every recipe download is required.

### Path and copy keys

```text
extract
allowedRoots
copy
installPaths
sourcePath
toSDPath
from
to
overwrite
```

Recipes must not declare staging paths, extraction destinations, source paths, destination paths, install paths, copy operations, allowed roots, or overwrite behavior.

Homebrew Assistant derives installable paths from the ZIP hierarchy and owns all copy behavior.

### Old relationship object keys

```text
hasPrerequisites
prerequisites
hasRecommendations
recommendations
hasDependencies
dependencies
kind
requirementLevel
recommendationLevel
resolutionBehavior
resolutionRecipeIDs
recipeIDs
titleKey
detailKey
actionKey
```

Relationship objects were replaced by two simple arrays:

```text
requiredRecipeIDs
recommendedRecipeIDs
```

Homebrew Assistant derives prompts and suggestions from those arrays.

### Old localization keys

```text
nameKey
relationship summaryKey
relationship titleKey
relationship detailKey
relationship actionKey
```

The current public schema localizes only the top-level recipe summary through `summaryKey`.

The recipe `name` is a literal, non-localized app or project name.

## Parser rules

### Schema version

`schemaVersion` must be the first key in `Recipe.plist` and must be an integer.

Current value:

```xml
<key>schemaVersion</key>
<integer>1</integer>
```

Use whole-number schema versions only. Avoid decimal versions such as `1.1`.

### Recipe ID validation

Recipe `id` values must be:

- stable
- unique
- lowercase ASCII only
- letters, numbers, and hyphens only
- not display names
- not filenames

Examples:

```text
usb-loader-gx
priiloader-installer
priiloader-launcher
```

Localization keys should match the recipe `id` where practical:

```text
recipe.usb-loader-gx.summary
recipe.priiloader-installer.summary
```

### Name validation

`name` is a literal display name and should not be localized.

Examples:

```text
USB Loader GX
Priiloader Installer
Priiloader Launcher
```

### Summary validation

`summaryKey` must be present and non-empty.

The referenced key should exist in each supported `Recipe.strings` file.

## Download validation

The current public format supports exactly one remote ZIP download per recipe.

The `download` dictionary must contain:

```text
baseURL
filename
checksumSHA256
```

### URL construction

Homebrew Assistant forms the download URL by appending `filename` to `baseURL`.

Rules:

- `baseURL` must begin with `https://`.
- `baseURL` must end with `/`.
- `baseURL` must not contain a query string.
- `baseURL` must not point directly to a ZIP file.
- `filename` must be the filename exactly as it appears in a valid download URL.
- `filename` must be filename-only, not a path.
- `filename` must not begin with `/`.
- `filename` must not contain `/` or `\\`.
- `filename` must end in `.zip`, case-insensitively.
- `baseURL + filename` must form a valid download URL.

### ZIP-only support

Homebrew Assistant supports ZIP downloads only.

Unsupported archive formats should be rejected or ignored by validation, not modeled in the recipe schema.

### Checksum validation

`checksumSHA256` is required for every recipe download.

Rules:

- lowercase hexadecimal only
- exactly 64 characters
- no `sha256:` prefix

Homebrew Assistant must verify the downloaded ZIP against `checksumSHA256` before extracting or copying anything.

If verification fails, Homebrew Assistant must not use the downloaded file.

## ZIP and SD card layout

The downloaded ZIP file determines the SD card layout.

Supported installable content:

```text
apps/<homebrew-app-folder>/...
wads/<file>.wad
```

Homebrew Assistant copies supported ZIP entries to the same relative paths on the selected SD card.

ZIP entries outside `apps/` or `wads/` are not installable recipe content.

Invalid ZIP entries include:

- absolute paths
- paths containing `../`
- entries that would escape the intended SD card layout

The app owns the decision to reject the entire ZIP or ignore non-installable entries. The contributor reference only needs to say that such entries are not installable recipe content.

## Related recipe logic

The public schema uses two required arrays:

```text
requiredRecipeIDs
recommendedRecipeIDs
```

Both arrays must be present. Empty arrays mean there are no related recipes of that kind.

Values must be recipe `id` values, not display names or filenames.

### Required recipe behavior

`requiredRecipeIDs` means the selected recipe depends on the listed recipe IDs.

Homebrew Assistant should prompt the user to include required related recipes. It should not silently force them, because the user may know that the requirement is already satisfied.

Required recipe IDs are transitive.

Example:

```text
A requires B
B requires C
```

Selecting A should discover both B and C as required related recipes.

### Recommended recipe behavior

`recommendedRecipeIDs` means the listed recipes are optional suggestions.

Recommendations are direct only.

Example:

```text
A recommends B
B recommends C
```

Selecting A should suggest B only. It should not also suggest C unless B is selected directly.

Declining a recommended recipe must not block SD card preparation.

### Relationship validation

Rules:

- referenced IDs must exist in the known recipe set
- a recipe must not reference its own `id`
- duplicate IDs in the same array are invalid
- the same ID must not appear in both `requiredRecipeIDs` and `recommendedRecipeIDs` for the same recipe
- circular `requiredRecipeIDs` references are invalid
- a recommendation in one direction and a requirement in the other direction is allowed

Allowed example:

```text
Priiloader Installer recommends Priiloader Launcher.
Priiloader Launcher requires Priiloader Installer.
```

## UI behavior derived by the app

Recipes do not declare buttons, action text, prompts, or resolution behavior.

The app should derive UI behavior from the relationship arrays:

- `requiredRecipeIDs` populated: prompt the user to include required related recipes
- `recommendedRecipeIDs` populated: offer optional related recipes
- empty arrays: show no related recipe prompt

Button wording, prompt layout, and whether the user can continue without selecting a related recipe are app decisions.

## Contributor document scope

The contributor-facing `RecipeFormatReference.md` should:

- describe only current public schema keys
- avoid mentioning removed or rejected keys
- avoid future speculative keys or values
- avoid internal implementation details unless they directly affect contributors
- explain only what a contributor must write and what the app expects

Developer-only parser and app behavior belongs in this document.
