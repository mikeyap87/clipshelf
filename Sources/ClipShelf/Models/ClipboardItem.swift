import Foundation

enum ClipboardKind: String, Codable, CaseIterable, Identifiable {
    case text
    case url
    case image
    case files

    var id: String { rawValue }

    var label: String {
        switch self {
        case .text: "Text"
        case .url: "Link"
        case .image: "Image"
        case .files: "Files"
        }
    }

    var systemImage: String {
        switch self {
        case .text: "doc.text"
        case .url: "link"
        case .image: "photo"
        case .files: "folder"
        }
    }
}

struct ClipboardItem: Identifiable, Codable, Equatable {
    var id: UUID
    var kind: ClipboardKind
    var title: String
    var preview: String
    var text: String?
    var imageFilename: String?
    var filePaths: [String]
    var copiedAt: Date
    var isPinned: Bool

    init(
        id: UUID = UUID(),
        kind: ClipboardKind,
        title: String,
        preview: String,
        text: String? = nil,
        imageFilename: String? = nil,
        filePaths: [String] = [],
        copiedAt: Date = Date(),
        isPinned: Bool = false
    ) {
        self.id = id
        self.kind = kind
        self.title = title
        self.preview = preview
        self.text = text
        self.imageFilename = imageFilename
        self.filePaths = filePaths
        self.copiedAt = copiedAt
        self.isPinned = isPinned
    }

    var fingerprint: String {
        switch kind {
        case .text, .url:
            return "\(kind.rawValue):\(text ?? preview)"
        case .image:
            return "image:\(imageFilename ?? preview)"
        case .files:
            return "files:\(filePaths.joined(separator: "|"))"
        }
    }
}
