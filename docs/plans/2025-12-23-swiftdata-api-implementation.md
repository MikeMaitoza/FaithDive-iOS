# SwiftData + API.Bible Integration Implementation Plan

> **For Claude:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task.

**Goal:** Integrate API.Bible directly into FaithDive iOS app using SwiftData for persistence and caching.

**Architecture:** Native iOS app calling API.Bible directly (no backend). SwiftData for persistent storage of journal entries, favorites, and API response cache. Async/await for networking. iOS 17.0+ minimum.

**Tech Stack:** Swift 6.2, SwiftUI, SwiftData, URLSession, API.Bible REST API, XCTest

---

## Prerequisites

**Current working directory:** `/Users/michaelmaitoza/Code/FaithDive-iOS/.worktrees/api-integration`

**API Key Setup:**
- Get free API key from https://scripture.api.bible
- Will create Config.swift to store it (gitignored)

---

## Task 1: Update Package Manifest for iOS 17

**Goal:** Configure Swift Package for iOS 17 (required for SwiftData).

**Files:**
- Modify: `Package.swift`

**Step 1: Verify current Package.swift**

Run: `cat Package.swift`
Expected: Should show platforms: [.iOS(.v17)]
Current: Already updated in worktree setup

**Step 2: Commit if needed**

```bash
git status
# If Package.swift modified:
git add Package.swift
git commit -m "feat: update to iOS 17.0 for SwiftData support

🤖 Generated with [Claude Code](https://claude.com/claude-code)

Co-Authored-By: Claude Sonnet 4.5 <noreply@anthropic.com>"
```

---

## Task 2: Create SwiftData Models

**Goal:** Define persistent data models for journal, favorites, and cache.

**Files:**
- Create: `Sources/FaithDive/Models/DataModels.swift`
- Modify: `Sources/FaithDive/Models/Models.swift` (preserve existing UI models)

**Step 1: Create DataModels.swift with SwiftData imports**

```swift
//
//  DataModels.swift
//  FaithDive
//
//  Created on 12/23/25.
//

import SwiftData
import Foundation

// SwiftData models for persistent storage
```

**Step 2: Add JournalEntry model**

```swift
@Model
final class JournalEntry {
    @Attribute(.unique) var id: UUID
    var reference: String
    var verseText: String
    var notes: String
    var bookName: String
    var timestamp: Date

    init(reference: String, verseText: String, notes: String, bookName: String) {
        self.id = UUID()
        self.reference = reference
        self.verseText = verseText
        self.notes = notes
        self.bookName = bookName
        self.timestamp = Date()
    }
}
```

**Step 3: Add FavoriteVerse model**

```swift
@Model
final class FavoriteVerse {
    @Attribute(.unique) var id: UUID
    var reference: String
    var text: String
    var translation: String
    var createdAt: Date

    init(reference: String, text: String, translation: String) {
        self.id = UUID()
        self.reference = reference
        self.text = text
        self.translation = translation
        self.createdAt = Date()
    }
}
```

**Step 4: Add CachedVerse model**

```swift
@Model
final class CachedVerse {
    @Attribute(.unique) var cacheKey: String
    var reference: String
    var text: String
    var bibleId: String
    var cachedAt: Date
    var expiresAt: Date

    init(reference: String, text: String, bibleId: String, ttl: TimeInterval = 86400) {
        self.cacheKey = "\(reference)-\(bibleId)"
        self.reference = reference
        self.text = text
        self.bibleId = bibleId
        self.cachedAt = Date()
        self.expiresAt = Date().addingTimeInterval(ttl)
    }

    var isExpired: Bool {
        Date() > expiresAt
    }
}
```

**Step 5: Commit SwiftData models**

```bash
git add Sources/FaithDive/Models/DataModels.swift
git commit -m "feat: add SwiftData models for journal, favorites, and cache

- JournalEntry: persistent journal storage
- FavoriteVerse: saved verses
- CachedVerse: API response cache with TTL

🤖 Generated with [Claude Code](https://claude.com/claude-code)

Co-Authored-By: Claude Sonnet 4.5 <noreply@anthropic.com>"
```

---

## Task 3: Configure ModelContainer in App

**Goal:** Set up SwiftData container for the app.

**Files:**
- Modify: `Sources/FaithDive/FaithDiveApp.swift`

**Step 1: Add SwiftData import and ModelContainer**

```swift
import SwiftUI
import SwiftData

@main
struct FaithDiveApp: App {
    let modelContainer: ModelContainer

    init() {
        do {
            modelContainer = try ModelContainer(
                for: JournalEntry.self,
                    FavoriteVerse.self,
                    CachedVerse.self
            )
        } catch {
            fatalError("Failed to create ModelContainer: \(error)")
        }
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(modelContainer)
    }
}
```

**Step 2: Remove old DataManager if present**

Check: Look for `@StateObject private var dataManager = DataManager()`
Action: Remove it (will migrate later)

**Step 3: Commit ModelContainer setup**

