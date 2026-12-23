import Foundation
import Testing

/// Runs the built command, because its exit code and printed results are what a
/// person or a script relies on.
struct ValidateRecipesTests {
    private struct Result {
        let exitCode: Int32
        let output: String
        let errors: String
    }

    private let catalog: TemporaryCatalog
    private let path: String

    init() throws {
        catalog = try TemporaryCatalog()
        path = catalog.directory.path(percentEncoded: false)
    }

    private func validateRecipes(_ arguments: String...) throws -> Result {
        let process = Process()
        // The package's products are built side by side: this test bundle and the command.
        process.executableURL = Bundle(for: TemporaryCatalog.self).bundleURL
            .deletingLastPathComponent().appending(path: "validate-recipes")
        process.arguments = arguments
        let output = Pipe()
        let errors = Pipe()
        process.standardOutput = output
        process.standardError = errors
        try process.run()
        // Read before waiting, so results that fill the pipe can't keep the command from
        // finishing. Errors can be read second because they are one short line.
        let outputData = try output.fileHandleForReading.readToEnd() ?? Data()
        let errorData = try errors.fileHandleForReading.readToEnd() ?? Data()
        process.waitUntilExit()
        // A crash also has a status number, which could match an exit code.
        #expect(process.terminationReason == .exit)
        return Result(
            exitCode: process.terminationStatus,
            output: String(decoding: outputData, as: UTF8.self),
            errors: String(decoding: errorData, as: UTF8.self))
    }

    @Test func succeedsWhenEveryRecipeIsValid() throws {
        try catalog.add(TemporaryCatalog.manifest())
        let result = try validateRecipes(path)
        #expect(result.exitCode == 0)
        #expect(result.output == "Recipes checked: 1. No problems found.\n")
        #expect(result.errors == "")
    }

    @Test func failsAndNamesTheRecipeThatBreaksARule() throws {
        var manifest = TemporaryCatalog.manifest()
        manifest["schemaVersion"] = 2
        try catalog.add(manifest)
        let result = try validateRecipes(path)
        #expect(result.exitCode == 1)
        #expect(result.output == """
            Example App.hbarecipe: schemaVersion 2 is not supported
            Recipes checked: 1. Problems found: 1.

            """)
        #expect(result.errors == "")
    }

    @Test func keepsEachProblemOnOneLine() throws {
        try catalog.add(TemporaryCatalog.manifest())
        try catalog.write("", to: "Example App.hbarecipe/first\nsecond\u{1B}\u{202E}third")
        let result = try validateRecipes(path)
        #expect(result.exitCode == 1)
        #expect(result.output == """
            Example App.hbarecipe: contains first\\u{A}second\\u{1B}\\u{202E}third, which is not part of a recipe package
            Recipes checked: 1. Problems found: 1.

            """)
    }

    @Test func stopsWithoutExactlyOneFolder() throws {
        let usage = "Usage: validate-recipes <path to the Recipes folder>\n"
        for result in [try validateRecipes(), try validateRecipes(path, path)] {
            #expect(result.exitCode == 2)
            #expect(result.output == "")
            #expect(result.errors == usage)
        }
    }

    @Test func stopsWhenThereAreNoRecipes() throws {
        let result = try validateRecipes(path)
        #expect(result.exitCode == 2)
        #expect(result.output == "")
        #expect(result.errors == "There are no recipes in \(path)\n")
    }

    @Test func stopsWhenTheFolderIsMissing() throws {
        let missing = catalog.directory.appending(path: "Missing").path(percentEncoded: false)
        let result = try validateRecipes(missing)
        #expect(result.exitCode == 2)
        #expect(result.output == "")
        #expect(result.errors.hasPrefix("Can't read \(missing): "))
    }

    /// One recipe that can't be read must not pass as valid, or hide behind the others.
    @Test func stopsAtAFileItCannotOpen() throws {
        try catalog.add(TemporaryCatalog.manifest())
        let file = "Example App.hbarecipe/Contents/Recipe.plist"
        try catalog.setPermissions(0, of: file)
        let result = try validateRecipes(path)
        #expect(result.exitCode == 2)
        #expect(result.output == "")
        #expect(result.errors.hasPrefix("Can't read \(file): "))
    }

    @Test func keepsAnErrorOnOneLine() throws {
        let package = "Two\nlines.hbarecipe"
        try catalog.add(TemporaryCatalog.manifest(), as: package)
        try catalog.setPermissions(0, of: "\(package)/Contents/Recipe.plist")
        let result = try validateRecipes(path)
        #expect(result.exitCode == 2)
        #expect(result.output == "")
        #expect(result.errors.hasPrefix("Can't read Two\\u{A}lines.hbarecipe/Contents/Recipe.plist: "))
        #expect(result.errors.count { $0.isNewline } == 1)
    }
}
