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
        let folder = baseURL.flatMap(folderPath(ofBaseURL:))
        if let baseURL, folder == nil {
            values.faults.append(.baseURLNotUsable(baseURL))
        }

        let filename = values.text("filename")
        let filenameIsZIP = filename.map(isZIPFilename) ?? false
        if let filename, !filenameIsZIP {
            values.faults.append(.filenameNotAZIP(filename))
        }

        // The app appends one to the other, so each can look right and still not name the file.
        if let baseURL, let folder, let filename, filenameIsZIP {
            let address = baseURL + filename
            let path = URLComponents(string: address, encodingInvalidCharacters: false)?.percentEncodedPath
            if path != folder + filename {
                values.faults.append(.downloadURLNotUsable(address))
            }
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

    /// The path in a `baseURL`, or nil when it isn't the HTTPS address of a folder.
    private static func folderPath(ofBaseURL text: String) -> String? {
        guard let url = URLComponents(string: text, encodingInvalidCharacters: false),
              url.scheme?.lowercased() == "https", url.host?.isEmpty == false,
              url.user == nil, url.password == nil, url.query == nil, url.fragment == nil,
              url.percentEncodedPath.hasSuffix("/"), namesOneFolder(url.percentEncodedPath)
        else { return nil }
        return url.percentEncodedPath
    }

    /// False when a part of the path is `.` or `..`, because the path must name its folder directly.
    private static func namesOneFolder(_ path: String) -> Bool {
        guard let path = path.removingPercentEncoding else { return false }
        return !path.split { $0 == "/" || $0 == "\\" }.contains { $0 == "." || $0 == ".." }
    }

    /// Decoded before the check for a path, because that is the name the file has.
    private static func isZIPFilename(_ text: String) -> Bool {
        guard let name = text.removingPercentEncoding else { return false }
        return text.lowercased().hasSuffix(".zip") && name.unicodeScalars.allSatisfy {
            $0 != "/" && $0 != "\\" && $0.properties.generalCategory != .control
        }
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
