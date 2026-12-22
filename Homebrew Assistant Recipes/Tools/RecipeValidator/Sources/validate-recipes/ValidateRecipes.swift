import Foundation
import RecipeValidator

/// Checks every recipe in a `Recipes` folder. Exits with 0 when all are valid, 1 when
/// a recipe breaks a rule, and 2 when the check itself couldn't run.
@main
struct ValidateRecipes {
    static func main() {
        guard CommandLine.arguments.count == 2 else {
            stop("Usage: validate-recipes <path to the Recipes folder>")
        }
        let path = CommandLine.arguments[1]

        let catalog: RecipeCatalog
        do {
            catalog = try RecipeCatalog(directory: URL(filePath: path, directoryHint: .isDirectory))
        } catch RecipeCatalog.ReadError.noRecipes {
            stop("There are no recipes in \(path)")
        } catch RecipeCatalog.ReadError.unreadable(let item, let reason) {
            stop("Can't read \(item): \(reason)")
        } catch {
            stop("Can't read \(path): \(error.localizedDescription)")
        }

        for problem in catalog.problems {
            print(oneLine(problem.description))
        }
        guard catalog.problems.isEmpty else {
            print("Recipes checked: \(catalog.recipeCount). Problems found: \(catalog.problems.count).")
            exit(1)
        }
        print("Recipes checked: \(catalog.recipeCount). No problems found.")
    }

    private static func stop(_ message: String) -> Never {
        FileHandle.standardError.write(Data((oneLine(message) + "\n").utf8))
        exit(2)
    }

    /// Results repeat text from recipes and file names. Shows control, format, and line
    /// characters as codes, so each result stays on one line.
    private static func oneLine(_ text: String) -> String {
        text.unicodeScalars.map { scalar in
            switch scalar.properties.generalCategory {
            case .control, .format, .lineSeparator, .paragraphSeparator:
                "\\u{\(String(scalar.value, radix: 16, uppercase: true))}"
            default:
                String(scalar)
            }
        }.joined()
    }
}
