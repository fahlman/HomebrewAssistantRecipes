import Foundation

/// The parts of `Recipe.plist` that later checks need, and a fault for every value
/// that breaks the format on its own, without looking at other files or recipes.
struct RecipeManifest {
    static let supportedSchemaVersion = 1

    let id: String?
    let summaryKey: String?
    let requiredRecipeIDs: [String]
    let recommendedRecipeIDs: [String]
    let faults: [RecipeFault]

    init(_ propertyList: [String: Any]) {
        var values = ManifestValues(propertyList)

        if let version = values.integer("schemaVersion"), version != Self.supportedSchemaVersion {
            values.faults.append(.unsupportedSchemaVersion(version))
        }

        id = values.text("id")
        if let id, !id.utf8.allSatisfy(Self.isAllowedInID) {
            values.faults.append(.unsupportedIDCharacters(id))
        }

        _ = values.text("name")
        summaryKey = values.text("summaryKey")
        requiredRecipeIDs = values.texts("requiredRecipeIDs") ?? []
        recommendedRecipeIDs = values.texts("recommendedRecipeIDs") ?? []

        if let download = values.dictionary("download") {
            values.faults += Self.faults(inDownload: download)
        }
        faults = values.faults
    }

    private static func faults(inDownload download: [String: Any]) -> [RecipeFault] {
        var values = ManifestValues(download, path: "download.")

        let baseURL = values.text("baseURL")
        let baseURLIsUsable = baseURL.map(isUsableBaseURL) ?? false
        if let baseURL, !baseURLIsUsable {
            values.faults.append(.baseURLNotUsable(baseURL))
        }

        let filename = values.text("filename")
        let filenameIsZIP = filename.map(isZIPFilename) ?? false
        if let filename, !filenameIsZIP {
            values.faults.append(.filenameNotAZIP(filename))
        }

        // The app appends one to the other, so each can look right and still not name a file.
        if let baseURL, let filename, baseURLIsUsable, filenameIsZIP,
           !isAddress(baseURL + filename, ofFileNamed: filename) {
            values.faults.append(.downloadURLNotUsable(baseURL + filename))
        }

        if let checksum = values.text("checksumSHA256"), !isSHA256(checksum) {
            values.faults.append(.checksumNotSHA256(checksum))
        }
        return values.faults
    }

    private static func isAllowedInID(_ byte: UInt8) -> Bool {
        switch byte {
        case UInt8(ascii: "a")...UInt8(ascii: "z"), UInt8(ascii: "0")...UInt8(ascii: "9"), UInt8(ascii: "-"):
            true
        default:
            false
        }
    }

    private static func isUsableBaseURL(_ text: String) -> Bool {
        guard let url = URLComponents(string: text, encodingInvalidCharacters: false) else { return false }
        return url.scheme?.lowercased() == "https"
            && url.host?.isEmpty == false
            && url.query == nil
            && text.hasSuffix("/")
    }

    private static func isZIPFilename(_ text: String) -> Bool {
        // A percent-encoded separator is still a path once the address is decoded.
        let decoded = text.removingPercentEncoding ?? text
        return !decoded.contains { $0 == "/" || $0 == "\\" }
            && text.lowercased().hasSuffix(".zip")
    }

    private static func isAddress(_ text: String, ofFileNamed filename: String) -> Bool {
        guard let url = URLComponents(string: text, encodingInvalidCharacters: false) else { return false }
        return url.percentEncodedPath.hasSuffix("/" + filename)
    }

    private static func isSHA256(_ text: String) -> Bool {
        text.utf8.count == 64 && text.utf8.allSatisfy { byte in
            switch byte {
            case UInt8(ascii: "0")...UInt8(ascii: "9"), UInt8(ascii: "a")...UInt8(ascii: "f"): true
            default: false
            }
        }
    }
}

/// Reads typed values from a property list, recording a fault for each that is
/// missing, empty, or another type, so one mistake doesn't hide the next.
private struct ManifestValues {
    private let values: [String: Any]
    private let path: String
    var faults: [RecipeFault] = []

    init(_ values: [String: Any], path: String = "") {
        self.values = values
        self.path = path
    }

    mutating func text(_ key: String) -> String? {
        guard let text = value(key, as: String.self, expected: "text") else { return nil }
        guard !text.allSatisfy(\.isWhitespace) else {
            faults.append(.empty(key: path + key))
            return nil
        }
        return text
    }

    mutating func texts(_ key: String) -> [String]? {
        value(key, as: [String].self, expected: "a list of text values")
    }

    mutating func dictionary(_ key: String) -> [String: Any]? {
        value(key, as: [String: Any].self, expected: "a dictionary")
    }

    mutating func integer(_ key: String) -> Int? {
        // Foundation would also turn <true/> and <real>1.0</real> into an Int.
        guard let number = value(key, as: NSNumber.self, expected: "a whole number") else { return nil }
        guard CFGetTypeID(number) == CFNumberGetTypeID(), !CFNumberIsFloatType(number as CFNumber) else {
            faults.append(.missingOrWrongType(key: path + key, expected: "a whole number"))
            return nil
        }
        return number.intValue
    }

    private mutating func value<Value>(_ key: String, as type: Value.Type, expected: String) -> Value? {
        guard let value = values[key] as? Value else {
            faults.append(.missingOrWrongType(key: path + key, expected: expected))
            return nil
        }
        return value
    }
}
