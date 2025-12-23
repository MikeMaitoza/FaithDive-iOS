import SwiftUI

struct FavoritesView: View {
    @EnvironmentObject var dataManager: DataManager

    var body: some View {
        NavigationView {
            List {
                ForEach(dataManager.favorites) { favorite in
                    FavoriteRow(favorite: favorite)
                }
                .onDelete(perform: deleteFavorites)
            }
            .navigationTitle("Favorites")
            .overlay {
                if dataManager.favorites.isEmpty {
                    EmptyFavoritesView()
                }
            }
        }
    }

    private func deleteFavorites(at offsets: IndexSet) {
        dataManager.favorites.remove(atOffsets: offsets)
    }
}

struct FavoriteRow: View {
    let favorite: Favorite

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(favorite.reference)
                .font(.headline)
                .foregroundColor(.brown)

            Text(favorite.text)
                .font(.body)

            Text(favorite.translation)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding(.vertical, 4)
    }
}

struct EmptyFavoritesView: View {
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "star")
                .font(.system(size: 60))
                .foregroundColor(.gray)
            Text("No Favorites")
                .font(.headline)
            Text("Tap the star button when searching to save your favorite verses")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding()
    }
}

#Preview {
    FavoritesView()
        .environmentObject(DataManager())
}
