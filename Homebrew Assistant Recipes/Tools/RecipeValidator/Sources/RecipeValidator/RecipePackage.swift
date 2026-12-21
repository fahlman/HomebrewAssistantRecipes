import Foundation

/// One entry in the `Recipes` folder, with the faults found inside it.
struct RecipePackage {
    static let manifestPath = "Contents/Recipe.plist"
    static let englishStringsPath = "Contents/Resources/en.lproj/Recipe.strings"

    let name: String
    let manifest: RecipeManifest?
    let faults: [RecipeFault]

    init(at url: URL) throws {
        name = url.lastPathComponent

        let isFolder = try url.resourceValues(forKeys: [.isDirectoryKey]).isDirectory == true
        guard isFolder, url.pathExtension == "hbarecipe" else {
            self.manifest = nil
            self.faults = [.notARecipePackage]
            return
        }

        var faults: [RecipeFault] = []
        // Compared by exact path: this Mac's file system would open "recipe.plist" too,
        // but a case-sensitive one, or GitHub, would not.
        var recipeFiles: Set<String> = []
        for item in try Self.items(in: url) {
            if item.isRegularFile, item.path == Self.manifestPath || Self.isStringsPath(item.path) {
                recipeFiles.insert(item.path)
            } else {
                faults.append(.unexpectedFile(item.path))
            }
        }

        var manifest: RecipeManifest?
        if !recipeFiles.contains(Self.manifestPath) {
            faults.append(.missingFile(Self.manifestPath))
        } else if let values = Self.dictionary(at: url.appending(path: Self.manifestPath)) {
            let readManifest = RecipeManifest(values)
            faults += readManifest.faults
            manifest = readManifest
        } else {
            faults.append(.unreadableFile(Self.manifestPath))
        }

        for path in recipeFiles.filter(Self.isStringsPath).sorted() {
            guard let strings = Self.dictionary(at: url.appending(path: path)) else {
                faults.append(.unreadableFile(path))
                continue
            }
            if path == Self.englishStringsPath, let key = manifest?.summaryKey {
                let summary = strings[key] as? String ?? ""
                if summary.allSatisfy(\.isWhitespace) {
                    faults.append(.noEnglishText(key: key))
                }
            }
        }
        if !recipeFiles.contains(Self.englishStringsPath) {
            faults.append(.missingFile(Self.englishStringsPath))
        }

        self.manifest = manifest
        self.faults = faults
    }

    /// Everything in the package that isn't a folder, by path relative to it. Symbolic
    /// links are listed as they are, not followed, so none can stand in for a recipe file.
    private static func items(in package: URL) throws -> [(path: String, isRegularFile: Bool)] {
        let files = FileManager.default
        return try files.subpathsOfDirectory(atPath: package.path(percentEncoded: false)).sorted().compactMap { path in
            // Finder leaves these in folders it has shown.
            guard (path as NSString).lastPathComponent != ".DS_Store" else { return nil }
            let item = package.appending(path: path).path(percentEncoded: false)
            let type = try files.attributesOfItem(atPath: item)[.type] as? FileAttributeType
            return type == .typeDirectory ? nil : (path: path, isRegularFile: type == .typeRegular)
        }
    }

    private static func isStringsPath(_ path: String) -> Bool {
        let parts = path.split(separator: "/", omittingEmptySubsequences: false)
        return parts.count == 4 && parts[0] == "Contents" && parts[1] == "Resources"
            && parts[2].hasSuffix(".lproj") && parts[3] == "Recipe.strings"
    }

    /// Reads `Recipe.plist` or `Recipe.strings`; Foundation parses both as property lists.
    private static func dictionary(at url: URL) -> [String: Any]? {
        guard let data = try? Data(contentsOf: url) else { return nil }
        return try? PropertyListSerialization.propertyList(from: data, format: nil) as? [String: Any]
    }
}
