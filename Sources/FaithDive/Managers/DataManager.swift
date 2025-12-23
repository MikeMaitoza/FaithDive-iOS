import Foundation
import SwiftUI

class DataManager: ObservableObject {
    @Published var journalEntries: [JournalEntry] = []
    @Published var favorites: [Favorite] = []

    private let journalEntriesKey = "journalEntries"
    private let favoritesKey = "favorites"

    init() {
        loadData()
    }

    // MARK: - Journal Methods
    func addJournalEntry(_ entry: JournalEntry) {
        journalEntries.append(entry)
        saveJournalEntries()
    }

    func deleteJournalEntry(_ entry: JournalEntry) {
        journalEntries.removeAll { $0.id == entry.id }
        saveJournalEntries()
    }

    // MARK: - Favorites Methods
    func addFavorite(_ favorite: Favorite) {
        favorites.append(favorite)
        saveFavorites()
    }

    func deleteFavorite(_ favorite: Favorite) {
        favorites.removeAll { $0.id == favorite.id }
        saveFavorites()
    }

    // MARK: - Persistence
    private func loadData() {
        loadJournalEntries()
        loadFavorites()
    }

    private func loadJournalEntries() {
        if let data = UserDefaults.standard.data(forKey: journalEntriesKey),
           let decoded = try? JSONDecoder().decode([JournalEntry].self, from: data) {
            journalEntries = decoded
        }
    }

    private func saveJournalEntries() {
        if let encoded = try? JSONEncoder().encode(journalEntries) {
            UserDefaults.standard.set(encoded, forKey: journalEntriesKey)
        }
    }

    private func loadFavorites() {
        if let data = UserDefaults.standard.data(forKey: favoritesKey),
           let decoded = try? JSONDecoder().decode([Favorite].self, from: data) {
            favorites = decoded
        }
    }

    private func saveFavorites() {
        if let encoded = try? JSONEncoder().encode(favorites) {
            UserDefaults.standard.set(encoded, forKey: favoritesKey)
        }
    }

    // MARK: - Export/Import
    func exportData() -> Data? {
        let exportData = ExportData(
            journalEntries: journalEntries,
            favorites: favorites
        )
        return try? JSONEncoder().encode(exportData)
    }

    func importData(_ data: Data) throws {
        let importedData = try JSONDecoder().decode(ExportData.self, from: data)
        journalEntries = importedData.journalEntries
        favorites = importedData.favorites
        saveJournalEntries()
        saveFavorites()
    }
}

// MARK: - Export Data Structure
struct ExportData: Codable {
    let journalEntries: [JournalEntry]
    let favorites: [Favorite]
}
