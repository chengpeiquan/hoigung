import Foundation

enum Storage {
    static let directory: URL = {
        if let custom = ProcessInfo.processInfo.environment["HOIGUNG_DATA_DIR"]?
            .trimmingCharacters(in: .whitespacesAndNewlines),
            !custom.isEmpty
        {
            return URL(filePath: custom)
        }
        return URL.applicationSupportDirectory.appending(path: "Hoigung")
    }()
    static let cardsLocation = directory.appending(path: "cards.json")
    static let settingsLocation = directory.appending(path: "settings.json")

    static func load() throws -> AppData {
        let hasCards = FileManager.default.fileExists(atPath: cardsLocation.path)
        let hasSettings = FileManager.default.fileExists(atPath: settingsLocation.path)
        let cardData = hasCards
            ? try decode(CardData.self, from: cardsLocation, fileName: "cards.json")
            : CardData()
        let settings = hasSettings
            ? try decode(SettingsData.self, from: settingsLocation, fileName: "settings.json")
            : SettingsData()
        let data = AppData(cardData: cardData, settings: settings)
        if !hasCards { try saveCards(data.cardData) }
        if !hasSettings { try saveSettings(data.settingsData) }
        return data
    }

    static func save(_ data: AppData) throws {
        try saveCards(data.cardData)
        try saveSettings(data.settingsData)
    }

    static func saveCards(_ data: CardData) throws {
        try write(data, to: cardsLocation)
    }

    static func saveSettings(_ data: SettingsData) throws {
        try write(data, to: settingsLocation)
    }

    private static func decode<T: Decodable>(_ type: T.Type, from location: URL, fileName: String) throws -> T {
        do {
            return try JSONDecoder().decode(T.self, from: Data(contentsOf: location))
        } catch {
            throw StorageError.invalidFile(fileName)
        }
    }

    private static func write<T: Encodable>(_ value: T, to location: URL) throws {
        try FileManager.default.createDirectory(
            at: directory, withIntermediateDirectories: true, attributes: [.posixPermissions: 0o700])
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys, .withoutEscapingSlashes]
        try encoder.encode(value).write(to: location, options: .atomic)
    }
}

enum StorageError: LocalizedError {
    case invalidFile(String)

    var errorDescription: String? {
        switch self {
        case .invalidFile(let fileName):
            String(
                format: String(localized: "The Hoigung configuration file %@ is invalid. Keep a backup, fix it, or remove both configuration files, then reopen Hoigung."),
                fileName)
        }
    }
}
