# API Integration Design - FaithDive iOS (SwiftData Architecture)

**Date:** 2025-12-23
**Status:** Approved
**Priority:** High (Blocking)
**Architecture:** SwiftData + Direct API.Bible Integration

## Overview

Design for integrating the FaithDive iOS app with API.Bible directly (no backend), using SwiftData for local persistence and caching.

## Requirements

### Functional Requirements
- Reference-based search (e.g., "John 3:16")
- Direct API.Bible integration (no backend proxy)
- Environment-based configuration (dev/prod API keys)
- Contextual error handling with retry
- SwiftData-based persistence for journal entries and favorites
- SwiftData-based response caching
- Display loading states during API calls

### Non-Functional Requirements
- Use async/await for modern Swift concurrency
- Support offline gracefully (SwiftData cached responses)
- User-friendly error messages
- Fast response from cache
- iOS 17.0+ (required for SwiftData)

### Out of Scope (Future)
- Keyword search (later phase)
- Backend authentication (fully native app)
- Multiple Bible translations UI
- Cross-device sync

## Architecture Decision

**Major Change:** No Node.js backend. The iOS app calls API.Bible directly.

### Why This Approach?

**Pros:**
- Fully native iOS app
- No backend infrastructure needed
- Simpler deployment (just iOS app)
- Works offline with SwiftData cache
- Faster response (no proxy hop)

**Cons:**
- API key visible in app bundle (less secure)
- Can't add server-side features later without refactoring
- API key exposed if app is reverse-engineered

**Mitigation:**
- Use environment-based Config.swift (gitignored)
- Consider adding backend later if needed
- For MVP: Acceptable trade-off for simplicity

## High-Level Architecture

```
┌─────────────────────────────────────────┐
│           SearchView (UI)               │
│  - Text input                           │
│  - Loading states                       │
│  - Error display                        │
│  - Results list                         │
└──────────────┬──────────────────────────┘
               │
               ▼
┌─────────────────────────────────────────┐
│        BibleAPIService                  │
│  - fetchVerse() async throws            │
│  - Environment config                   │
│  - Error handling                       │
└──────────────┬──────────────────────────┘
               │
               ├─────────────────┐
               ▼                 ▼
┌────────────────────┐  ┌─────────────────┐
│   URLSession       │  │  SwiftData      │
│  - HTTP requests   │  │  - Cache        │
│  - API.Bible       │  │  - Journal      │
└────────────────────┘  │  - Favorites    │
                        └─────────────────┘
               │
               ▼
┌─────────────────────────────────────────┐
│          API.Bible Service              │
│  https://api.scripture.api.bible        │
│  GET /v1/bibles/{bibleId}/search        │
│  GET /v1/bibles/{bibleId}/verses/{id}   │
└─────────────────────────────────────────┘
```

## Detailed Design

### 1. SwiftData Models

**Purpose:** Persistent storage for journal entries, favorites, and API cache.

**Models:**

```swift
import SwiftData
import Foundation

// Journal Entry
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

// Favorite Verse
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

// Cached API Response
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
}
```

**Design Decisions:**
- Use `@Model` macro for SwiftData persistence
- `@Attribute(.unique)` for primary keys
- TTL-based cache expiration (24 hours default)
- Composite cache key: `"{reference}-{bibleId}"`

### 2. Configuration Management

**Purpose:** Store API.Bible key securely, support dev/prod environments.

**Implementation:**

```swift
// Config.swift (GITIGNORED - never commit!)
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
        // API.Bible uses the same base URL for dev/prod
        return "https://api.scripture.api.bible/v1"
    }

    var defaultBibleId: String {
        return "de4e12af7f28f599-02" // KJV
    }
}
```

**.gitignore entry:**
```
# Config with API keys
Config.swift
```

**Config.example.swift (COMMITTED):**
```swift
// Config.example.swift
// Copy this to Config.swift and add your API key
enum Config {
    static let bibleAPIKey = "YOUR_API_KEY_HERE"

    #if DEBUG
    static let environment: APIEnvironment = .development
    #else
    static let environment: APIEnvironment = .production
    #endif
}
```

**Design Decisions:**
- Keep API key in separate file (gitignored)
- Provide example file for setup instructions
- Use compiler flags for environment detection
- Document how to get API key

### 3. BibleAPIService

**Purpose:** Direct API.Bible integration with SwiftData caching.

**Structure:**