```bash
git add Sources/FaithDive/FaithDiveApp.swift
git commit -m "feat: configure SwiftData ModelContainer in app

- Register JournalEntry, FavoriteVerse, CachedVerse
- Inject modelContainer at app level
- Remove UserDefaults-based DataManager

🤖 Generated with [Claude Code](https://claude.com/claude-code)

Co-Authored-By: Claude Sonnet 4.5 <noreply@anthropic.com>"
```

---

## Task 4: Create API Configuration

**Goal:** Set up Config.swift for API key management.

**Files:**
- Create: `Sources/FaithDive/Config/Config.example.swift` (committed)
- Create: `Sources/FaithDive/Config/Config.swift` (gitignored)
- Modify: `.gitignore`

**Step 1: Create Config directory**

```bash
mkdir -p Sources/FaithDive/Config
```

**Step 2: Create Config.example.swift (template)**

```swift
//
//  Config.example.swift
//  FaithDive
//
//  Created on 12/23/25.
//
//  SETUP INSTRUCTIONS:
//  1. Copy this file to Config.swift
//  2. Get a free API key from https://scripture.api.bible
//  3. Replace YOUR_API_KEY_HERE with your actual key
//

import Foundation

enum Config {
    // API.Bible API Key
    // Get your free key at: https://scripture.api.bible
    static let bibleAPIKey = "YOUR_API_KEY_HERE"

    #if DEBUG
    static let environment: APIEnvironment = .development
    #else
    static let environment: APIEnvironment = .production
    #endif
}

enum APIEnvironment {
    case development
    case production

    var apiBaseURL: String {
        return "https://api.scripture.api.bible/v1"
    }

    var defaultBibleId: String {
        return "de4e12af7f28f599-02" // King James Version (KJV)
    }
}
```

**Step 3: Copy to Config.swift (local only)**

```bash
cp Sources/FaithDive/Config/Config.example.swift Sources/FaithDive/Config/Config.swift
```

**Step 4: Verify .gitignore already excludes Config.swift**

Run: `grep "Config.swift" .gitignore`
Expected: Should show `Config.swift` in .gitignore
Current: Already added in initial project setup

**Step 5: Commit Config.example.swift only**

```bash
git add Sources/FaithDive/Config/Config.example.swift
git status  # Verify Config.swift is NOT staged
git commit -m "feat: add API configuration with example template

- Config.example.swift: template for API key setup
- Config.swift: gitignored actual config
- APIEnvironment: dev/prod base URLs and default Bible

Setup: Copy Config.example.swift to Config.swift and add API key

🤖 Generated with [Claude Code](https://claude.com/claude-code)

Co-Authored-By: Claude Sonnet 4.5 <noreply@anthropic.com>"
```

---

## Task 5: Create API Error Types

**Goal:** Define error types for API.Bible integration.

**Files:**
- Create: `Sources/FaithDive/Services/APIError.swift`

**Step 1: Create Services directory**

```bash
mkdir -p Sources/FaithDive/Services
```

**Step 2: Create APIError.swift**

```swift
//
//  APIError.swift
//  FaithDive
//
//  Created on 12/23/25.
//

import Foundation

enum APIError: LocalizedError {
    case networkError(Error)
    case invalidURL
    case invalidResponse
    case serverError(Int)
    case notFound
    case decodingError(Error)
    case missingAPIKey
    case unauthorized

    var errorDescription: String? {
        switch self {
        case .networkError:
            return "Unable to connect. Check your internet connection."
        case .invalidURL:
            return "Invalid API configuration."
        case .invalidResponse:
            return "Received invalid response from server."
        case .serverError(let code):
            return "Server error (\(code)). Please try again."
        case .notFound:
            return "Verse not found. Check the reference and try again."
        case .decodingError:
            return "Unable to process server response."
        case .missingAPIKey:
            return "API key not configured. Please check Config.swift."
        case .unauthorized:
            return "Invalid API key. Please check your configuration."
        }
    }
}
```

**Step 3: Commit API errors**

```bash
git add Sources/FaithDive/Services/APIError.swift
git commit -m "feat: add API error types with user-friendly messages

- NetworkError, InvalidURL, InvalidResponse
- ServerError, NotFound, DecodingError
- MissingAPIKey, Unauthorized
- LocalizedError for SwiftUI integration

🤖 Generated with [Claude Code](https://claude.com/claude-code)

Co-Authored-By: Claude Sonnet 4.5 <noreply@anthropic.com>"
```

---

## Task 6: Create API.Bible Response Models

**Goal:** Define Codable models for API.Bible JSON responses.

**Files:**
- Create: `Sources/FaithDive/Models/APIModels.swift`

**Step 1: Create APIModels.swift**

```swift
//
//  APIModels.swift
//  FaithDive
//
//  Created on 12/23/25.
//

import Foundation

// API.Bible response structures
// Documentation: https://scripture.api.bible/livedocs

struct APIBibleResponse: Decodable {
    let data: APIBibleSearchData
}

struct APIBibleSearchData: Decodable {
    let verses: [APIBibleVerse]
    let passage: String?
}

struct APIBibleVerse: Decodable {
    let id: String
    let bibleId: String
    let reference: String
    let content: String
    let verseCount: Int?
}

// Direct verse fetch response
struct APIBibleVerseResponse: Decodable {
    let data: APIBibleVerseData
}

struct APIBibleVerseData: Decodable {
    let id: String
    let bibleId: String
    let reference: String
    let content: String
}
```

