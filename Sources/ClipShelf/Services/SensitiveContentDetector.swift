import Foundation

enum SensitiveContentDetector {
    static func looksSensitive(_ text: String) -> Bool {
        let compact = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard compact.count >= 8 else {
            return false
        }

        let patterns = [
            #"(?i)(api[_-]?key|secret|token|password|passwd|private[_-]?key)\s*[:=]"#,
            #"(?i)bearer\s+[a-z0-9._\-]{20,}"#,
            #"sk-[a-zA-Z0-9]{20,}"#,
            #"xox[baprs]-[a-zA-Z0-9\-]{20,}"#,
            #"\b(?:\d[ -]*?){13,19}\b"#
        ]

        return patterns.contains { pattern in
            compact.range(of: pattern, options: .regularExpression) != nil
        }
    }
}
