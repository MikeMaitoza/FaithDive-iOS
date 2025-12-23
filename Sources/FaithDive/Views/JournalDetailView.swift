import SwiftUI

struct JournalDetailView: View {
    let entry: JournalEntry

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // Reference Header
                Text(entry.reference)
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.brown)

                // Date
                Text(entry.date, style: .date)
                    .font(.subheadline)
                    .foregroundColor(.secondary)

                Divider()

                // Verse Text
                VStack(alignment: .leading, spacing: 8) {
                    Text("Scripture")
                        .font(.headline)

                    Text(entry.verseText)
                        .font(.body)
                        .padding()
                        .background(Color.gray.opacity(0.1))
                        .cornerRadius(8)
                }

                // Notes
                VStack(alignment: .leading, spacing: 8) {
                    Text("My Reflection")
                        .font(.headline)

                    Text(entry.notes)
                        .font(.body)
                }

                Spacer()
            }
            .padding()
        }
        .navigationTitle("Journal Entry")
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    NavigationView {
        JournalDetailView(
            entry: JournalEntry(
                reference: "John 3:16",
                verseText: "For God so loved the world...",
                notes: "This verse reminds me of God's incredible love for humanity.",
                date: Date()
            )
        )
    }
}