**Step 2: Commit API models**

```bash
git add Sources/FaithDive/Models/APIModels.swift
git commit -m "feat: add API.Bible response models

- APIBibleResponse: search endpoint response
- APIBibleVerse: verse data structure
- Codable for JSON decoding

🤖 Generated with [Claude Code](https://claude.com/claude-code)

Co-Authored-By: Claude Sonnet 4.5 <noreply@anthropic.com>"
```

---

## Task 7: Implement BibleAPIService - Part 1 (Structure)

**Goal:** Create BibleAPIService class with basic structure and cache checking.

**Files:**
- Modify: `Sources/FaithDive/Services/BibleAPIService.swift`

**Step 1: Check if BibleAPIService.swift exists and read it**

Run: `cat Sources/FaithDive/Services/BibleAPIService.swift`
Expected: Might be empty or have boilerplate

**Step 2: Write BibleAPIService structure with imports and properties**

```swift
//
//  BibleAPIService.swift
//  FaithDive
//
//  Created by Michael Maitoza on 12/23/25.
//

import Foundation
import SwiftData

@MainActor
class BibleAPIService {
    // MARK: - Singleton
    static let shared = BibleAPIService()

    // MARK: - Properties
    private let session: URLSession
    private let environment: APIEnvironment

    // MARK: - Initialization
    init(environment: APIEnvironment = Config.environment,
         session: URLSession = .shared) {
        self.environment = environment
        self.session = session
    }

    // MARK: - Public API
    // To be implemented

    // MARK: - Private Helpers
    // To be implemented
}
```

**Step 3: Commit basic structure**

```bash
git add Sources/FaithDive/Services/BibleAPIService.swift
git commit -m "feat: add BibleAPIService basic structure

- Singleton pattern
- Dependency injection for testing
- Environment and session properties
- MainActor for SwiftUI integration

🤖 Generated with [Claude Code](https://claude.com/claude-code)

Co-Authored-By: Claude Sonnet 4.5 <noreply@anthropic.com>"
```

---

## Task 8: Implement BibleAPIService - Part 2 (Cache Helpers)

**Goal:** Add cache checking and caching methods using SwiftData.

**Files:**
- Modify: `Sources/FaithDive/Services/BibleAPIService.swift`

**Step 1: Add cache checking method**

Add to `// MARK: - Private Helpers` section:

```swift
private func checkCache(reference: String, bibleId: String, modelContext: ModelContext) -> CachedVerse? {
    let cacheKey = "\(reference)-\(bibleId)"
    let predicate = #Predicate<CachedVerse> { verse in
        verse.cacheKey == cacheKey && !verse.isExpired
    }

    let descriptor = FetchDescriptor(predicate: predicate)

    do {
        let results = try modelContext.fetch(descriptor)
        return results.first
    } catch {
        print("Cache fetch error: \(error)")
        return nil
    }
}
```

**Step 2: Add cache saving method**

```swift
private func cacheResult(reference: String, text: String, bibleId: String, modelContext: ModelContext) {
    let cached = CachedVerse(
        reference: reference,
        text: text,
        bibleId: bibleId
    )
    modelContext.insert(cached)

    do {
        try modelContext.save()
    } catch {
        print("Cache save error: \(error)")
    }
}
```

**Step 3: Add cache cleanup method**

```swift
func clearExpiredCache(modelContext: ModelContext) {
    let predicate = #Predicate<CachedVerse> { verse in
        verse.isExpired
    }

    let descriptor = FetchDescriptor(predicate: predicate)

    do {
        let expired = try modelContext.fetch(descriptor)
        expired.forEach { modelContext.delete($0) }
        try modelContext.save()
    } catch {
        print("Cache cleanup error: \(error)")
    }
}
```

**Step 4: Commit cache helpers**

```bash
git add Sources/FaithDive/Services/BibleAPIService.swift
git commit -m "feat: add SwiftData cache helpers to BibleAPIService

- checkCache: fetch cached verse if not expired
- cacheResult: save API response to cache
- clearExpiredCache: cleanup expired entries

🤖 Generated with [Claude Code](https://claude.com/claude-code)

Co-Authored-By: Claude Sonnet 4.5 <noreply@anthropic.com>"
```

---

## Task 9: Implement BibleAPIService - Part 3 (URL Building)

**Goal:** Add URL construction for API.Bible endpoints.

**Files:**
- Modify: `Sources/FaithDive/Services/BibleAPIService.swift`

**Step 1: Add URL building helper**

Add to `// MARK: - Private Helpers` section:

```swift
private func buildAPIURL(reference: String, bibleId: String) -> URL? {
    // URL encode the reference
    guard let encodedRef = reference.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) else {
        return nil
    }

    // API.Bible search endpoint for reference lookup
    let urlString = "\(environment.apiBaseURL)/bibles/\(bibleId)/search?query=\(encodedRef)"

    return URL(string: urlString)
}
```

**Step 2: Commit URL building**

