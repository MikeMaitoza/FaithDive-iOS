# FaithDive iOS - AI Assistant Context

This document provides comprehensive context for AI assistants working on the FaithDive iOS project.

## Project Overview

**FaithDive iOS** is a native iOS application for personal Bible study and journaling. It's the mobile companion to the FaithDive web app, providing an optimized native experience on iPhone and iPad.

### Core Features

1. **Bible Search**
   - Reference-based search (e.g., "John 3:16")
   - Keyword search across verses
   - Multiple Bible translations via API.Bible
   - Native iOS search experience

2. **Journaling System**
   - Create, read, update, delete (CRUD) journal entries
   - Link verses to personal reflections
   - Chronological organization
   - Native text editing

3. **Favorites**
   - Save favorite verses
   - Quick access to saved content
   - Swipe to delete
   - Native list management

4. **Settings**
   - Dark mode toggle
   - Font size adjustment
   - Translation preferences
   - Data export/import

### Project Goals

- **Native iOS Experience**: Leveraging SwiftUI for modern iOS design
- **Privacy First**: All user data stored locally on device
- **Offline Capable**: Core functionality works without internet
- **Simple & Beautiful**: Clean UI following iOS design guidelines
- **Performance**: Fast, responsive, 60fps animations

---

## Architecture Overview

### System Architecture

```
┌─────────────────────────────────────────────────┐
│                   iOS App (SwiftUI)             │
│  ┌──────────────────────────────────────────┐  │
│  │         App (FaithDiveApp.swift)         │  │
│  │  - Tab Navigation (ContentView)          │  │
│  │  - View Hierarchy                        │  │
│  │  - State Management (@StateObject)       │  │
│  │  - Environment Objects                   │  │
│  └──────────────────────────────────────────┘  │
│                                                 │
│  ┌──────────────────────────────────────────┐  │
│  │         Data Layer                       │  │
│  │  - DataManager (ObservableObject)        │  │
│  │  - UserDefaults Persistence              │  │
│  │  - Models (Codable)                      │  │
│  └──────────────────────────────────────────┘  │
└─────────────────────────────────────────────────┘
                      ↕ HTTP/HTTPS
┌─────────────────────────────────────────────────┐
│                Backend API                       │
│  - FaithDive Web Backend (Node.js/Express)      │
│  - API.Bible Integration                        │
│  - http://localhost:3000/api (development)      │
└─────────────────────────────────────────────────┘
```

### Project Structure

```
iOS/
├── Package.swift              # Swift Package Manager manifest
├── CLAUDE.md                  # This file
├── README.md                  # User-facing documentation
├── .gitignore                 # Git ignore rules
└── Sources/
    └── FaithDive/
        ├── FaithDiveApp.swift         # @main entry point
        ├── ContentView.swift          # Tab bar navigation
        │
        ├── Views/                     # SwiftUI Views
        │   ├── SearchView.swift       # Bible search UI
        │   ├── JournalView.swift      # Journal list
        │   ├── JournalDetailView.swift
        │   ├── AddJournalEntryView.swift
        │   ├── FavoritesView.swift
        │   └── SettingsView.swift
        │
        ├── Models/
        │   └── Models.swift           # Data models
        │       - VerseResult
        │       - JournalEntry (Codable)
        │       - Favorite (Codable)
        │
        └── Managers/
            └── DataManager.swift      # State & persistence
```

### Key Components

**1. FaithDiveApp.swift** - Application Entry Point
- `@main` attribute marks app entry
- Creates `DataManager` as `@StateObject`
- Injects into environment for all views

**2. ContentView.swift** - Navigation
- `TabView` with 4 tabs (Search, Journal, Favorites, Settings)
- Tab icons using SF Symbols
- State preservation

