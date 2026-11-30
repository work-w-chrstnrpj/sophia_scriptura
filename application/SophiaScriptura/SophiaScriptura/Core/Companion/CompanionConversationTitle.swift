import Foundation

enum CompanionConversationTitle {
    static let untitled = "New conversation"
    private static let limit = 72
    private static let generatedLimit = 60

    /// Provisional title shown while the model-generated title is requested.
    static func fromQuestion(_ question: String) -> String {
        let title = question.split(whereSeparator: \.isWhitespace).joined(separator: " ")
        guard !title.isEmpty else { return untitled }
        guard title.count > limit else { return title }
        let clipped = title.prefix(limit - 1)
        let boundary = title.dropFirst(clipped.count).first
        if boundary != " ", let space = clipped.lastIndex(of: " "), space > clipped.startIndex {
            return String(clipped[..<space]) + "…"
        }
        return String(clipped) + "…"
    }

    /// Instruction for the one-off request that names a new conversation.
    static let generationInstruction = """
    You name Bible study conversations. Read the owner's opening question and reply with only \
    a short, descriptive title of 3 to 7 words in Title Case that captures its topic \
    (for example: "Grace in Romans 5" or "Meaning of the Mustard Seed"). \
    Do not answer the question. No quotation marks, no ending punctuation, no prefix, no explanation.
    """

    /// Cleans a model reply into a usable title, or returns nil when the reply is unusable.
    static func parseGenerated(_ reply: String) -> String? {
        guard var line = reply
            .components(separatedBy: .newlines)
            .map({ $0.trimmingCharacters(in: .whitespaces) })
            .first(where: { !$0.isEmpty }) else { return nil }
        for prefix in ["title:", "**title:**", "**title**:"] where line.lowercased().hasPrefix(prefix) {
            line = String(line.dropFirst(prefix.count))
        }
        line = line.trimmingCharacters(in: CharacterSet(charactersIn: " #*_`\"'“”‘’").union(.whitespaces))
        while let last = line.last, ".:;,!".contains(last) { line.removeLast() }
        line = line.split(whereSeparator: \.isWhitespace).joined(separator: " ")
        guard !line.isEmpty, line.count <= generatedLimit * 2 else { return nil }
        guard line.count > generatedLimit else { return line }
        let clipped = line.prefix(generatedLimit - 1)
        if let space = clipped.lastIndex(of: " "), space > clipped.startIndex {
            return String(clipped[..<space]) + "…"
        }
        return String(clipped) + "…"
    }
}
