import SwiftUI

struct AddJournalEntryView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var dataManager: DataManager

    @State private var reference = ""
    @State private var verseText = ""
    @State private var notes = ""

    var body: some View {
        NavigationView {
            Form {
                Section("Reference") {
                    TextField("e.g., John 3:16", text: $reference)
                }

                Section("Verse Text") {
                    TextEditor(text: $verseText)
                        .frame(minHeight: 100)
                }

                Section("Your Reflection") {
                    TextEditor(text: $notes)
                        .frame(minHeight: 150)
                }
            }
            .navigationTitle("New Journal Entry")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        saveEntry()
                    }
                    .disabled(reference.isEmpty || notes.isEmpty)
                }
            }
        }
    }

    private func saveEntry() {
        let entry = JournalEntry(
            reference: reference,
            verseText: verseText,
            notes: notes,
            date: Date()
        )
        dataManager.journalEntries.append(entry)
        dismiss()
    }
}

#Preview {
    AddJournalEntryView()
        .environmentObject(DataManager())
}
