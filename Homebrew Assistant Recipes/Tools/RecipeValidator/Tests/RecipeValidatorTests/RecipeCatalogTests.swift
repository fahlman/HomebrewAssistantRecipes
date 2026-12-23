import Foundation
import RecipeValidator
import Testing

struct RecipeCatalogTests {
    private let catalog: TemporaryCatalog

    init() throws {
        catalog = try TemporaryCatalog()
    }

    private func faults() throws -> [RecipeFault] {
        try RecipeCatalog(directory: catalog.directory).problems.map(\.fault)
    }

    /// The faults of an otherwise valid recipe whose manifest has this change.
    private func faults(changing change: (inout [String: Any]) -> Void) throws -> [RecipeFault] {
        var manifest = TemporaryCatalog.manifest()
        change(&manifest)
        try catalog.add(manifest)
        return try faults()
    }

    private func faults(changingDownload key: String, to value: Any?) throws -> [RecipeFault] {
        try faults { manifest in
            var download = manifest["download"] as? [String: Any]
            download?[key] = value
            manifest["download"] = download
        }
    }

    /// What the check says it couldn't read, or nil when it could read everything.
    private func unreadablePath() throws -> String? {
        do {
            _ = try faults()
            return nil
        } catch RecipeCatalog.ReadError.unreadable(let path, _) {
            return path
        }
    }

    // MARK: Valid recipes

    @Test func acceptsValidRecipesThatReferToEachOther() throws {
        var installer = TemporaryCatalog.manifest(id: "installer")
        installer["recommendedRecipeIDs"] = ["launcher"]
        var launcher = TemporaryCatalog.manifest(id: "launcher")
        launcher["requiredRecipeIDs"] = ["installer"]
        try catalog.add(installer, as: "Installer.hbarecipe")
        try catalog.add(launcher, as: "Launcher.hbarecipe")

        let result = try RecipeCatalog(directory: catalog.directory)
        #expect(result.recipeCount == 2)
        #expect(result.problems == [])
    }

    @Test func acceptsOtherLanguagesAndFinderFiles() throws {
        try catalog.add(TemporaryCatalog.manifest())
        try catalog.write(
            "/* Résumé */\n\"recipe.example-app.summary\" = \"Installe l’app — déjà vérifiée.\";\n",
            to: "Example App.hbarecipe/Contents/Resources/fr.lproj/Recipe.strings")
        try catalog.write("", to: ".DS_Store")
        try catalog.write("", to: "Example App.hbarecipe/Contents/.DS_Store")
        #expect(try faults() == [])
    }

    @Test func acceptsAPartialTranslation() throws {
        try catalog.add(TemporaryCatalog.manifest())
        try catalog.write(
            "\"recipe.example-app.other\" = \"Autre texte.\";\n",
            to: "Example App.hbarecipe/Contents/Resources/fr.lproj/Recipe.strings")
        #expect(try faults() == [])
    }

    /// The reference says keys it doesn't define are ignored.
    @Test func acceptsUnfamiliarKeys() throws {
        #expect(try faults { $0["unfamiliar"] = "value" } == [])
        #expect(try faults(changingDownload: "unfamiliar", to: 1) == [])
    }

    @Test(arguments: ["EXAMPLE.ZIP", "example%20app.zip", "Example_v0.10.zip"])
    func acceptsFilename(_ filename: String) throws {
        #expect(try faults(changingDownload: "filename", to: filename) == [])
    }

    // MARK: Reading the catalog

    @Test func refusesAFolderWithoutRecipes() throws {
        #expect(throws: RecipeCatalog.ReadError.noRecipes) { try faults() }
        try catalog.write("Not a recipe", to: "Notes.txt")
        #expect(throws: RecipeCatalog.ReadError.noRecipes) { try faults() }
    }

    @Test func refusesAMissingFolder() {
        let missing = catalog.directory.appending(path: "Missing", directoryHint: .isDirectory)
        #expect(throws: (any Error).self) { try RecipeCatalog(directory: missing) }
    }

    @Test func namesThePackageWithTheProblem() throws {
        try catalog.add(TemporaryCatalog.manifest(id: "first"), as: "First.hbarecipe")
        var second = TemporaryCatalog.manifest(id: "second")
        second["schemaVersion"] = 2
        try catalog.add(second, as: "Second.hbarecipe")

        let problems = try RecipeCatalog(directory: catalog.directory).problems
        #expect(problems.map(\.package) == ["Second.hbarecipe"])
        #expect(problems.map(\.fault) == [.unsupportedSchemaVersion(2)])
    }

