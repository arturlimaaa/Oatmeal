import Foundation
import NaturalLanguage
import OatmealCore

public struct DateExtraction: Sendable {
    public let date: Date
    public let originalText: String
    public let range: NSRange
}

public struct NameExtraction: Sendable {
    public let name: String
    public let type: NameType

    public enum NameType: Sendable {
        case person
        case organization
    }
}

public struct CommitmentPhrase: Sendable {
    public let phrase: String
    public let sentence: String
    public let type: String
}

/// Always-available NLP fallback using Apple frameworks. No API key needed.
public final class LocalNLPProvider: @unchecked Sendable {
    public init() {}

    // MARK: - Date Extraction

    public func extractDates(from text: String) -> [DateExtraction] {
        var results: [DateExtraction] = []
        guard let detector = try? NSDataDetector(types: NSTextCheckingResult.CheckingType.date.rawValue) else {
            return results
        }
        let range = NSRange(text.startIndex..., in: text)

        detector.enumerateMatches(in: text, options: [], range: range) { match, _, _ in
            guard let match = match, let date = match.date else { return }
            if let matchRange = Range(match.range, in: text) {
                results.append(DateExtraction(
                    date: date,
                    originalText: String(text[matchRange]),
                    range: match.range
                ))
            }
        }
        return results
    }

    // MARK: - Name Extraction

    public func extractNames(from text: String) -> [NameExtraction] {
        var results: [NameExtraction] = []
        let tagger = NLTagger(tagSchemes: [.nameType])
        tagger.string = text

        tagger.enumerateTags(in: text.startIndex..<text.endIndex, unit: .word, scheme: .nameType) { tag, range in
            if let tag = tag {
                if tag == .personalName {
                    results.append(NameExtraction(name: String(text[range]), type: .person))
                } else if tag == .organizationName {
                    results.append(NameExtraction(name: String(text[range]), type: .organization))
                }
            }
            return true
        }
        return results
    }

    // MARK: - Commitment Phrase Extraction

    public func extractCommitmentPhrases(from text: String) -> [CommitmentPhrase] {
        let patterns: [(String, String)] = [
            ("I will", "firstPerson"),
            ("I'll", "firstPerson"),
            ("I'm going to", "firstPerson"),
            ("let me", "firstPerson"),
            ("we should", "collective"),
            ("we need to", "collective"),
            ("let's", "collective"),
            ("action item", "explicit"),
            ("follow up", "explicit"),
            ("by (Monday|Tuesday|Wednesday|Thursday|Friday|Saturday|Sunday|tomorrow|next week|end of)", "deadline"),
        ]

        var results: [CommitmentPhrase] = []

        for (pattern, type) in patterns {
            guard let regex = try? NSRegularExpression(pattern: pattern, options: [.caseInsensitive]) else {
                continue
            }
            let nsRange = NSRange(text.startIndex..., in: text)
            let matches = regex.matches(in: text, options: [], range: nsRange)

            for match in matches {
                guard let matchRange = Range(match.range, in: text) else { continue }

                // Extract the surrounding sentence
                let before = text[..<matchRange.lowerBound]
                let after = text[matchRange.upperBound...]
                let sentenceStart = before.lastIndex(of: ".").map(text.index(after:)) ?? text.startIndex
                let sentenceEnd = after.firstIndex(of: ".").map(text.index(after:)) ?? text.endIndex

                results.append(CommitmentPhrase(
                    phrase: String(text[matchRange]),
                    sentence: String(text[sentenceStart..<sentenceEnd]).trimmingCharacters(in: .whitespacesAndNewlines),
                    type: type
                ))
            }
        }
        return results
    }
}