```bash
git add Sources/FaithDive/Services/BibleAPIService.swift
git commit -m "feat: add API.Bible URL construction helper

- buildAPIURL: construct search endpoint URL
- URL encoding for reference safety
- Environment-based base URL

🤖 Generated with [Claude Code](https://claude.com/claude-code)

Co-Authored-By: Claude Sonnet 4.5 <noreply@anthropic.com>"
```

---

## Task 10: Implement BibleAPIService - Part 4 (Main Fetch Method)

**Goal:** Implement the core fetchVerse method with full API integration.

**Files:**
- Modify: `Sources/FaithDive/Services/BibleAPIService.swift`

**Step 1: Add fetchVerse method**

Add to `// MARK: - Public API` section:

```swift
func fetchVerse(_ reference: String,
                bibleId: String? = nil,
                modelContext: ModelContext) async throws -> VerseResult {
    // 1. Validate API key
    guard !Config.bibleAPIKey.isEmpty,
          Config.bibleAPIKey != "YOUR_API_KEY_HERE" else {
        throw APIError.missingAPIKey
    }

    let targetBibleId = bibleId ?? environment.defaultBibleId

    // 2. Check cache
    if let cached = checkCache(reference: reference, bibleId: targetBibleId, modelContext: modelContext) {
        return VerseResult(
            reference: cached.reference,
            text: cached.text,
            translation: cached.bibleId
        )
    }

    // 3. Build URL
    guard let url = buildAPIURL(reference: reference, bibleId: targetBibleId) else {
        throw APIError.invalidURL
    }

    // 4. Make request
    var request = URLRequest(url: url)
    request.setValue("Bearer \(Config.bibleAPIKey)", forHTTPHeaderField: "Authorization")
    request.setValue("application/json", forHTTPHeaderField: "Accept")

    do {
        let (data, response) = try await session.data(for: request)

        // 5. Validate response
        guard let httpResponse = response as? HTTPURLResponse else {
            throw APIError.invalidResponse
        }

        switch httpResponse.statusCode {
        case 200:
            break
        case 401:
            throw APIError.unauthorized
        case 404:
            throw APIError.notFound
        default:
            throw APIError.serverError(httpResponse.statusCode)
        }

        // 6. Decode
        let apiResponse = try JSONDecoder().decode(APIBibleResponse.self, from: data)

        guard let firstVerse = apiResponse.data.verses.first else {
            throw APIError.notFound
        }

        let result = VerseResult(
            reference: firstVerse.reference,
            text: firstVerse.content,
            translation: firstVerse.bibleId
        )

        // 7. Cache & return
        cacheResult(
            reference: result.reference,
            text: result.text,
            bibleId: targetBibleId,
            modelContext: modelContext
        )

        return result

    } catch let error as APIError {
        throw error
    } catch let decodingError as DecodingError {
        throw APIError.decodingError(decodingError)
    } catch {
        throw APIError.networkError(error)
    }
}
```

**Step 2: Commit fetchVerse implementation**

```bash
git add Sources/FaithDive/Services/BibleAPIService.swift
git commit -m "feat: implement BibleAPIService fetchVerse method

- Validate API key
- Check SwiftData cache
- Build API.Bible request with auth header
- Validate HTTP response
- Decode JSON response
- Cache result and return

🤖 Generated with [Claude Code](https://claude.com/claude-code)

Co-Authored-By: Claude Sonnet 4.5 <noreply@anthropic.com>"
```

---

## Task 11: Update SearchView - Part 1 (State Management)

**Goal:** Add state properties for API integration.

**Files:**
- Modify: `Sources/FaithDive/Views/SearchView.swift`

**Step 1: Read current SearchView**

Run: `cat Sources/FaithDive/Views/SearchView.swift | head -50`
Expected: See current implementation

**Step 2: Add necessary state and environment**

Update the state properties section:

```swift
struct SearchView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var searchText = ""
    @State private var searchResults: [VerseResult] = []
    @State private var isLoading = false
    @State private var errorMessage: String?

    private let apiService = BibleAPIService.shared

    // ... rest of the view
}
```

**Step 3: Remove old mock search implementation**

Look for any mock/placeholder search functions and remove them.

**Step 4: Commit state updates**

```bash
git add Sources/FaithDive/Views/SearchView.swift
git commit -m "feat: update SearchView state for API integration

- Add modelContext environment
- Add isLoading and errorMessage states
- Add apiService property
- Remove mock search implementation

🤖 Generated with [Claude Code](https://claude.com/claude-code)

Co-Authored-By: Claude Sonnet 4.5 <noreply@anthropic.com>"
```

---

## Task 12: Update SearchView - Part 2 (Search Function)

**Goal:** Implement performSearch with API integration.

**Files:**
- Modify: `Sources/FaithDive/Views/SearchView.swift`

**Step 1: Add performSearch function**

Add this method to SearchView:

```swift
private func performSearch() {
    guard !searchText.isEmpty else { return }

    isLoading = true
    errorMessage = nil

    Task {
        do {
            let result = try await apiService.fetchVerse(
                searchText,
                modelContext: modelContext
            )

            await MainActor.run {
                searchResults = [result]
                isLoading = false
            }
        } catch let error as APIError {
            await MainActor.run {
                errorMessage = error.localizedDescription
                searchResults = []
                isLoading = false
            }
        } catch {
            await MainActor.run {
                errorMessage = "An unexpected error occurred."
                searchResults = []
                isLoading = false
            }
        }
    }
}
```

