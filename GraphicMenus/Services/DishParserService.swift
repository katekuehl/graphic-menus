import Foundation

struct DishParserService {
    // Heuristics for identifying dish names on a menu:
    // 1. Line is followed immediately by a price line
    // 2. Line ends with an inline price
    // 3. Line is title-cased with 2+ words and a reasonable length
    // Section headers (APPETIZERS, etc.) are filtered by all-caps check.

    func extractDishes(from text: String) -> [String] {
        let lines = text
            .components(separatedBy: .newlines)
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }

        var dishes: [String] = []

        for (i, line) in lines.enumerated() {
            let next = i + 1 < lines.count ? lines[i + 1] : nil
            if looksLikeDishName(line, nextLine: next) {
                dishes.append(stripped(line))
            }
        }

        // Deduplicate while preserving order
        var seen = Set<String>()
        return dishes.filter { seen.insert($0).inserted }
    }

    // MARK: - Private

    private let priceRegex = try! NSRegularExpression(pattern: #"\$\s?\d+(\.\d{2})?"#)
    private let trailingPriceRegex = try! NSRegularExpression(pattern: #"\s*\$\s?\d+(\.\d{2})?\s*$"#)

    private func looksLikeDishName(_ line: String, nextLine: String?) -> Bool {
        let len = line.count
        guard len >= 3, len <= 70 else { return false }

        // Skip lines that are only a price
        let fullRange = NSRange(line.startIndex..., in: line)
        let priceOnlyPattern = try! NSRegularExpression(pattern: #"^\$?\s?\d+(\.\d{2})?$"#)
        if priceOnlyPattern.firstMatch(in: line, range: fullRange) != nil { return false }

        // Skip all-uppercase lines (section headers like "STARTERS")
        if line == line.uppercased() && line.filter(\.isLetter).count > 3 { return false }

        // Next line is a standalone price → this line is a dish name
        if let next = nextLine, isStandalonePrice(next) { return true }

        // This line ends with a price → dish name + inline price
        let lineRange = NSRange(line.startIndex..., in: line)
        if trailingPriceRegex.firstMatch(in: line, range: lineRange) != nil { return true }

        // Title-cased multi-word line (most menu items are written this way)
        if isTitleCased(line) { return true }

        return false
    }

    private func isStandalonePrice(_ line: String) -> Bool {
        let range = NSRange(line.startIndex..., in: line)
        let pattern = try! NSRegularExpression(pattern: #"^\$?\s?\d+(\.\d{2})?$"#)
        return pattern.firstMatch(in: line, range: range) != nil
    }

    private func isTitleCased(_ line: String) -> Bool {
        let words = line.components(separatedBy: .whitespaces).filter { !$0.isEmpty }
        guard words.count >= 2 else { return false }
        // Allow small connector words (and, with, of, etc.) to be lowercase
        let connectors: Set<String> = ["and", "with", "of", "the", "a", "an", "in", "on", "or"]
        return words.enumerated().allSatisfy { idx, word in
            guard let first = word.first else { return true }
            return connectors.contains(word.lowercased()) ? true : first.isUppercase
        }
    }

    private func stripped(_ line: String) -> String {
        let range = NSRange(line.startIndex..., in: line)
        let result = trailingPriceRegex.stringByReplacingMatches(in: line, range: range, withTemplate: "")
        return result.trimmingCharacters(in: .whitespaces)
    }
}