```swift
import Foundation
import SwiftData

class BibleAPIService {
    // MARK: - Singleton
    static let shared = BibleAPIService()

    // MARK: - Properties
    private let session: URLSession
    private let modelContext: ModelContext
    private let environment: APIEnvironment

    // MARK: - Initialization
    init(environment: APIEnvironment = Config.environment,
         session: URLSession = .shared,
         modelContext: ModelContext) {
        self.environment = environment
        self.session = session
        self.modelContext = modelContext
    }

    // MARK: - Public API
    func fetchVerse(_ reference: String,
                    bibleId: String? = nil) async throws -> VerseResult

    func clearExpiredCache()

    // MARK: - Private Methods
    private func checkCache(reference: String, bibleId: String) -> CachedVerse?
    private func buildAPIURL(reference: String, bibleId: String) -> URL?
    private func makeAPIRequest(_ url: URL) async throws -> Data
    private func parseResponse(_ data: Data) throws -> VerseResult
    private func cacheResult(_ result: VerseResult, bibleId: String)
}
```

**Design Decisions:**
- Dependency injection (session, environment, modelContext)
- SwiftData for persistent caching
- Cache expiration (24 hours)
- Singleton pattern for shared access
- Testable via dependency injection

### 4. Data Models

**API.Bible Response:**

```json
{
  "data": {
    "id": "JHN.3.16",
    "bibleId": "de4e12af7f28f599-02",
    "reference": "John 3:16",
    "content": "For God so loved the world, that he gave his only begotten Son...",
    "verseCount": 1
  }
}
```

**Response Model:**

```swift
struct APIBibleResponse: Decodable {
    let data: APIBibleVerse
}

struct APIBibleVerse: Decodable {
    let id: String
    let bibleId: String
    let reference: String
    let content: String
    let verseCount: Int?
}
```

**UI Model:**

```swift
struct VerseResult: Identifiable {
    let id = UUID()
    let reference: String
    let text: String
    let translation: String
}
```

**Mapping:**
```swift
VerseResult(
    reference: apiVerse.reference,
    text: apiVerse.content,
    translation: apiVerse.bibleId
)
```

### 5. Error Handling

**Error Types:**

```swift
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

**Error Handling Strategy:**
- Inline error messages (non-blocking)
- Retry button for failed requests
- User-friendly error descriptions
- Special handling for API key issues
- Preserve context (user stays in SearchView)

### 6. API Implementation

**fetchVerse Method Flow:**

1. **Validate API Key:**
   - Check Config.bibleAPIKey is not empty
   - Throw `.missingAPIKey` if missing

2. **Check Cache:**
   - Create cache key: `"{reference}-{bibleId}"`
   - Query SwiftData for cached result
   - Check expiration time
   - Return cached result if valid

3. **Build URL:**
   - Encode reference for URL safety
   - Construct API.Bible URL
   - Example: `https://api.scripture.api.bible/v1/bibles/{bibleId}/search?query={reference}`

4. **Make Request:**
   - Add Authorization header: `Bearer {API_KEY}`
   - Use `URLSession.data(from:)` with async/await
   - Automatic error throwing for network issues

5. **Validate Response:**
   - Check for HTTPURLResponse
   - Verify status code (200 = success, 401 = unauthorized, 404 = not found)
   - Throw appropriate APIError

6. **Decode Response:**
   - Use JSONDecoder
   - Parse API.Bible response structure
   - Map to VerseResult

7. **Cache & Return:**
   - Create CachedVerse model
   - Insert into modelContext
   - Save modelContext
   - Return result to caller

**Implementation:**

```swift
func fetchVerse(_ reference: String,
                bibleId: String? = nil) async throws -> VerseResult {
    // 1. Validate API key
    guard !Config.bibleAPIKey.isEmpty,
          Config.bibleAPIKey != "YOUR_API_KEY_HERE" else {
        throw APIError.missingAPIKey
    }

    let targetBibleId = bibleId ?? environment.defaultBibleId

    // 2. Check cache
    if let cached = checkCache(reference: reference, bibleId: targetBibleId) {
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
        let result = VerseResult(
            reference: apiResponse.data.reference,
            text: apiResponse.data.content,
            translation: apiResponse.data.bibleId
        )

        // 7. Cache & return
        cacheResult(result, bibleId: targetBibleId)
        return result

    } catch let error as APIError {
        throw error
    } catch let decodingError as DecodingError {
        throw APIError.decodingError(decodingError)
    } catch {
        throw APIError.networkError(error)
    }
}

private func cacheResult(_ result: VerseResult, bibleId: String) {
    let cached = CachedVerse(
        reference: result.reference,
        text: result.text,
        bibleId: bibleId
    )
    modelContext.insert(cached)
    try? modelContext.save()
}
```

### 7. SwiftData Container Setup

**App Entry Point:**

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

