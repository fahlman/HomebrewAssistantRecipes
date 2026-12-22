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

        let isFolder = try Self.reading(name) {
            try url.resourceValues(forKeys: [.isDirectoryKey]).isDirectory == true
        }
        guard isFolder, url.pathExtension == "hbarecipe" else {
            self.manifest = nil
            self.faults = [.notARecipePackage]
            return
        }

        var faults: [RecipeFault] = []
        // Compared by exact path: this Mac's file system would open "recipe.plist" too,
        // but a case-sensitive one, or GitHub, would not.
        var recipeFiles: Set<String> = []
        let items = try Self.reading(name) { try Self.items(in: url) }
        for item in items {
            if item.isRegularFile, item.path == Self.manifestPath || Self.isStringsPath(item.path) {
                recipeFiles.insert(item.path)
            } else {
                faults.append(.unexpectedFile(item.path))
            }
        }

        var manifest: RecipeManifest?
        if !recipeFiles.contains(Self.manifestPath) {
            faults.append(.missingFile(Self.manifestPath))
        } else if let values = try Self.dictionary(at: Self.manifestPath, in: url) {
            let readManifest = RecipeManifest(values)
            faults += readManifest.faults
            manifest = readManifest
        } else {
            faults.append(.malformedFile(Self.manifestPath))
        }

        for path in recipeFiles.filter(Self.isStringsPath).sorted() {
            guard let strings = try Self.dictionary(at: path, in: url) else {
                faults.append(.malformedFile(path))
                continue
            }
            for key in strings.keys.sorted() where !(strings[key] is String) {
                faults.append(.valueNotText(path: path, key: key))
            }
            if path == Self.englishStringsPath, let key = manifest?.summaryKey, Self.isMissingOrBlank(strings[key]) {
                faults.append(.noEnglishText(key: key))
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
            let item = package.appending(path: path)
            guard try !isFinderFile(item) else { return nil }
            let type = try files.attributesOfItem(atPath: item.path(percentEncoded: false))[.type] as? FileAttributeType
            return type == .typeDirectory ? nil : (path: path, isRegularFile: type == .typeRegular)
        }
    }

    /// The file Finder leaves in folders it has shown, which is not part of a recipe.
    /// A folder or a link with the same name is something else, so it is not ignored.
    static func isFinderFile(_ url: URL) throws -> Bool {
        guard url.lastPathComponent == ".DS_Store" else { return false }
        return try url.resourceValues(forKeys: [.isRegularFileKey]).isRegularFile == true
    }

    private static func isStringsPath(_ path: String) -> Bool {
        let parts = path.split(separator: "/", omittingEmptySubsequences: false)
        return parts.count == 4 && parts[0] == "Contents" && parts[1] == "Resources"
            && parts[2].hasSuffix(".lproj") && parts[2] != ".lproj" && parts[3] == "Recipe.strings"
    }

    /// A value of another type is a fault of its own, so it isn't reported as missing too.
    private static func isMissingOrBlank(_ value: Any?) -> Bool {
        guard let value else { return true }
        return (value as? String)?.allSatisfy(\.isWhitespace) ?? false
    }

    /// The contents of `Recipe.plist` or a `Recipe.strings`, or nil when they are malformed.
    /// Foundation parses both as property lists.
    private static func dictionary(at path: String, in package: URL) throws -> [String: Any]? {
        let data = try reading("\(package.lastPathComponent)/\(path)") {
            try Data(contentsOf: package.appending(path: path))
        }
        return try? PropertyListSerialization.propertyList(from: data, format: nil) as? [String: Any]
    }

    /// Says what couldn't be read; Foundation's message names only the last part of a path.
    private static func reading<Value>(_ path: String, _ read: () throws -> Value) throws -> Value {
        do {
            return try read()
        } catch {
            throw RecipeCatalog.ReadError.unreadable(path: path, reason: error.localizedDescription)
        }
    }
}