**Step 2: Commit performSearch implementation**

```bash
git add Sources/FaithDive/Views/SearchView.swift
git commit -m "feat: implement performSearch with API integration

- Call BibleAPIService.fetchVerse
- Handle loading state
- Handle errors with user-friendly messages
- Update UI on main actor

🤖 Generated with [Claude Code](https://claude.com/claude-code)

Co-Authored-By: Claude Sonnet 4.5 <noreply@anthropic.com>"
```

---

## Task 13: Update SearchView - Part 3 (UI States)

**Goal:** Add loading and error UI states.

**Files:**
- Modify: `Sources/FaithDive/Views/SearchView.swift`

**Step 1: Update body to handle all states**

Update the main body to show different states:

```swift
var body: some View {
    NavigationView {
        VStack {
            // Search input
            HStack {
                Image(systemName: "magnifyingglass")
                    .foregroundColor(.secondary)

                TextField("Enter reference (e.g., John 3:16)", text: $searchText)
                    .textFieldStyle(.plain)
                    .submitLabel(.search)
                    .onSubmit(performSearch)

                if !searchText.isEmpty {
                    Button(action: { searchText = "" }) {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(.secondary)
                    }
                }
            }
            .padding()
            .background(Color(.systemGray6))
            .cornerRadius(10)
            .padding()

            // Content area - different states
            if isLoading {
                // Loading state
                VStack(spacing: 16) {
                    ProgressView()
                    Text("Searching...")
                        .foregroundColor(.secondary)
                }
                .frame(maxHeight: .infinity)

            } else if let error = errorMessage {
                // Error state
                VStack(spacing: 16) {
                    Image(systemName: "exclamationmark.triangle")
                        .font(.largeTitle)
                        .foregroundColor(.orange)

                    Text(error)
                        .multilineTextAlignment(.center)
                        .foregroundColor(.secondary)
                        .padding(.horizontal)

                    Button("Try Again") {
                        performSearch()
                    }
                    .buttonStyle(.bordered)
                }
                .frame(maxHeight: .infinity)

            } else if searchResults.isEmpty && !searchText.isEmpty {
                // Empty state after search
                VStack(spacing: 16) {
                    Image(systemName: "magnifyingglass")
                        .font(.largeTitle)
                        .foregroundColor(.secondary)

                    Text("No results found")
                        .foregroundColor(.secondary)
                }
                .frame(maxHeight: .infinity)

            } else if !searchResults.isEmpty {
                // Results
                List(searchResults) { result in
                    VStack(alignment: .leading, spacing: 8) {
                        Text(result.reference)
                            .font(.headline)
                            .foregroundColor(.brown)

                        Text(result.text)
                            .font(.body)

                        Text(result.translation)
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    .padding(.vertical, 4)
                }

            } else {
                // Initial state - search tips
                VStack(spacing: 16) {
                    Image(systemName: "book")
                        .font(.largeTitle)
                        .foregroundColor(.brown)

                    Text("Search the Bible")
                        .font(.title2)
                        .fontWeight(.semibold)

                    VStack(alignment: .leading, spacing: 8) {
                        Text("Try searching:")
                            .font(.headline)

                        Text("• John 3:16")
                        Text("• Psalm 23")
                        Text("• Matthew 5:1-10")
                    }
                    .foregroundColor(.secondary)
                }
                .frame(maxHeight: .infinity)
            }
        }
        .navigationTitle("Search")
    }
}
```

**Step 2: Commit UI states**

```bash
git add Sources/FaithDive/Views/SearchView.swift
git commit -m "feat: add loading, error, and empty states to SearchView

- Loading: ProgressView with message
- Error: Icon, message, and retry button
- Empty: No results message
- Initial: Search tips
- Results: List of verses

🤖 Generated with [Claude Code](https://claude.com/claude-code)

Co-Authored-By: Claude Sonnet 4.5 <noreply@anthropic.com>"
```

---

## Task 14: Update README with Setup Instructions

**Goal:** Document API key setup and iOS 17 requirement.

**Files:**
- Modify: `README.md`

**Step 1: Update requirements section**

Find the "Requirements" section and update:

```markdown
## Requirements

- iOS 17.0+ (SwiftData support)
- Xcode 15.0+
- Swift 6.2+
- API.Bible API Key (free at https://scripture.api.bible)
```

**Step 2: Update setup instructions**

Update the setup section:

```markdown
## Setup

### 1. Get API.Bible Key

1. Visit https://scripture.api.bible
2. Sign up for a free account
3. Create an API application
4. Copy your API key

### 2. Configure the App

```bash
# Copy the config template
cp Sources/FaithDive/Config/Config.example.swift Sources/FaithDive/Config/Config.swift