    @Test(arguments: ["Contents/Recipe.plist", "Contents/Resources/en.lproj/Recipe.strings"])
    func stopsAtAFileItCannotOpen(_ path: String) throws {
        try catalog.add(TemporaryCatalog.manifest())
        let file = "Example App.hbarecipe/\(path)"
        try catalog.setPermissions(0, of: file)
        #expect(try unreadablePath() == file)
    }

    @Test func stopsAtAFolderItCannotOpen() throws {
        try catalog.add(TemporaryCatalog.manifest())
        let folder = "Example App.hbarecipe/Contents/Resources"
        try catalog.setPermissions(0, of: folder)
        defer { try? catalog.setPermissions(0o700, of: folder) }
        #expect(try unreadablePath() == "Example App.hbarecipe")
    }

    // MARK: Package layout

    @Test func reportsStrayItemsBesideTheRecipes() throws {
        try catalog.add(TemporaryCatalog.manifest())
        try catalog.write("", to: "Other App/Contents/Recipe.plist")
        try catalog.write("", to: "Recipe.hbarecipe")
        #expect(try faults() == [.notARecipePackage, .notARecipePackage])
    }

    @Test func reportsMissingFiles() throws {
        try catalog.add(TemporaryCatalog.manifest())
        try catalog.remove("Example App.hbarecipe/Contents/Recipe.plist")
        try catalog.remove("Example App.hbarecipe/Contents/Resources")
        #expect(try faults() == [
            .missingFile("Contents/Recipe.plist"),
            .missingFile("Contents/Resources/en.lproj/Recipe.strings"),
        ])
    }

    @Test func reportsBundledFiles() throws {
        try catalog.add(TemporaryCatalog.manifest())
        try catalog.write("binary", to: "Example App.hbarecipe/Contents/Resources/boot.dol")
        #expect(try faults() == [.unexpectedFile("Contents/Resources/boot.dol")])
    }

    @Test func reportsAFileNameInTheWrongCase() throws {
        try catalog.add(TemporaryCatalog.manifest())
        // Rewritten instead of renamed, since only the case of the name changes.
        try catalog.remove("Example App.hbarecipe/Contents/Recipe.plist")
        try catalog.write("", to: "Example App.hbarecipe/Contents/recipe.plist")
        #expect(try faults() == [
            .unexpectedFile("Contents/recipe.plist"),
            .missingFile("Contents/Recipe.plist"),
        ])
    }

    @Test func reportsSymbolicLinksWithoutFollowingThem() throws {
        try catalog.add(TemporaryCatalog.manifest())
        let package = catalog.directory.appending(path: "Example App.hbarecipe")
        let outside = try TemporaryCatalog()
        try outside.write("outside", to: "Outside/file.txt")
        try FileManager.default.createSymbolicLink(
            at: package.appending(path: "Contents/Extras"),
            withDestinationURL: outside.directory.appending(path: "Outside"))
        try FileManager.default.createSymbolicLink(
            at: catalog.directory.appending(path: "Linked.hbarecipe"), withDestinationURL: package)
        #expect(try faults() == [.unexpectedFile("Contents/Extras"), .notARecipePackage])
    }

    @Test func reportsALinkInPlaceOfTheManifest() throws {
        try catalog.add(TemporaryCatalog.manifest())
        let manifest = catalog.directory.appending(path: "Example App.hbarecipe/Contents/Recipe.plist")
        let outside = try TemporaryCatalog()
        let target = outside.directory.appending(path: "Recipe.plist")
        try FileManager.default.moveItem(at: manifest, to: target)
        try FileManager.default.createSymbolicLink(at: manifest, withDestinationURL: target)
        #expect(try faults() == [
            .unexpectedFile("Contents/Recipe.plist"),
            .missingFile("Contents/Recipe.plist"),
        ])
    }

    @Test func reportsAFolderAndALinkNamedLikeTheFinderFile() throws {
        try catalog.add(TemporaryCatalog.manifest())
        try catalog.write("", to: ".DS_Store/file.txt")
        let outside = try TemporaryCatalog()
        try outside.write("outside", to: "file.txt")
        try FileManager.default.createSymbolicLink(
            at: catalog.directory.appending(path: "Example App.hbarecipe/Contents/.DS_Store"),
            withDestinationURL: outside.directory.appending(path: "file.txt"))
        #expect(try faults() == [.notARecipePackage, .unexpectedFile("Contents/.DS_Store")])
    }

    @Test func reportsMalformedFiles() throws {
        try catalog.add(TemporaryCatalog.manifest())
        try catalog.write("<plist><dict>", to: "Example App.hbarecipe/Contents/Recipe.plist")
        try catalog.write("\"key\" = \"no end", to: "Example App.hbarecipe/Contents/Resources/en.lproj/Recipe.strings")
        #expect(try faults() == [
            .malformedFile("Contents/Recipe.plist"),
            .malformedFile("Contents/Resources/en.lproj/Recipe.strings"),
        ])
    }

    /// Each is a valid property list, but not one that holds keys and values.
    @Test func reportsFilesWithoutKeys() throws {
        try catalog.add(TemporaryCatalog.manifest())
        let list = "<plist version=\"1.0\"><array/></plist>"
        try catalog.write(list, to: "Example App.hbarecipe/Contents/Recipe.plist")
        try catalog.write(list, to: "Example App.hbarecipe/Contents/Resources/en.lproj/Recipe.strings")
        #expect(try faults() == [
            .malformedFile("Contents/Recipe.plist"),
            .malformedFile("Contents/Resources/en.lproj/Recipe.strings"),
        ])
    }

    // MARK: English text

    /// USB Loader GX shipped with a strings file holding one empty line.
    @Test(arguments: [
        "\n",
        "\"recipe.other.summary\" = \"Another recipe.\";\n",
        "\"recipe.example-app.summary\" = \" \";\n",
        "\"recipe.example-app.summary\" = \"\\t\\n\";\n",
    ])
    func reportsAMissingEnglishSummary(_ strings: String) throws {
        try catalog.add(TemporaryCatalog.manifest())
        try catalog.write(strings, to: "Example App.hbarecipe/Contents/Resources/en.lproj/Recipe.strings")
        #expect(try faults() == [.noEnglishText(key: "recipe.example-app.summary")])
    }

    @Test func reportsALanguageFolderWithoutAName() throws {
        try catalog.add(TemporaryCatalog.manifest())
        let path = "Contents/Resources/.lproj/Recipe.strings"
        try catalog.write("\"recipe.example-app.summary\" = \"Text\";\n", to: "Example App.hbarecipe/\(path)")
        #expect(try faults() == [.unexpectedFile(path)])
    }

    @Test(arguments: ["en", "fr"])
    func reportsAValueThatIsNotText(_ language: String) throws {
        try catalog.add(TemporaryCatalog.manifest())
        let path = "Contents/Resources/\(language).lproj/Recipe.strings"
        try catalog.write(["recipe.example-app.summary": true], to: "Example App.hbarecipe/\(path)")
        #expect(try faults() == [.valueNotText(path: path, key: "recipe.example-app.summary")])
    }

    // MARK: Manifest values

    @Test(arguments: [
        "schemaVersion", "id", "name", "summaryKey", "requiredRecipeIDs", "recommendedRecipeIDs", "download",
    ])
    func reportsAMissingKey(_ key: String) throws {
        let found = try faults { $0[key] = nil }
        #expect(found.count == 1)
        #expect(found.contains { if case .missingOrWrongType(key, _) = $0 { true } else { false } })
    }

    @Test(arguments: ["baseURL", "filename", "checksumSHA256"])
    func reportsAMissingDownloadKey(_ key: String) throws {
        let found = try faults(changingDownload: key, to: nil)
        #expect(found.count == 1)
        #expect(found.contains { if case .missingOrWrongType("download.\(key)", _) = $0 { true } else { false } })
    }

    @Test func reportsASchemaVersionThatIsNotAWholeNumber() throws {
        let expected: [RecipeFault] = [.missingOrWrongType(key: "schemaVersion", expected: "a whole number")]
        #expect(try faults { $0["schemaVersion"] = true } == expected)
        #expect(try faults { $0["schemaVersion"] = 1.0 } == expected)
        #expect(try faults { $0["schemaVersion"] = "1" } == expected)
    }

    @Test(arguments: ["", "  ", "\t\n"])
    func reportsEmptyText(_ text: String) throws {
        #expect(try faults { $0["name"] = text } == [.empty(key: "name")])
    }

    @Test(arguments: ["Example", "example_app", "example app", "exämple", "example.app"])
    func reportsUnsupportedIDCharacters(_ id: String) throws {
        #expect(try faults { $0["id"] = id } == [.unsupportedIDCharacters(id)])
    }

    @Test(arguments: [
        "http://example.com/releases/",
        "https://example.com/releases",
        "https://example.com/get?file=/",
        "https:///releases/",
        "example.com/releases/",
        "https://example.com/my releases/",
        "https://example.com/#/",
        "https://example.com/releases/exampleapp.zip#/",
        "https://user@example.com/releases/",
        "https://user:password@example.com/releases/",
        "https://example.com/releases/../",
        "https://example.com/releases/./",
        "https://example.com/releases/%2E%2e/",
        "https://example.com/releases%2F..%2F/",
    ])
    func reportsAnUnusableBaseURL(_ url: String) throws {
        #expect(try faults(changingDownload: "baseURL", to: url) == [.baseURLNotUsable(url)])
    }

    @Test(arguments: ["https://example.com/", "https://example.com:8443/v1.0..2/", "https://example.com/my%20releases/"])
    func acceptsBaseURL(_ url: String) throws {
        #expect(try faults(changingDownload: "baseURL", to: url) == [])
    }

    @Test(arguments: ["exampleapp.7z", "exampleapp", "files/exampleapp.zip", "..\\exampleapp.zip", "..%2Fexampleapp.zip", "example%.zip"])
    func reportsAFilenameThatIsNotAZIPName(_ filename: String) throws {
        #expect(try faults(changingDownload: "filename", to: filename) == [.filenameNotAZIP(filename)])
    }

    /// Each part looks right on its own, but together they don't name the file.
    @Test func reportsADownloadAddressThatDoesNotNameTheFile() throws {
        #expect(try faults(changingDownload: "filename", to: "get?file=app.zip")
            == [.downloadURLNotUsable("https://example.com/releases/get?file=app.zip")])
        #expect(try faults(changingDownload: "filename", to: "example app.zip")
            == [.downloadURLNotUsable("https://example.com/releases/example app.zip")])
    }

    @Test(arguments: [
        String(repeating: "a", count: 63),
        String(repeating: "a", count: 65),
        String(repeating: "A", count: 64),
        String(repeating: "g", count: 64),
        "sha256:" + String(repeating: "a", count: 64),
    ])
    func reportsAnInvalidChecksum(_ checksum: String) throws {
        #expect(try faults(changingDownload: "checksumSHA256", to: checksum) == [.checksumNotSHA256(checksum)])
    }

    @Test func reportsEveryFaultInOneRecipe() throws {
        let found = try faults { manifest in
            manifest["name"] = nil
            manifest["id"] = "Example"
            manifest["download"] = "exampleapp.zip"
        }
        #expect(found.count == 3)
    }

    // MARK: Related recipes

    @Test func reportsAnIDUsedTwice() throws {
        try catalog.add(TemporaryCatalog.manifest(), as: "One.hbarecipe")
        try catalog.add(TemporaryCatalog.manifest(), as: "Two.hbarecipe")
        #expect(try faults() == [.idAlreadyUsed("example-app"), .idAlreadyUsed("example-app")])
    }

    @Test(arguments: ["requiredRecipeIDs", "recommendedRecipeIDs"])
    func reportsInvalidRelatedRecipes(_ key: String) throws {
        try catalog.add(TemporaryCatalog.manifest(id: "other"), as: "Other.hbarecipe")
        #expect(try faults { $0[key] = ["example-app"] } == [.relatedToItself(key: key)])
        #expect(try faults { $0[key] = ["unknown"] } == [.relatedToUnknownRecipe(key: key, id: "unknown")])
        #expect(try faults { $0[key] = ["other", "other", "other"] } == [.relatedTwice(key: key, id: "other")])
        #expect(try faults { $0[key] = ["other", 1] as [Any] }
            == [.missingOrWrongType(key: key, expected: "a list of text values")])
    }

    @Test func reportsARecipeThatIsBothRequiredAndRecommended() throws {
        try catalog.add(TemporaryCatalog.manifest(id: "other"), as: "Other.hbarecipe")
        let found = try faults { manifest in
            manifest["requiredRecipeIDs"] = ["other"]
            manifest["recommendedRecipeIDs"] = ["other"]
        }
        #expect(found == [.requiredAndRecommended("other")])
    }
}
