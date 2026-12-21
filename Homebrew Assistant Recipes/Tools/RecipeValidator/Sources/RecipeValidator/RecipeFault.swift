/// One way a recipe package breaks the rules in Documents/RecipeFormatReference.md,
/// which owns them. A rule that changes there changes here in the same pull request.
public enum RecipeFault: Equatable, Sendable {
    // Package layout
    case notARecipePackage
    case missingFile(String)
    case unexpectedFile(String)
    case unreadableFile(String)

    // Manifest values
    case missingOrWrongType(key: String, expected: String)
    case empty(key: String)
    case unsupportedSchemaVersion(Int)
    case unsupportedIDCharacters(String)
    case baseURLNotUsable(String)
    case filenameNotAZIP(String)
    case downloadURLNotUsable(String)
    case checksumNotSHA256(String)

    // Text
    case noEnglishText(key: String)

    // Other recipes
    case idAlreadyUsed(String)
    case relatedToItself(key: String)
    case relatedTwice(key: String, id: String)
    case relatedToUnknownRecipe(key: String, id: String)
    case requiredAndRecommended(String)
}

extension RecipeFault: CustomStringConvertible {
    public var description: String {
        switch self {
        case .notARecipePackage:
            "is not a .hbarecipe folder"
        case .missingFile(let path):
            "has no \(path)"
        case .unexpectedFile(let path):
            "contains \(path), which is not part of a recipe package"
        case .unreadableFile(let path):
            "\(path) can't be read as a property list"
        case .missingOrWrongType(let key, let expected):
            "\(key) is missing or is not \(expected)"
        case .empty(let key):
            "\(key) is empty"
        case .unsupportedSchemaVersion(let version):
            "schemaVersion \(version) is not supported"
        case .unsupportedIDCharacters(let id):
            "id \"\(id)\" may contain only lowercase ASCII letters, numbers, and hyphens"
        case .baseURLNotUsable(let url):
            "download.baseURL \"\(url)\" must be an HTTPS address that ends with / and has no query string"
        case .filenameNotAZIP(let filename):
            "download.filename \"\(filename)\" must be the name of a .zip file, not a path"
        case .downloadURLNotUsable(let url):
            "download.baseURL and download.filename don't form a valid address for the file: \(url)"
        case .checksumNotSHA256(let checksum):
            "download.checksumSHA256 \"\(checksum)\" must be exactly 64 lowercase hexadecimal characters"
        case .noEnglishText(let key):
            "the English Recipe.strings has no text for \"\(key)\""
        case .idAlreadyUsed(let id):
            "id \"\(id)\" is also used by another recipe"
        case .relatedToItself(let key):
            "\(key) contains the recipe's own id"
        case .relatedTwice(let key, let id):
            "\(key) contains \"\(id)\" more than once"
        case .relatedToUnknownRecipe(let key, let id):
            "\(key) contains \"\(id)\", which is not a recipe in this catalog"
        case .requiredAndRecommended(let id):
            "\"\(id)\" is both required and recommended"
        }
    }
}
