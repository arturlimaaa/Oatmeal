import Testing
import Foundation
@testable import OatmealAI

@Suite("LocalNLP Provider Tests")
struct LocalNLPProviderTests {
    let nlp = LocalNLPProvider()

    @Test("Extracts dates from text")
    func dateExtraction() {
        let text = "Let's meet on January 15, 2026 at 3pm to discuss the proposal."
        let dates = nlp.extractDates(from: text)
        #expect(!dates.isEmpty)
        let cal = Calendar.current
        if let first = dates.first {
            #expect(cal.component(.month, from: first.date) == 1)
            #expect(cal.component(.day, from: first.date) == 15)
        }
    }

    @Test("Extracts commitment phrases")
    func commitmentPhrases() {
        let text = "I will send the report by Friday. We should schedule a follow up meeting. Let's revisit the pricing next week."
        let phrases = nlp.extractCommitmentPhrases(from: text)
        #expect(phrases.count >= 2)
        let types = Set(phrases.map(\.type))
        #expect(types.contains("firstPerson") || types.contains("collective"))
    }

    @Test("Returns empty results for text without commitments")
    func noCommitments() {
        let text = "The weather was nice today. We had lunch at the new restaurant."
        let phrases = nlp.extractCommitmentPhrases(from: text)
        #expect(phrases.isEmpty)
    }

    @Test("NoteEnhancementV1 parses valid JSON response")
    func noteEnhancementParsing() throws {
        let prompt = NoteEnhancementV1()
        let response = """
        {
          "title": "Sprint Planning",
          "sections": [
            {"heading": "Goals", "content": "Ship v2 by end of month", "evidenceSegmentIndices": [0, 1]},
            {"heading": "Blockers", "content": "API dependency not ready"}
          ],
          "summary": "Team aligned on shipping v2 by month end. Main blocker is API dependency."
        }
        """
        let output = try prompt.parseResponse(response)
        #expect(output.title == "Sprint Planning")
        #expect(output.sections.count == 2)
        #expect(output.sections[0].heading == "Goals")
    }

    @Test("NoteEnhancementV1 extracts JSON from surrounding text")
    func noteEnhancementExtractsJSON() throws {
        let prompt = NoteEnhancementV1()
        let response = """
        Here is the structured note:
        {"title":"Quick sync","sections":[],"summary":"Brief sync with no action items."}
        Hope that helps!
        """
        let output = try prompt.parseResponse(response)
        #expect(output.title == "Quick sync")
    }

    @Test("NoteEnhancementV1 rejects invalid JSON")
    func noteEnhancementRejectsGarbage() {
        let prompt = NoteEnhancementV1()
        #expect(throws: (any Error).self) {
            try prompt.parseResponse("This is not JSON at all")
        }
    }
}
