import SwiftUI

struct SearchView: View {
    @State private var searchText = ""
    @State private var searchType: SearchType = .reference
    @State private var searchResults: [VerseResult] = []
    @State private var isSearching = false

    enum SearchType {
        case reference
        case keyword
    }

    var body: some View {
        NavigationView {
            VStack {
                // Search Type Picker
                Picker("Search Type", selection: $searchType) {
                    Text("Reference").tag(SearchType.reference)
                    Text("Keyword").tag(SearchType.keyword)
                }
                .pickerStyle(.segmented)
                .padding()

                // Search Bar
                HStack {
                    Image(systemName: "magnifyingglass")
                        .foregroundColor(.gray)

                    TextField(
                        searchType == .reference ? "e.g., John 3:16" : "e.g., love",
                        text: $searchText
                    )
                    .textFieldStyle(.roundedBorder)
                    .submitLabel(.search)
                    .onSubmit {
                        performSearch()
                    }

                    if !searchText.isEmpty {
                        Button(action: { searchText = "" }) {
                            Image(systemName: "xmark.circle.fill")
                                .foregroundColor(.gray)
                        }
                    }
                }
                .padding(.horizontal)

                // Search Results
                if isSearching {
                    ProgressView("Searching...")
                        .padding()
                } else if searchResults.isEmpty {
                    VStack(spacing: 20) {
                        Image(systemName: "book.closed")
                            .font(.system(size: 60))
                            .foregroundColor(.gray)
                        Text("Search for Bible verses")
                            .font(.headline)
                        Text(searchType == .reference ?
                             "Enter a verse reference like 'John 3:16'" :
                             "Enter keywords to search")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    .padding()
                    Spacer()
                } else {
                    List(searchResults) { result in
                        VerseResultRow(verse: result)
                    }
                }
            }
            .navigationTitle("Bible Search")
        }
    }

    private func performSearch() {
        isSearching = true
        // TODO: Implement API call
        // For now, mock data
        DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
            isSearching = false
            // searchResults = ... fetch from API
        }
    }
}

struct VerseResultRow: View {
    let verse: VerseResult
    @EnvironmentObject var dataManager: DataManager

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(verse.reference)
                .font(.headline)
                .foregroundColor(.brown)

            Text(verse.text)
                .font(.body)

            HStack {
                Button(action: { addToFavorites() }) {
                    Label("Favorite", systemImage: "star")
                }
                .buttonStyle(.bordered)

                Button(action: { addToJournal() }) {
                    Label("Journal", systemImage: "book")
                }
                .buttonStyle(.bordered)
            }
            .padding(.top, 4)
        }
        .padding(.vertical, 4)
    }

    private func addToFavorites() {
        // TODO: Implement
    }

    private func addToJournal() {
        // TODO: Implement
    }
}

#Preview {
    SearchView()
        .environmentObject(DataManager())
}
