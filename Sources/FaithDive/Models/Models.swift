import Foundation

// MARK: - Verse Result
struct VerseResult: Identifiable {
    let id = UUID()
    let reference: String
    let text: String
    let translation: String
}

// MARK: - Journal Entry
struct JournalEntry: Identifiable, Codable {
    let id: UUID
    let reference: String
    let verseText: String
    let notes: String
    let date: Date

    init(id: UUID = UUID(), reference: String, verseText: String, notes: String, date: Date) {
        self.id = id
        self.reference = reference
        self.verseText = verseText
        self.notes = notes
        self.date = date
    }
}

// MARK: - Favorite
struct Favorite: Identifiable, Codable {
    let id: UUID
    let reference: String
    let text: String
    let translation: String
    let dateAdded: Date

    init(id: UUID = UUID(), reference: String, text: String, translation: String, dateAdded: Date = Date()) {
        self.id = id
        self.reference = reference
        self.text = text
        self.translation = translation
        self.dateAdded = dateAdded
    }
}
