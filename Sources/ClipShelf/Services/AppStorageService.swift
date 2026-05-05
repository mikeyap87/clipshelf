import AppKit
import Foundation

final class AppStorageService {
    let baseURL: URL
    let imagesURL: URL

    private let clipboardURL: URL
    private let snippetsURL: URL
    private let settingsURL: URL

    init(fileManager: FileManager = .default) {
        let supportURL = fileManager.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
        baseURL = supportURL.appendingPathComponent("ClipShelf", isDirectory: true)
        imagesURL = baseURL.appendingPathComponent("Images", isDirectory: true)
        clipboardURL = baseURL.appendingPathComponent("clipboard-history.json")
        snippetsURL = baseURL.appendingPathComponent("snippets.json")
        settingsURL = baseURL.appendingPathComponent("settings.json")

        try? fileManager.createDirectory(at: imagesURL, withIntermediateDirectories: true)
    }

    func loadClipboardItems() -> [ClipboardItem] {
        load([ClipboardItem].self, from: clipboardURL) ?? []
    }

    func saveClipboardItems(_ items: [ClipboardItem]) {
        save(items, to: clipboardURL)
    }

    func loadSnippets() -> [Snippet] {
        load([Snippet].self, from: snippetsURL) ?? []
    }

    func saveSnippets(_ snippets: [Snippet]) {
        save(snippets, to: snippetsURL)
    }

    func loadSettings() -> AppSettings {
        load(AppSettings.self, from: settingsURL) ?? AppSettings()
    }

    func saveSettings(_ settings: AppSettings) {
        save(settings, to: settingsURL)
    }

    func imageURL(for filename: String) -> URL {
        imagesURL.appendingPathComponent(filename)
    }

    func saveImage(_ image: NSImage) -> String? {
        guard
            let tiff = image.tiffRepresentation,
            let bitmap = NSBitmapImageRep(data: tiff),
            let png = bitmap.representation(using: .png, properties: [:])
        else {
            return nil
        }

        let filename = "\(UUID().uuidString).png"
        let targetURL = imageURL(for: filename)
        do {
            try png.write(to: targetURL, options: [.atomic])
            return filename
        } catch {
            return nil
        }
    }

    private func load<T: Decodable>(_ type: T.Type, from url: URL) -> T? {
        guard let data = try? Data(contentsOf: url) else {
            return nil
        }
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return try? decoder.decode(type, from: data)
    }

    private func save<T: Encodable>(_ value: T, to url: URL) {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        encoder.dateEncodingStrategy = .iso8601
        guard let data = try? encoder.encode(value) else {
            return
        }
        try? data.write(to: url, options: [.atomic])
    }
}
