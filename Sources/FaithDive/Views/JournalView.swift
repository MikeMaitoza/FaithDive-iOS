import SwiftUI

struct JournalView: View {
    @EnvironmentObject var dataManager: DataManager
    @State private var showingAddEntry = false

    var body: some View {
        NavigationView {
            List {
                ForEach(dataManager.journalEntries) { entry in
                    NavigationLink(destination: JournalDetailView(entry: entry)) {
                        JournalEntryRow(entry: entry)
                    }
                }
                .onDelete(perform: deleteEntries)
            }
            .navigationTitle("Journal")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showingAddEntry = true }) {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingAddEntry) {
                AddJournalEntryView()
            }
            .overlay {
                if dataManager.journalEntries.isEmpty {
                    EmptyJournalView()
                }
            }
        }
    }

    private func deleteEntries(at offsets: IndexSet) {
        dataManager.journalEntries.remove(atOffsets: offsets)
    }
}

struct JournalEntryRow: View {
    let entry: JournalEntry

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(entry.reference)
                    .font(.headline)
                    .foregroundColor(.brown)
                Spacer()
                Text(entry.date, style: .date)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            Text(entry.notes)
                .font(.subheadline)
                .lineLimit(2)
                .foregroundColor(.secondary)
        }
        .padding(.vertical, 4)
    }
}

struct EmptyJournalView: View {
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "book.closed")
                .font(.system(size: 60))
                .foregroundColor(.gray)
            Text("No Journal Entries")
                .font(.headline)
            Text("Start your spiritual journey by adding your first entry")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding()
    }
}

#Preview {
    JournalView()
        .environmentObject(DataManager())
}