**Design Decisions:**
- Register all models in ModelContainer
- Inject modelContainer at app level
- Views access via `@Environment(\.modelContext)`
- Services receive modelContext via dependency injection

### 8. SearchView Integration

**State Management:**

```swift
import SwiftUI
import SwiftData

struct SearchView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var searchText = ""
    @State private var searchResults: [VerseResult] = []
    @State private var isLoading = false
    @State private var errorMessage: String?

    private var apiService: BibleAPIService {
        BibleAPIService.shared // or inject via init
    }
}
```

**Search Execution:**

```swift
private func performSearch() {
    guard !searchText.isEmpty else { return }

    isLoading = true
    errorMessage = nil

    Task {
        do {
            let result = try await apiService.fetchVerse(searchText)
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

**UI States:**

```swift
var body: some View {
    // ... search input ...

    if isLoading {
        ProgressView("Searching...")
            .padding()
    } else if let error = errorMessage {
        VStack(spacing: 16) {
            Image(systemName: "exclamationmark.triangle")
                .font(.largeTitle)
                .foregroundColor(.orange)

            Text(error)
                .multilineTextAlignment(.center)
                .foregroundColor(.secondary)

            Button("Try Again") {
                performSearch()
            }
            .buttonStyle(.bordered)
        }
        .padding()
    } else if searchResults.isEmpty && !searchText.isEmpty {
        EmptySearchView()
    } else if !searchResults.isEmpty {
        List(searchResults) { result in
            VerseResultRow(verse: result)
        }
    } else {
        SearchTipsView()
    }
}
```

## API.Bible Integration Details

### Base URL
```
https://api.scripture.api.bible/v1
```

### Authentication
```
Authorization: Bearer {API_KEY}
```

### Endpoints Used

**Get Verse by Reference:**
```
GET /v1/bibles/{bibleId}/search?query={reference}
```

**Response:**
```json
{
  "data": {
    "verses": [
      {
        "id": "JHN.3.16",
        "bibleId": "de4e12af7f28f599-02",
        "reference": "John 3:16",
        "content": "For God so loved the world..."
      }
    ]
  }
}
```

### Default Bible ID
```
de4e12af7f28f599-02  // King James Version (KJV)
```

## Caching Strategy

### SwiftData-Based Cache

**Implementation:**
- Persistent cache across app launches
- TTL-based expiration (24 hours)
- Automatic cleanup of expired entries
- Works offline after first fetch

**Cache Model:**
```swift
@Model
final class CachedVerse {
    @Attribute(.unique) var cacheKey: String
    var reference: String
    var text: String
    var bibleId: String
    var cachedAt: Date
    var expiresAt: Date
}
```

**Cache Cleanup:**
```swift
func clearExpiredCache() {
    let now = Date()
    let descriptor = FetchDescriptor<CachedVerse>(
        predicate: #Predicate { $0.expiresAt < now }
    )

    do {
        let expired = try modelContext.fetch(descriptor)
        expired.forEach { modelContext.delete($0) }
        try modelContext.save()
    } catch {
        print("Failed to clear expired cache: \(error)")
    }
}
```

**Benefits:**
- Works offline after first fetch
- Reduces data usage
- Faster app restart
- Reduces API calls

## Testing Strategy

### Unit Tests

**BibleAPIService Tests:**

1. **Successful API Call**
   - Mock URLSession with successful response
   - Verify correct VerseResult returned
   - Verify result cached in SwiftData

2. **Error Cases**
   - Test 404 (not found)
   - Test 401 (unauthorized)
   - Test 500 (server error)
   - Test network error
   - Test missing API key
   - Verify correct APIError thrown

3. **Caching Behavior**
   - Test cache hit (no network call)
   - Test cache miss (network call made)
   - Test cache expiration
   - Test cache clear

4. **API Key Validation**
   - Test missing API key
   - Test default placeholder key

**Mock URLProtocol:**
```swift
class MockURLProtocol: URLProtocol {
    static var mockData: Data?
    static var mockResponse: URLResponse?
    static var mockError: Error?

    // Override URLProtocol methods
}
```

**SwiftData Testing:**
```swift
@MainActor
class BibleAPIServiceTests: XCTestCase {
    var modelContainer: ModelContainer!
    var modelContext: ModelContext!
    var apiService: BibleAPIService!

