import AppKit
import Foundation
import Vision

enum SmartTitleService {
    static func title(forText text: String, kind: ClipboardKind) -> String {
        let cleaned = text
            .components(separatedBy: .newlines)
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
            .joined(separator: " ")

        if kind == .url,
           let url = URL(string: text.trimmingCharacters(in: .whitespacesAndNewlines)),
           let host = url.host {
            let pathTitle = url.deletingPathExtension().lastPathComponent
                .replacingOccurrences(of: "-", with: " ")
                .replacingOccurrences(of: "_", with: " ")
                .trimmingCharacters(in: .whitespacesAndNewlines)
            if pathTitle.isEmpty || pathTitle == "/" {
                return host.replacingOccurrences(of: "www.", with: "")
            }
            return "\(host.replacingOccurrences(of: "www.", with: "")) - \(pathTitle.capitalized)"
        }

        let preferredLine = text
            .components(separatedBy: .newlines)
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .first { line in
                line.count >= 8 && line.count <= 80 && !line.hasPrefix("http")
            }

        if let preferredLine {
            return clippedTitle(preferredLine)
        }

        if let sentence = cleaned.components(separatedBy: CharacterSet(charactersIn: ".!?")).first,
           sentence.count >= 8 {
            return clippedTitle(sentence)
        }

        return kind == .url ? "Copied link" : "Copied text"
    }

    static func title(forFiles paths: [String]) -> String {
        guard let firstPath = paths.first else {
            return "Copied files"
        }
        let firstName = URL(fileURLWithPath: firstPath).deletingPathExtension().lastPathComponent
        if paths.count == 1 {
            return clippedTitle(firstName.isEmpty ? "Copied file" : firstName)
        }
        return "\(clippedTitle(firstName)) and \(paths.count - 1) more"
    }

    static func title(forImage image: NSImage) -> String {
        let sizeTitle = "\(Int(image.size.width)) x \(Int(image.size.height)) image"
        guard let cgImage = image.cgImageForAnalysis else {
            return sizeTitle
        }

        let request = VNRecognizeTextRequest()
        request.recognitionLevel = .fast
        request.usesLanguageCorrection = true

        let handler = VNImageRequestHandler(cgImage: cgImage)
        do {
            try handler.perform([request])
            let candidates = request.results?
                .compactMap { $0.topCandidates(1).first?.string.trimmingCharacters(in: .whitespacesAndNewlines) }
                .filter { $0.count >= 4 }
                .prefix(3) ?? []
            let joined = candidates.joined(separator: " ")
            if !joined.isEmpty {
                return clippedTitle("Image: \(joined)")
            }
        } catch {
            return sizeTitle
        }

        return sizeTitle
    }

    static func clippedTitle(_ value: String, limit: Int = 64) -> String {
        let cleaned = value
            .replacingOccurrences(of: "\\s+", with: " ", options: .regularExpression)
            .trimmingCharacters(in: .whitespacesAndNewlines)
        if cleaned.count <= limit {
            return cleaned.isEmpty ? "Untitled item" : cleaned
        }
        return String(cleaned.prefix(limit - 1)).trimmingCharacters(in: .whitespacesAndNewlines) + "..."
    }
}

private extension NSImage {
    var cgImageForAnalysis: CGImage? {
        var rect = NSRect(origin: .zero, size: size)
        return cgImage(forProposedRect: &rect, context: nil, hints: nil)
    }
}
