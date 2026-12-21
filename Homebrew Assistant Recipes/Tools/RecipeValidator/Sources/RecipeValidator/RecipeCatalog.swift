import Foundation

/// Every recipe package in a `Recipes` folder, checked alone and against the others.
public struct RecipeCatalog {
    public struct Problem: Equatable, Sendable, CustomStringConvertible {
        public let package: String
        public let fault: RecipeFault

        public var description: String { "\(package): \(fault)" }
    }

    public enum ReadError: Error, Equatable {
        /// A wrong folder must not pass as a catalog without problems.
        case noRecipes
        /// Without the contents of a file, its recipe is neither valid nor invalid.
        case unreadable(path: String, reason: String)
    }

    public let recipeCount: Int
    public let problems: [Problem]

    public init(directory: URL) throws {
        let packages = try FileManager.default
            .contentsOfDirectory(at: directory, includingPropertiesForKeys: nil)
            .filter { $0.lastPathComponent != ".DS_Store" }
            .sorted { $0.lastPathComponent < $1.lastPathComponent }
            .map { try RecipePackage(at: $0) }

        recipeCount = packages.count { !$0.faults.contains(.notARecipePackage) }
        guard recipeCount > 0 else { throw ReadError.noRecipes }

        let ids = packages.compactMap(\.manifest?.id)
        let timesUsed = Dictionary(ids.map { ($0, 1) }, uniquingKeysWith: +)

        problems = packages.flatMap { package in
            (package.faults + Self.faults(of: package.manifest, timesUsed: timesUsed))
                .map { Problem(package: package.name, fault: $0) }
        }
    }

    /// The rules that need the other recipes.
    private static func faults(of manifest: RecipeManifest?, timesUsed: [String: Int]) -> [RecipeFault] {
        guard let manifest else { return [] }
        var faults: [RecipeFault] = []

        if let id = manifest.id, timesUsed[id, default: 0] > 1 {
            faults.append(.idAlreadyUsed(id))
        }

        for (key, related) in [
            ("requiredRecipeIDs", manifest.requiredRecipeIDs),
            ("recommendedRecipeIDs", manifest.recommendedRecipeIDs),
        ] {
            var distinct: Set<String> = []
            let repeated = Set(related.filter { !distinct.insert($0).inserted })
            faults += repeated.sorted().map { RecipeFault.relatedTwice(key: key, id: $0) }

            for id in distinct.sorted() {
                if id == manifest.id {
                    faults.append(.relatedToItself(key: key))
                } else if timesUsed[id] == nil {
                    faults.append(.relatedToUnknownRecipe(key: key, id: id))
                }
            }
        }

        let both = Set(manifest.requiredRecipeIDs).intersection(manifest.recommendedRecipeIDs)
        faults += both.sorted().map(RecipeFault.requiredAndRecommended)
        return faults
    }
}