    override func setUp() async throws {
        modelContainer = try ModelContainer(
            for: CachedVerse.self,
            configurations: ModelConfiguration(isStoredInMemoryOnly: true)
        )
        modelContext = modelContainer.mainContext
        apiService = BibleAPIService(modelContext: modelContext)
    }
}
```

### UI Tests

1. **Search Flow**
   - Enter reference
   - Tap search
   - Verify results appear

2. **Error State**
   - Trigger error (mock network failure)
   - Verify error message displays
   - Tap retry button
   - Verify new request made

3. **Loading State**
   - Start search
   - Verify loading spinner appears
   - Wait for completion
   - Verify loading spinner disappears

4. **Offline Mode**
   - Fetch verse (populates cache)
   - Disable network
   - Search same verse
   - Verify cached result shows

## Implementation Plan

### Phase 1: SwiftData Setup
1. Create SwiftData models (JournalEntry, FavoriteVerse, CachedVerse)
2. Update FaithDiveApp with ModelContainer
3. Test data persistence
4. Write SwiftData unit tests

### Phase 2: Configuration
1. Create Config.swift with API key
2. Create Config.example.swift for documentation
3. Update .gitignore to exclude Config.swift
4. Add setup instructions to README

### Phase 3: API Service
1. Create APIError enum
2. Implement BibleAPIService class
3. Add API.Bible integration
4. Add SwiftData caching
5. Write unit tests

### Phase 4: SearchView Integration
1. Update SearchView state
2. Implement performSearch()
3. Add loading UI
4. Add error UI with retry
5. Test end-to-end

### Phase 5: Migration
1. Migrate from UserDefaults to SwiftData for journal entries
2. Update DataManager to use ModelContext
3. Update all views to use SwiftData
4. Test data persistence

### Phase 6: Polish
1. Add empty states
2. Add search tips
3. Handle edge cases
4. Performance testing
5. Cache cleanup on app launch

## Success Criteria

✅ **Must Have:**
- [ ] Config.swift created with API key setup
- [ ] SwiftData models created and tested
- [ ] Reference search works (e.g., "John 3:16")
- [ ] Loading state displays during API call
- [ ] Error states show user-friendly messages
- [ ] Retry button works after errors
- [ ] Results display correctly
- [ ] SwiftData cache speeds up repeated searches
- [ ] Offline mode works with cached verses
- [ ] Unit tests pass (80%+ coverage)
- [ ] Journal entries persist with SwiftData
- [ ] Favorites persist with SwiftData

✅ **Nice to Have:**
- [ ] Smooth animations between states
- [ ] Empty state with helpful tips
- [ ] Keyboard shortcuts (Return to search)
- [ ] Cache cleanup on app launch

## Risks & Mitigations

| Risk | Impact | Mitigation |
|------|--------|------------|
| API key exposed in app | Medium | Document risk, consider backend later |
| API.Bible rate limits | Medium | Cache aggressively, show friendly errors |
| Network issues | Medium | SwiftData cache + offline messaging |
| SwiftData migration complexity | Medium | Test thoroughly, provide rollback |
| iOS 17+ requirement | Low | Document clearly, modern features worth it |

## Migration from UserDefaults

**Current State:**
- DataManager uses UserDefaults for journal entries
- Simple JSON encoding/decoding

**Migration Steps:**
1. Create SwiftData models matching UserDefaults structure
2. Create migration function to read UserDefaults and populate SwiftData
3. Update DataManager to use ModelContext instead of UserDefaults
4. Test migration with sample data
5. Add migration on first launch (version flag)

**Migration Code:**
```swift
func migrateFromUserDefaults(to modelContext: ModelContext) {
    // Read existing journal entries from UserDefaults
    guard let data = UserDefaults.standard.data(forKey: "journalEntries"),
          let oldEntries = try? JSONDecoder().decode([OldJournalEntry].self, from: data) else {
        return
    }

    // Create SwiftData models
    for oldEntry in oldEntries {
        let newEntry = JournalEntry(
            reference: oldEntry.reference,
            verseText: oldEntry.verseText,
            notes: oldEntry.notes,
            bookName: oldEntry.bookName
        )
        modelContext.insert(newEntry)
    }

    try? modelContext.save()

    // Mark migration complete
    UserDefaults.standard.set(true, forKey: "migrated_to_swiftdata")
}
```

## Future Enhancements

### Keyword Search
- Add endpoint: `GET /v1/bibles/{bibleId}/search?query={keyword}`
- Update SearchView for search type toggle
- Similar error handling and caching

### Multiple Translations
- Add translation picker to SearchView
- Store user's preferred translation
- Update cache key to include translation

### Advanced Caching
- Pre-fetch popular verses
- Cache search history
- Implement cache size limits
- Add cache statistics

### iCloud Sync
- Use CloudKit with SwiftData
- Sync journal entries across devices
- Conflict resolution strategy

---

**Approved by:** User
**Ready for Implementation:** Yes
**Next Steps:** Use superpowers:writing-plans to create detailed implementation plan