# Edit Config.swift and replace YOUR_API_KEY_HERE with your actual key
```

### 3. Open in Xcode

```bash
open Package.swift
```

Or drag the `FaithDive-iOS` folder into Xcode.

### 4. Build and Run

- Select a simulator or device (iOS 17.0+)
- Press Cmd+R to build and run
```

**Step 3: Update architecture section**

Update the architecture description:

```markdown
### Architecture

- **SwiftUI** for all UI components
- **MVVM** pattern with SwiftData models
- **SwiftData** for local data storage (iOS 17+)
- **Async/await** for API calls
- **Direct API.Bible integration** (no backend required)

### Data Flow

```
View → BibleAPIService → API.Bible
  ↓           ↓
SwiftData ← Cache
```
```

**Step 4: Commit README updates**

```bash
git add README.md
git commit -m "docs: update README with SwiftData and API setup

- iOS 17.0+ requirement
- API.Bible key setup instructions
- Updated architecture diagram
- Config.swift setup steps

🤖 Generated with [Claude Code](https://claude.com/claude-code)

Co-Authored-By: Claude Sonnet 4.5 <noreply@anthropic.com>"
```

---

## Task 15: Manual Testing Preparation

**Goal:** Prepare for manual testing with real API key.

**Files:**
- User action required: `Sources/FaithDive/Config/Config.swift`

**Step 1: Get API key**

Action: User must visit https://scripture.api.bible and sign up

**Step 2: Update Config.swift**

Action: User must edit `Sources/FaithDive/Config/Config.swift` and replace:
```swift
static let bibleAPIKey = "YOUR_API_KEY_HERE"
```
with:
```swift
static let bibleAPIKey = "their-actual-api-key"
```

**Step 3: Verify .gitignore**

Run: `git status`
Expected: Config.swift should NOT appear in status (gitignored)

**Step 4: Document test plan**

Create: `docs/testing/manual-test-plan.md`

```markdown
# Manual Test Plan - API Integration

## Prerequisites
- API.Bible key configured in Config.swift
- iOS 17+ simulator or device
- Xcode opened to worktree

## Test Cases

### TC1: Successful Search
1. Launch app
2. Navigate to Search tab
3. Enter "John 3:16"
4. Press Return or tap Search
5. **Expected:** Loading spinner appears, then verse displays

### TC2: Invalid Reference
1. Search tab
2. Enter "Invalid 99:99"
3. Press Return
4. **Expected:** Error message "Verse not found. Check the reference..."
5. Tap "Try Again"
6. **Expected:** New search attempt

### TC3: Missing API Key
1. Edit Config.swift, set bibleAPIKey = ""
2. Rebuild app
3. Try searching
4. **Expected:** Error message "API key not configured..."

### TC4: Offline Mode (Cache)
1. Search "John 3:16" while online
2. Enable Airplane mode
3. Search "John 3:16" again
4. **Expected:** Cached result displays immediately

### TC5: Network Error
1. Enable Airplane mode
2. Search for new verse (not cached)
3. **Expected:** Error message "Unable to connect. Check your internet..."
```

---

## Task 16: Update CLAUDE.md with Architecture Changes

**Goal:** Document the SwiftData architecture in project guidelines.

**Files:**
- Modify: `CLAUDE.md`

**Step 1: Add SwiftData section**

Add new section after Swift/SwiftUI guidelines:

```markdown
### SwiftData Patterns

**Models:**
- Use `@Model` macro for persistent types
- Use `@Attribute(.unique)` for primary keys
- Computed properties for derived data (like `isExpired`)
- Initializers should set all properties

**ModelContext Usage:**
- Inject via `@Environment(\.modelContext)` in views
- Pass to services via dependency injection
- Always wrap save in do-catch
- Use `@MainActor` for services that need UI updates

**Queries:**
- Use `FetchDescriptor` with `#Predicate` for type-safe queries
- Handle errors from `fetch()` calls
- Keep predicates simple and focused

**Example:**
```swift
@Model
final class MyData {
    @Attribute(.unique) var id: UUID
    var name: String
    var timestamp: Date

    init(name: String) {
        self.id = UUID()
        self.name = name
        self.timestamp = Date()
    }
}
```
```

**Step 2: Update API Integration section**

Add API.Bible specific guidance:

```markdown
### API.Bible Integration

**Authentication:**
- API key stored in Config.swift (gitignored)
- Bearer token authentication
- Check for "YOUR_API_KEY_HERE" placeholder

**Error Handling:**
- 401: Invalid API key
- 404: Verse not found
- 500+: Server error
- Network errors: Offline or connectivity issues

**Caching:**
- All API responses cached in SwiftData
- 24-hour TTL default
- Cache key: "{reference}-{bibleId}"
- Check cache before network call

**Best Practices:**
- Always check cache first
- Handle missing API key gracefully
- Provide retry mechanism for failures
- Use user-friendly error messages
```

**Step 3: Commit CLAUDE.md updates**

```bash
git add CLAUDE.md
git commit -m "docs: add SwiftData and API.Bible patterns to CLAUDE.md

- SwiftData model patterns
- ModelContext usage guidelines
- API.Bible authentication and caching
- Error handling best practices

