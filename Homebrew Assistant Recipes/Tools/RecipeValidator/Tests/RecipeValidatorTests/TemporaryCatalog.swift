import Foundation

/// A `Recipes` folder on disk that a test fills and that disappears with it.
final class TemporaryCatalog {
    let directory: URL

    init() throws {
        directory = FileManager.default.temporaryDirectory
            .appending(path: "RecipeValidatorTests-\(UUID().uuidString)", directoryHint: .isDirectory)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
    }

    deinit {
        try? FileManager.default.removeItem(at: directory)
    }

    /// A manifest that follows every rule. Tests change one value at a time.
    static func manifest(id: String = "example-app") -> [String: Any] {
        [
            "schemaVersion": 1,
            "id": id,
            "name": "Example App",
            "summaryKey": "recipe.\(id).summary",
            "requiredRecipeIDs": [String](),
            "recommendedRecipeIDs": [String](),
            "download": [
                "baseURL": "https://example.com/releases/",
                "filename": "exampleapp.zip",
                "checksumSHA256": String(repeating: "0123456789abcdef", count: 4),
            ],
        ]
    }

    /// Adds a package with this manifest and an English text for its `summaryKey`.
    func add(_ manifest: [String: Any], as package: String = "Example App.hbarecipe") throws {
        try write(manifest, to: "\(package)/Contents/Recipe.plist")
        let key = manifest["summaryKey"] as? String ?? "recipe.example-app.summary"
        try write("\"\(key)\" = \"Install Example App.\";\n", to: "\(package)/Contents/Resources/en.lproj/Recipe.strings")
    }

    func write(_ text: String, to path: String) throws {
        try write(Data(text.utf8), to: path)
    }

    func write(_ propertyList: [String: Any], to path: String) throws {
        try write(PropertyListSerialization.data(fromPropertyList: propertyList, format: .xml, options: 0), to: path)
    }

    func write(_ data: Data, to path: String) throws {
        let file = directory.appending(path: path)
        try FileManager.default.createDirectory(
            at: file.deletingLastPathComponent(), withIntermediateDirectories: true)
        try data.write(to: file)
    }

    func setPermissions(_ permissions: Int, of path: String) throws {
        let item = directory.appending(path: path).path(percentEncoded: false)
        try FileManager.default.setAttributes([.posixPermissions: permissions], ofItemAtPath: item)
    }

    func remove(_ path: String) throws {
        try FileManager.default.removeItem(at: directory.appending(path: path))
    }
}