**3. Views/** - UI Layer
- SwiftUI views following declarative paradigm
- MVVM pattern with ViewModels where needed
- Native iOS components (List, NavigationView, Form)

**4. Models/** - Data Layer
- `Codable` structs for JSON persistence
- `Identifiable` for SwiftUI lists
- Value types (structs, not classes)

**5. DataManager** - State Management
- `ObservableObject` for reactive updates
- `@Published` properties trigger UI updates
- Handles persistence to UserDefaults

---

## Tech Stack

### iOS Framework

| Technology | Version | Purpose |
|------------|---------|---------|
| **Swift** | 6.2+ | Programming language |
| **SwiftUI** | iOS 16+ | UI framework |
| **Combine** | iOS 16+ | Reactive programming (optional) |
| **Foundation** | iOS 16+ | Core frameworks |

### Development Tools

| Tool | Purpose |
|------|---------|
| **Xcode** | 15.0+ IDE |
| **Swift Package Manager** | Dependency management |
| **Instruments** | Performance profiling |
| **SwiftLint** | Code linting (optional) |

### External Services

- **API.Bible** (scripture.api.bible)
  - Same backend as web version
  - Access via FaithDive backend API
  - 573+ Bible translations

---

## Development Guidelines

### Swift/SwiftUI Standards

#### 1. Naming Conventions

```swift
// Types: PascalCase
struct JournalEntry { }
class DataManager { }
enum SearchType { }

// Variables/Functions: camelCase
var searchText = ""
func performSearch() { }

// Constants: camelCase (not UPPER_CASE in Swift)
let apiBaseURL = "http://localhost:3000"

// SwiftUI Views: PascalCase
struct SearchView: View { }

// Private properties: prefix with underscore (optional)
private var _cachedResults: [VerseResult] = []
```

#### 2. SwiftUI Best Practices

```swift
// ✅ Good - Extracting subviews
struct ContentView: View {
    var body: some View {
        VStack {
            HeaderView()
            SearchBar()
            ResultsList()
        }
    }
}

// ❌ Bad - Everything in one view
struct ContentView: View {
    var body: some View {
        VStack {
            // 200 lines of UI code...
        }
    }
}

// ✅ Good - Using @EnvironmentObject
struct SearchView: View {
    @EnvironmentObject var dataManager: DataManager
}

// ❌ Bad - Passing through every view
struct SearchView: View {
    let dataManager: DataManager
}

// ✅ Good - Preview providers
#Preview {
    SearchView()
        .environmentObject(DataManager())
}
```

#### 3. State Management

```swift
// ✅ Good - Proper state ownership
struct ParentView: View {
    @StateObject private var manager = DataManager()  // Owner

    var body: some View {
        ChildView()
            .environmentObject(manager)
    }
}

struct ChildView: View {
    @EnvironmentObject var manager: DataManager  // Consumer
}

// ❌ Bad - Creating @StateObject in child
struct ChildView: View {
    @StateObject var manager = DataManager()  // Creates new instance!
}

// State types:
// @State - Local to view, value types
// @StateObject - Local to view, reference types (owner)
// @ObservedObject - Passed from parent (not owner)
// @EnvironmentObject - Dependency injection
// @Binding - Two-way connection to parent
```

#### 4. Error Handling

```swift
// ✅ Good - Swift error handling
func fetchVerse(_ reference: String) async throws -> VerseResult {
    guard let url = URL(string: apiURL) else {
        throw APIError.invalidURL
    }

    let (data, response) = try await URLSession.shared.data(from: url)

    guard let httpResponse = response as? HTTPURLResponse,
          httpResponse.statusCode == 200 else {
        throw APIError.serverError
    }

    return try JSONDecoder().decode(VerseResult.self, from: data)
}

// Usage with proper error handling
Task {
    do {
        let verse = try await fetchVerse("John 3:16")
        // Update UI
    } catch {
        // Show user-friendly error
        errorMessage = error.localizedDescription
    }
}
```

#### 5. Async/Await

```swift
// ✅ Good - Modern async/await
func searchVerses(_ query: String) async throws -> [VerseResult] {
    let url = URL(string: "\(apiBaseURL)/search?q=\(query)")!
    let (data, _) = try await URLSession.shared.data(from: url)
    return try JSONDecoder().decode([VerseResult].self, from: data)
}

// ❌ Bad - Old completion handlers (avoid in new code)
func searchVerses(_ query: String, completion: @escaping ([VerseResult]?) -> Void) {
    URLSession.shared.dataTask(with: url) { data, _, _ in
        // ...
    }.resume()
}
```

### Code Organization

#### File Structure

```swift
// One type per file (generally)
// File: JournalEntry.swift
struct JournalEntry: Identifiable, Codable {
    // Implementation
}

// Related types can share a file
// File: Models.swift
struct JournalEntry: Identifiable, Codable { }
struct Favorite: Identifiable, Codable { }
struct VerseResult: Identifiable { }
```

#### View Decomposition

```swift
// Break large views into smaller, reusable components
struct JournalView: View {
    var body: some View {
        List {
            ForEach(entries) { entry in
                JournalEntryRow(entry: entry)  // ✅ Extracted
            }
        }
    }
}

struct JournalEntryRow: View {  // Separate, reusable component
    let entry: JournalEntry

    var body: some View {
        // Row implementation
    }
}
```

---

## Design Guidelines

### SF Symbols for FaithDive

**SF Symbols** are Apple's icon system providing 5,000+ pre-designed symbols that work seamlessly with SwiftUI and automatically adapt to different sizes, weights, and colors.

#### Why SF Symbols?

- ✅ **Native iOS Design**: Matches Apple's design language
- ✅ **Automatic Scaling**: Adapts to Dynamic Type sizes
- ✅ **Color Adaptive**: Works in light/dark mode automatically
- ✅ **Weight Variations**: Ultralight to Black
- ✅ **Multicolor Support**: Full-color variants available
- ✅ **Free to Use**: Included with iOS SDK

#### FaithDive Icon Map

**Current Icons Used:**

| Feature | Symbol | Symbol Name | Usage |
|---------|--------|-------------|-------|
| **Search Tab** | 🔍 | `magnifyingglass` | Main search tab icon |
| **Journal Tab** | 📖 | `book` | Journal tab icon |
| **Favorites Tab** | ⭐ | `star` | Favorites tab icon |
| **Settings Tab** | ⚙️ | `gear` | Settings tab icon |
| **Add Journal** | ➕ | `plus` | Add new journal entry |
| **Add to Favorites** | ⭐ | `star` | Add verse to favorites button |
| **Add to Journal** | 📖 | `book` | Add verse to journal button |
| **Empty States** | 📕 | `book.closed` | Empty journal/favorites |
| **Search Input** | 🔍 | `magnifyingglass` | Search text field |
| **Clear Search** | ✖️ | `xmark.circle.fill` | Clear search button |

#### SF Symbols Best Practices

**1. Use Semantic Icons**
```swift
// ✅ Good - Clear meaning
Label("Search", systemImage: "magnifyingglass")
Label("Favorite", systemImage: "star")
Label("Settings", systemImage: "gear")

// ❌ Bad - Unclear or inconsistent
Label("Search", systemImage: "circle.hexagongrid")
Label("Settings", systemImage: "pencil")
```

**2. Consistent Weight**
```swift
// ✅ Good - Consistent weight throughout app
Image(systemName: "magnifyingglass")
    .font(.title2)  // Same size/weight

// ❌ Bad - Mixing weights randomly
Image(systemName: "magnifyingglass.heavy")
Image(systemName: "star.ultralight")
```

**3. Use Fill Variants for Selection**
```swift
// ✅ Good - Show selected state
.tabItem {
    Label("Favorites", systemImage: isSelected ? "star.fill" : "star")
}

// Common fill variants:
// star / star.fill
// heart / heart.fill
// bookmark / bookmark.fill
```

**4. Size with .font() Modifier**
```swift
// ✅ Good - Use font modifier for sizing
Image(systemName: "magnifyingglass")
    .font(.title)
    .font(.largeTitle)
    .font(.system(size: 24))

// ❌ Bad - Don't use frame for SF Symbols
Image(systemName: "star")
    .frame(width: 24, height: 24)  // Wrong approach
```

**5. Color with .foregroundColor()**
```swift
// ✅ Good - Semantic colors
Image(systemName: "star.fill")
    .foregroundColor(.yellow)
    .foregroundColor(.brown)  // FaithDive brand color

// Use semantic colors when possible
    .foregroundColor(.primary)
    .foregroundColor(.secondary)
```

#### Finding SF Symbols

**Method 1: SF Symbols App (Recommended)**
1. Download **SF Symbols** app from Apple Developer
2. Browse 5,000+ symbols
3. Copy symbol name directly
4. Preview in different sizes/weights

**Method 2: SwiftUI Preview**
```swift
#Preview {
    VStack(spacing: 20) {
        Image(systemName: "book")
        Image(systemName: "book.fill")
        Image(systemName: "book.closed")
        Image(systemName: "books.vertical")
    }
    .font(.largeTitle)
}
```

#### Recommended Symbols for Future Features

**Reading Plans:**
- `calendar` - Daily reading schedule
- `checkmark.circle` - Completed readings
- `list.bullet` - Reading list

**Verse Memorization:**
- `brain.head.profile` - Memorization mode
- `eye.slash` - Hide verse text
- `repeat` - Practice again

**Sharing:**
- `square.and.arrow.up` - Share sheet
- `doc.on.doc` - Copy to clipboard
- `photo` - Save as image

**Audio Bible:**
- `play.circle` - Play audio
- `pause.circle` - Pause audio
- `speaker.wave.2` - Volume/audio

**Notes & Highlighting:**
- `highlighter` - Highlight verses
- `note.text` - Add notes
- `tag` - Tags/categories

#### Creating Custom Tab Bar Icons

```swift
// Current tab bar implementation
TabView(selection: $selectedTab) {
    SearchView()
        .tabItem {
            Label("Search", systemImage: "magnifyinglgass")
        }
        .tag(0)

    JournalView()
        .tabItem {
            Label("Journal", systemImage: "book")
        }
        .tag(1)

    FavoritesView()
        .tabItem {
            Label("Favorites", systemImage: "star")
        }
        .tag(2)

    SettingsView()
        .tabItem {
            Label("Settings", systemImage: "gear")
        }
        .tag(3)
}
.accentColor(.brown)  // FaithDive brand color
```

#### SF Symbols Accessibility

**Always include labels:**
```swift
// ✅ Good - VoiceOver accessible
Button(action: addToFavorites) {
    Label("Add to Favorites", systemImage: "star")
}

// Or hide label but keep accessible
Button(action: addToFavorites) {
    Image(systemName: "star")
}
.accessibilityLabel("Add to Favorites")

// ❌ Bad - Not accessible
Button(action: addToFavorites) {
    Image(systemName: "star")
}
```

#### Symbol Variants (iOS 15+)

```swift
// Automatic rendering variants
Image(systemName: "star")
    .symbolRenderingMode(.monochrome)  // Single color
    .symbolRenderingMode(.multicolor)  // Full color
    .symbolRenderingMode(.hierarchical) // Tinted levels
    .symbolRenderingMode(.palette)     // Custom colors
```

#### Animation with SF Symbols

```swift
// Animate symbol changes
Image(systemName: isFavorite ? "star.fill" : "star")
    .foregroundColor(isFavorite ? .yellow : .gray)
    .animation(.easeInOut, value: isFavorite)

// Symbol effects (iOS 17+)
Image(systemName: "star.fill")
    .symbolEffect(.bounce, value: justFavorited)
    .symbolEffect(.pulse, value: isLoading)
```

#### FaithDive Brand Colors

When using colored symbols, use FaithDive's brand palette:

```swift
// Primary: Brown (traditional, warm)
.foregroundColor(.brown)
.accentColor(.brown)

// Secondary: Gold (for highlights)
Color(red: 0.83, green: 0.69, blue: 0.22)  // Gold #D4AF37

// Neutral: Use semantic colors
.foregroundColor(.primary)    // Adapts to light/dark
.foregroundColor(.secondary)  // Muted text
```

### SwiftUI Patterns

#### 1. MVVM (Model-View-ViewModel)

```swift
// Model
struct JournalEntry: Identifiable, Codable {
    let id: UUID
    let reference: String
    let notes: String
}

// ViewModel
class JournalViewModel: ObservableObject {
    @Published var entries: [JournalEntry] = []

    func addEntry(_ entry: JournalEntry) {
        entries.append(entry)
        save()
    }

    private func save() {
        // Persistence logic
    }
}

// View
struct JournalView: View {
    @StateObject private var viewModel = JournalViewModel()

    var body: some View {
        List(viewModel.entries) { entry in
            Text(entry.reference)
        }
    }
}
```

#### 2. Dependency Injection

```swift
// ✅ Good - Protocol-based
protocol DataStorage {
    func save(_ data: Data, forKey key: String)
    func load(forKey key: String) -> Data?
}

class DataManager: ObservableObject {
    private let storage: DataStorage

    init(storage: DataStorage = UserDefaultsStorage()) {
        self.storage = storage
    }
}

// Allows easy testing
class MockStorage: DataStorage {
    func save(_ data: Data, forKey key: String) { }
    func load(forKey key: String) -> Data? { nil }
}
```

### Testing Standards

#### 1. Unit Tests

```swift
import XCTest
@testable import FaithDive

final class DataManagerTests: XCTestCase {
    var sut: DataManager!  // System Under Test
    var mockStorage: MockStorage!

    override func setUp() {
        super.setUp()
        mockStorage = MockStorage()
        sut = DataManager(storage: mockStorage)
    }

    override func tearDown() {
        sut = nil
        mockStorage = nil
        super.tearDown()
    }

    func testAddJournalEntry() {
        // Given
        let entry = JournalEntry(reference: "John 3:16", notes: "Test")

        // When
        sut.addJournalEntry(entry)

        // Then
        XCTAssertEqual(sut.journalEntries.count, 1)
        XCTAssertEqual(sut.journalEntries.first?.reference, "John 3:16")
    }
}
```

#### 2. SwiftUI Preview Tests

```swift
// Use previews for visual testing
#Preview("Light Mode") {
    SearchView()
        .environmentObject(DataManager())
}

#Preview("Dark Mode") {
    SearchView()
        .environmentObject(DataManager())
        .preferredColorScheme(.dark)
}

#Preview("With Data") {
    let manager = DataManager()
    manager.journalEntries = [
        JournalEntry(reference: "John 3:16", notes: "Test")
    ]
    return JournalView()
        .environmentObject(manager)
}
```

---

## Implementation Notes

### Current Status

**✅ Completed**
- Project structure and file organization
- All SwiftUI views (Search, Journal, Favorites, Settings)
- Data models (JournalEntry, Favorite, VerseResult)
- DataManager with UserDefaults persistence
- Tab-based navigation
- Dark mode support
- Settings UI

**🚧 In Progress**
- None (clean slate for API integration)

**❌ Not Started**
- Bible API service integration
- Network layer with async/await
- API error handling
- Loading states
- Search functionality
- Offline caching
- CloudKit sync (optional)

### Next Implementation Priorities

#### 1. API Service Layer (High Priority)

Create `Services/BibleAPIService.swift`:

```swift
import Foundation

actor BibleAPIService {
    private let baseURL = "http://localhost:3000/api"
    private let session: URLSession

    init(session: URLSession = .shared) {
        self.session = session
    }

    func searchVerse(_ reference: String, bibleId: String = "KJV") async throws -> VerseResult {
        let url = URL(string: "\(baseURL)/bible/verse/\(reference)?bible_id=\(bibleId)")!
        let (data, _) = try await session.data(from: url)

        let response = try JSONDecoder().decode(VerseResponse.self, from: data)
        return VerseResult(
            reference: response.reference,
            text: response.text,
            translation: bibleId
        )
    }

    func searchKeyword(_ query: String, bibleId: String = "KJV") async throws -> [VerseResult] {
        // Implementation
    }
}

// Response models
private struct VerseResponse: Decodable {
    let reference: String
    let text: String
    let bibleId: String
}
```

#### 2. Integrate API into SearchView

Update `SearchView.swift`:

```swift
struct SearchView: View {
    @State private var searchText = ""
    @State private var results: [VerseResult] = []
    @State private var isLoading = false
    @State private var errorMessage: String?

    private let apiService = BibleAPIService()

    var body: some View {
        // ... UI code
    }

    private func performSearch() async {
        isLoading = true
        errorMessage = nil

        do {
            if searchType == .reference {
                let result = try await apiService.searchVerse(searchText)
                results = [result]
            } else {
                results = try await apiService.searchKeyword(searchText)
            }
        } catch {
            errorMessage = error.localizedDescription
        }

        isLoading = false
    }
}
```

#### 3. Add Loading & Error States

```swift
// In SearchView
if isLoading {
    ProgressView("Searching...")
} else if let error = errorMessage {
    ErrorView(message: error) {
        Task { await performSearch() }
    }
} else if results.isEmpty {
    EmptySearchView()
} else {
    List(results) { result in
        VerseResultRow(verse: result)
    }
}
```

### Key Design Decisions

#### 1. Why SwiftUI?

- Modern, declarative UI framework
- Better performance than UIKit for new apps
- Automatic dark mode support
- Preview canvas for rapid development
- Future-proof (Apple's recommended approach)

#### 2. Why UserDefaults?

- Simple key-value storage
- Perfect for small amounts of data
- Built-in iOS framework
- Easy JSON serialization with Codable
- No external dependencies

**When to switch to Core Data/SwiftData:**
- More than 1000 journal entries
- Complex relationships between data
- Need for advanced queries
- Performance issues with UserDefaults

#### 3. Why Swift Package Manager?

- Native to Swift/Xcode
- No third-party tools needed
- Simple manifest (Package.swift)
- Easy dependency management
- Works with Xcode out of the box

#### 4. Why Not Use Web Backend's Database?

- **Privacy**: User data stays on device
- **Offline**: Works without internet
- **Speed**: No network latency
- **Simplicity**: No authentication needed

For future multi-device sync, consider:
- CloudKit (Apple's solution)
- Firebase
- Custom backend with authentication

---

## Common Tasks

### Adding a New View

1. Create new Swift file: `File → New → File → Swift File`
2. Import SwiftUI and define view:
   ```swift
   import SwiftUI

   struct MyNewView: View {
       var body: some View {
           Text("Hello")
       }
   }

   #Preview {
       MyNewView()
   }
   ```
3. Add navigation from parent view

### Adding a New Model

1. Open `Models/Models.swift`
2. Add struct conforming to protocols:
   ```swift
   struct MyModel: Identifiable, Codable {
       let id: UUID
       let name: String
   }
   ```
3. Update DataManager if persistence needed

### Adding a New Dependency

Currently no external dependencies. To add one:

1. Open `Package.swift`
2. Add to `dependencies` array:
   ```swift
   dependencies: [
       .package(url: "https://github.com/...", from: "1.0.0")
   ],
   ```
3. Add to target dependencies:
   ```swift
   .executableTarget(
       name: "FaithDive",
       dependencies: ["PackageName"]
   )
   ```

### Debugging Tips

1. **Print Debugging**
   ```swift
   print("Debug: \(variable)")
   ```

2. **Breakpoints**
   - Click line number gutter in Xcode
   - Cmd+\ to toggle

3. **Preview Not Working**
   - Cmd+Opt+P to refresh
   - Clean build folder: Cmd+Shift+K

4. **Memory Leaks**
   - Use `[weak self]` in closures
   - Use `Instruments → Leaks`

---

## Integration with Web Version

### Shared Backend

Both iOS and web apps use the same backend:
- **Base URL**: `http://localhost:3000/api` (development)
- **Production**: TBD
- **Endpoints**: Same API contract

### API Compatibility

```
Web:      fetch('/api/bible/verse/John 3:16?bible_id=KJV')
iOS:      await apiService.searchVerse("John 3:16", bibleId: "KJV")

Both receive: { "reference": "John 3:16", "text": "...", "bibleId": "KJV" }
```

### Feature Parity

| Feature | Web | iOS | Notes |
|---------|-----|-----|-------|
| Bible Search | ✅ | 🚧 | iOS needs API integration |
| Journal | ✅ | ✅ | UI complete, needs testing |
| Favorites | ✅ | ✅ | UI complete, needs testing |
| Dark Mode | ✅ | ✅ | Native on iOS |
| Export/Import | ✅ | ✅ | Same JSON format |
| Offline | Partial | ✅ | iOS better offline support |

### Data Format Compatibility

Export from web, import to iOS (and vice versa):

```json
{
  "journalEntries": [
    {
      "id": "uuid",
      "reference": "John 3:16",
      "verseText": "For God so loved...",
      "notes": "Reflection...",
      "date": "2025-12-22T12:00:00Z"
    }
  ],
  "favorites": [
    {
      "id": "uuid",
      "reference": "Psalm 23:1",
      "text": "The Lord is my shepherd...",
      "translation": "KJV",
      "dateAdded": "2025-12-22T12:00:00Z"
    }
  ]
}
```

---

## Performance Guidelines

### SwiftUI Performance

1. **Avoid Expensive Computations in Body**
   ```swift
   // ❌ Bad - Runs every render
   var body: some View {
       let processedData = heavyComputation()
       List(processedData) { ... }
   }

   // ✅ Good - Cached
   @State private var processedData: [Item] = []

   var body: some View {
       List(processedData) { ... }
           .onAppear { processedData = heavyComputation() }
   }
   ```

2. **Use LazyVStack for Long Lists**
   ```swift
   // ❌ Bad - Renders all items
   ScrollView {
       VStack {
           ForEach(1000s of items) { ... }
       }
   }

   // ✅ Good - Lazy rendering
   ScrollView {
       LazyVStack {
           ForEach(1000s of items) { ... }
       }
   }
   ```

3. **Equatable for Complex Views**
   ```swift
   struct ExpensiveRow: View, Equatable {
       let item: Item

       static func == (lhs: Self, rhs: Self) -> Bool {
           lhs.item.id == rhs.item.id
       }

       var body: some View {
           // Complex UI
       }
   }
   ```

### Network Performance

1. **Cache API Responses**
   ```swift
   actor APICache {
       private var cache: [String: CachedResponse] = [:]

       func get(_ key: String) -> Data? {
           cache[key]?.data
       }

       func set(_ key: String, data: Data) {
           cache[key] = CachedResponse(data: data, timestamp: Date())
       }
   }
   ```

2. **Debounce Search Input**
   ```swift
   @State private var searchText = ""

   var body: some View {
       TextField("Search", text: $searchText)
           .onChange(of: searchText) { oldValue, newValue in
               searchDebouncer.schedule {
                   await performSearch()
               }
           }
   }
   ```

---

## Working with AI Assistants

### MANDATORY: Use Superpowers for Every Task

**CRITICAL REQUIREMENT**: When working with Claude Code on this project, you MUST utilize the superpowers plugin for ALL development tasks. This is not optional.

#### Required Workflows

1. **Code Review - ALWAYS**
   - Use `superpowers:requesting-code-review` after EVERY set of changes
   - Never skip code review, even for "simple" changes
   - Fix all Critical and Important issues before proceeding
   - Commit only after code review approval

2. **Debugging - ALWAYS**
   - Use `superpowers:systematic-debugging` for ANY bug or unexpected behavior
   - Follow the 4-phase process: Root Cause → Pattern Analysis → Hypothesis → Implementation
   - NEVER propose fixes without completing Phase 1 (Root Cause Investigation)
   - No guessing, no "quick fixes" - systematic approach only

3. **Planning - When Needed**
   - Use `superpowers:brainstorming` before implementing complex features
   - Use `superpowers:writing-plans` for multi-step implementations
   - Use `superpowers:executing-plans` to implement plans with review checkpoints

4. **Testing - ALWAYS**
   - Use `superpowers:test-driven-development` when implementing features
   - Write tests BEFORE implementation code
   - Use `superpowers:verification-before-completion` before claiming work is done

#### Skill Usage Pattern

**For EVERY task, follow this pattern:**

```
1. Receive task from user
2. Check if relevant superpowers skill exists
3. Use the Skill tool to invoke it
4. Follow the skill's instructions exactly
5. Complete the work
6. Use code-reviewer skill
7. Address code review feedback
8. Verify completion
9. Commit and push
```

**Example Task Flow:**

```
User: "Add verse sharing functionality"

1. Use superpowers:brainstorming
   - Explore requirements and design options
   - Get user approval on approach

2. Use superpowers:writing-plans (if complex)
   - Break down into steps
   - Document implementation approach

3. Use superpowers:test-driven-development
   - Write tests first
   - Implement to make tests pass

4. Use superpowers:requesting-code-review
   - Review the implementation
   - Address any issues found

5. Use superpowers:verification-before-completion
   - Build and run on simulator
   - Verify feature works
   - Confirm no regressions

6. Commit with descriptive message
7. Push to origin
```

#### Never Skip Superpowers

**Forbidden shortcuts:**
- ❌ "This is too simple for code review"
- ❌ "I'll just quickly fix this without debugging workflow"
- ❌ "No need for systematic approach on small changes"
- ❌ "Skip verification, it obviously works"

**Always remember:**
- ✅ Code review catches issues before they compound
- ✅ Systematic debugging is faster than random fixes
- ✅ Planning prevents wasted effort
- ✅ Verification prevents claiming broken features work

#### Available Superpowers Skills

- `superpowers:systematic-debugging` - Debug ANY issue systematically
- `superpowers:requesting-code-review` - Get code reviewed before merging
- `superpowers:test-driven-development` - Write tests first
- `superpowers:verification-before-completion` - Verify before claiming done
- `superpowers:brainstorming` - Refine ideas before coding
- `superpowers:writing-plans` - Create detailed implementation plans
- `superpowers:executing-plans` - Execute plans with review checkpoints
- `superpowers:using-git-worktrees` - Use git worktrees for isolation
- `superpowers:finishing-a-development-branch` - Complete and merge work

### Context to Provide

When asking for help, include:
- Which file you're working on
- Relevant code snippets
- Error messages (full text)
- What you've already tried
- Xcode version

### Best Practices

1. **Read Before Modifying**
   - Always read existing code first
   - Understand current patterns
   - Match existing code style

2. **Test Changes**
   - Build after modifications (Cmd+B)
   - Run on simulator (Cmd+R)
   - Test on different devices/orientations
   - Check dark mode
   - **CRITICAL**: Use `superpowers:verification-before-completion` before claiming work is done

3. **SwiftUI Previews**
   - Update previews when changing views
   - Test multiple states in previews
   - Use preview variants

4. **Follow iOS Guidelines**
   - Use SF Symbols for icons
   - Follow HIG (Human Interface Guidelines)
   - Native iOS patterns
   - Accessibility support

### Common Requests

- **Add new view**: "Create a SwiftUI view for X" → Use brainstorming first
- **API integration**: "Add API call to fetch verses" → Use TDD + code review
- **Fix layout**: "Fix this view's layout on iPad" → Use debugging workflow
- **Add feature**: "Implement verse sharing" → Use brainstorming → planning → TDD → review

---

## Current Limitations & TODOs

### High Priority

1. **API Integration** (Blocking)
   - Create BibleAPIService
   - Connect to backend
   - Handle errors
   - Add loading states

2. **Testing** (Important)
   - Unit tests for DataManager
   - Unit tests for API service
   - UI tests for critical flows

3. **iPad Support** (Nice to Have)
   - Optimize layouts for larger screens
   - Split view support
   - Keyboard shortcuts

### Future Enhancements

- CloudKit sync across devices
- Share extension (share verses from other apps)
- Widgets (verse of the day)
- Siri shortcuts
- Apple Watch companion app
- Audio Bible playback
- Reading plans
- Verse memorization mode

---

## Quick Reference

### File Locations

- **Main App**: `Sources/FaithDive/FaithDiveApp.swift`
- **Navigation**: `Sources/FaithDive/ContentView.swift`
- **Views**: `Sources/FaithDive/Views/*.swift`
- **Models**: `Sources/FaithDive/Models/Models.swift`
- **Data**: `Sources/FaithDive/Managers/DataManager.swift`

### Build Commands

```bash
# Build
swift build

# Run tests
swift test

# Clean
rm -rf .build

# Open in Xcode
open Package.swift
```

### Xcode Shortcuts

- **Build**: Cmd+B
- **Run**: Cmd+R
- **Stop**: Cmd+.
- **Clean**: Cmd+Shift+K
- **Refresh Preview**: Cmd+Opt+P
- **Show Preview**: Cmd+Opt+Return

---

## Resources

- [Swift Language Guide](https://docs.swift.org/swift-book/)
- [SwiftUI Documentation](https://developer.apple.com/documentation/swiftui)
- [Human Interface Guidelines](https://developer.apple.com/design/human-interface-guidelines)
- [API.Bible Documentation](https://scripture.api.bible)
- [Swift Evolution](https://www.swift.org/swift-evolution/)

---

**Last Updated**: 2025-12-22
**Version**: 1.0.0
**iOS Target**: 16.0+
**Swift Version**: 6.2+
**Status**: Initial setup complete, API integration pending

---

*This document is maintained alongside the main FaithDive web project CLAUDE.md*