🤖 Generated with [Claude Code](https://claude.com/claude-code)

Co-Authored-By: Claude Sonnet 4.5 <noreply@anthropic.com>"
```

---

## Task 17: Create Unit Test Structure

**Goal:** Set up test target and basic test structure.

**Files:**
- Create: `Tests/FaithDiveTests/BibleAPIServiceTests.swift`
- Create: `Tests/FaithDiveTests/DataModelsTests.swift`

**Step 1: Create test directory**

```bash
mkdir -p Tests/FaithDiveTests
```

**Step 2: Create BibleAPIServiceTests.swift**

```swift
//
//  BibleAPIServiceTests.swift
//  FaithDiveTests
//
//  Created on 12/23/25.
//

import XCTest
import SwiftData
@testable import FaithDive

@MainActor
final class BibleAPIServiceTests: XCTestCase {
    var modelContainer: ModelContainer!
    var modelContext: ModelContext!
    var apiService: BibleAPIService!

    override func setUp() async throws {
        // Create in-memory model container for testing
        modelContainer = try ModelContainer(
            for: CachedVerse.self,
            configurations: ModelConfiguration(isStoredInMemoryOnly: true)
        )
        modelContext = modelContainer.mainContext
        apiService = BibleAPIService()
    }

    override func tearDown() async throws {
        modelContainer = nil
        modelContext = nil
        apiService = nil
    }

    // MARK: - Cache Tests

    func testCacheHit() async throws {
        // Given: A cached verse
        let cached = CachedVerse(
            reference: "John 3:16",
            text: "For God so loved the world...",
            bibleId: "KJV"
        )
        modelContext.insert(cached)
        try modelContext.save()

        // When: Fetching the same verse
        // (Requires network mocking - TODO)

        // Then: Should return cached result without network call
        // TODO: Implement with URLProtocol mocking
    }

    func testExpiredCacheCleanup() async throws {
        // Given: An expired cached verse
        let expired = CachedVerse(
            reference: "Test 1:1",
            text: "Test",
            bibleId: "KJV",
            ttl: -1 // Already expired
        )
        modelContext.insert(expired)
        try modelContext.save()

        // When: Clearing expired cache
        apiService.clearExpiredCache(modelContext: modelContext)

        // Then: Expired verse should be deleted
        let descriptor = FetchDescriptor<CachedVerse>()
        let results = try modelContext.fetch(descriptor)
        XCTAssertEqual(results.count, 0, "Expired cache should be deleted")
    }
}
```

**Step 3: Create DataModelsTests.swift**

```swift
//
//  DataModelsTests.swift
//  FaithDiveTests
//
//  Created on 12/23/25.
//

import XCTest
import SwiftData
@testable import FaithDive

@MainActor
final class DataModelsTests: XCTestCase {
    var modelContainer: ModelContainer!
    var modelContext: ModelContext!

    override func setUp() async throws {
        modelContainer = try ModelContainer(
            for: JournalEntry.self,
                FavoriteVerse.self,
                CachedVerse.self,
            configurations: ModelConfiguration(isStoredInMemoryOnly: true)
        )
        modelContext = modelContainer.mainContext
    }

    override func tearDown() async throws {
        modelContainer = nil
        modelContext = nil
    }

    // MARK: - JournalEntry Tests

    func testJournalEntryCreation() throws {
        // Given
        let entry = JournalEntry(
            reference: "Psalm 23:1",
            verseText: "The Lord is my shepherd",
            notes: "Beautiful verse about God's care",
            bookName: "Psalm"
        )

        // When
        modelContext.insert(entry)
        try modelContext.save()

        // Then
        let descriptor = FetchDescriptor<JournalEntry>()
        let results = try modelContext.fetch(descriptor)

        XCTAssertEqual(results.count, 1)
        XCTAssertEqual(results.first?.reference, "Psalm 23:1")
        XCTAssertEqual(results.first?.notes, "Beautiful verse about God's care")
    }

    // MARK: - CachedVerse Tests

    func testCacheExpiration() {
        // Given: Cached verse with 1-second TTL
        let cached = CachedVerse(
            reference: "Test 1:1",
            text: "Test",
            bibleId: "KJV",
            ttl: 1
        )

        // Then: Should not be expired immediately
        XCTAssertFalse(cached.isExpired, "Should not be expired immediately")

        // When: Wait 2 seconds
        let expectation = XCTestExpectation(description: "Wait for expiration")
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
            // Then: Should be expired
            XCTAssertTrue(cached.isExpired, "Should be expired after TTL")
            expectation.fulfill()
        }

        wait(for: [expectation], timeout: 3)
    }
}
```

**Step 4: Update Package.swift with test target**

Add to Package.swift:

```swift
targets: [
    .executableTarget(
        name: "FaithDive"
    ),
    .testTarget(
        name: "FaithDiveTests",
        dependencies: ["FaithDive"]
    ),
]
```

**Step 5: Commit test structure**

```bash
git add Tests/ Package.swift
git commit -m "test: add unit test structure for SwiftData and API

- BibleAPIServiceTests: cache and API tests
- DataModelsTests: SwiftData model tests
- In-memory ModelContainer for testing
- Test target in Package.swift

🤖 Generated with [Claude Code](https://claude.com/claude-code)

Co-Authored-By: Claude Sonnet 4.5 <noreply@anthropic.com>"
```

---

## Task 18: Final Integration Check

**Goal:** Verify all pieces are integrated correctly.

**Files:**
- Review all modified files

**Step 1: Verify imports and dependencies**

Run: `grep -r "import SwiftData" Sources/`
Expected: Should show DataModels.swift, FaithDiveApp.swift, BibleAPIService.swift

**Step 2: Check for compilation errors**

Note: Can't compile from CLI for iOS, needs Xcode
Action: Document that Xcode build is required

**Step 3: Create integration checklist**

Create: `docs/testing/integration-checklist.md`

```markdown
# Integration Checklist

## Code Integration
- [ ] SwiftData models created (DataModels.swift)
- [ ] ModelContainer configured in FaithDiveApp
- [ ] Config files created (Config.swift gitignored)
- [ ] API errors defined (APIError.swift)
- [ ] BibleAPIService implemented
- [ ] SearchView updated with API integration
- [ ] All imports correct

## Configuration
- [ ] API.Bible key obtained
- [ ] Config.swift updated with real key
- [ ] Config.swift gitignored (verify with git status)

## Xcode Build
- [ ] Open Package.swift in Xcode
- [ ] Select iOS 17+ simulator
- [ ] Build succeeds (Cmd+B)
- [ ] No warnings or errors
- [ ] Run on simulator (Cmd+R)

## Manual Testing
- [ ] App launches successfully
- [ ] Search tab accessible
- [ ] Can enter search text
- [ ] Search "John 3:16" succeeds
- [ ] Verse displays correctly
- [ ] Error states work (invalid reference)
- [ ] Loading states appear
- [ ] Retry button works
- [ ] Cache works (search same verse twice)

## Code Review
- [ ] Use @superpowers/requesting-code-review
- [ ] Address any issues found
- [ ] Re-test after fixes

## Commit Final State
- [ ] All tests passing
- [ ] All features working
- [ ] No console errors
- [ ] Ready for PR/merge
```

**Step 4: Commit checklist**

```bash
git add docs/testing/
git commit -m "docs: add integration and testing checklists

- Integration checklist for verification
- Manual test plan for QA
- Step-by-step validation

🤖 Generated with [Claude Code](https://claude.com/claude-code)

Co-Authored-By: Claude Sonnet 4.5 <noreply@anthropic.com>"
```

---

## Task 19: Commit Design Document

**Goal:** Commit the design document to the repository.

**Files:**
- Add: `docs/plans/2025-12-23-api-integration-swiftdata.md`

**Step 1: Verify design document exists**

Run: `ls -la docs/plans/`
Expected: Should show 2025-12-23-api-integration-swiftdata.md

**Step 2: Commit design document**

```bash
git add docs/plans/2025-12-23-api-integration-swiftdata.md
git commit -m "docs: add SwiftData + API.Bible integration design

Comprehensive design document covering:
- SwiftData models and persistence
- Direct API.Bible integration
- Caching strategy
- Error handling
- Testing approach
- Implementation phases

Approved architecture: No backend, iOS 17+, SwiftData

🤖 Generated with [Claude Code](https://claude.com/claude-code)

Co-Authored-By: Claude Sonnet 4.5 <noreply@anthropic.com>"
```

---

## Task 20: Push to Remote

**Goal:** Push all changes to GitHub.

**Files:**
- N/A (git operation)

**Step 1: Review all commits**

Run: `git log --oneline -20`
Expected: Should show all commits from this implementation

**Step 2: Push api-integration branch**

```bash
git push -u origin api-integration
```

Expected: Branch pushed successfully

**Step 3: Document PR creation steps**

Note: User can create PR manually on GitHub or use `gh pr create` if available

---

## Summary

**Total Tasks:** 20
**Estimated Time:** 2-3 hours for implementation
**Testing Time:** 1-2 hours manual testing

**Key Files Created:**
- `Sources/FaithDive/Models/DataModels.swift` - SwiftData models
- `Sources/FaithDive/Config/Config.swift` - API key (gitignored)
- `Sources/FaithDive/Config/Config.example.swift` - Template
- `Sources/FaithDive/Services/APIError.swift` - Error types
- `Sources/FaithDive/Models/APIModels.swift` - API response models
- `Sources/FaithDive/Services/BibleAPIService.swift` - API service
- `Tests/FaithDiveTests/` - Unit tests

**Key Files Modified:**
- `Package.swift` - iOS 17 platform, test target
- `Sources/FaithDive/FaithDiveApp.swift` - SwiftData container
- `Sources/FaithDive/Views/SearchView.swift` - API integration
- `README.md` - Setup instructions
- `CLAUDE.md` - Architecture documentation

**Next Steps After Implementation:**
1. Use @superpowers/requesting-code-review for review
2. Manual testing in Xcode
3. Address any issues found
4. Create PR for review
5. Merge to main after approval

---

**Implementation Status:** Ready for execution
**Branch:** api-integration
**Worktree:** `/Users/michaelmaitoza/Code/FaithDive-iOS/.worktrees/api-integration`
