# FaithDive iOS

Native iOS app for Faith Dive - Personal Bible study and journaling.

## Project Structure

```
FaithDive/
├── Sources/
│   └── FaithDive/
│       ├── FaithDiveApp.swift       # Main app entry point
│       ├── ContentView.swift        # Tab bar navigation
│       ├── Views/
│       │   ├── SearchView.swift     # Bible search
│       │   ├── JournalView.swift    # Journal entries list
│       │   ├── JournalDetailView.swift
│       │   ├── AddJournalEntryView.swift
│       │   ├── FavoritesView.swift  # Saved verses
│       │   └── SettingsView.swift   # App settings
│       ├── Models/
│       │   └── Models.swift         # Data models
│       └── Managers/
│           └── DataManager.swift    # Data persistence
└── Package.swift
```

## Features

### ✅ Implemented
- Tab-based navigation (Search, Journal, Favorites, Settings)
- Journal entry creation and management
- Favorites management
- Data persistence with UserDefaults
- Export/Import functionality
- Dark mode support
- Customizable font size
- Multiple Bible translations

### 🚧 TODO - API Integration
- Connect to Bible API (API.Bible)
- Implement reference search
- Implement keyword search
- Add loading states
- Add error handling
- Cache API responses

### 🚧 TODO - Enhancements
- Add search history
- Implement verse sharing
- Add reading plans
- Offline mode improvements
- CloudKit sync (optional)
- Widget support
- Siri shortcuts

## Requirements

- iOS 16.0+
- Xcode 15.0+
- Swift 6.2+

## Setup

### Option 1: Open in Xcode (Recommended)

Since you don't have full Xcode installed currently, you'll need to:

1. **Install Xcode** from the Mac App Store
2. **Open the project**:
   ```bash
   open Package.swift
   ```
   Or drag the `iOS` folder into Xcode

3. **Set up API Key**:
   - Create a `Config.swift` file
   - Add your API.Bible key:
   ```swift
   enum Config {
       static let bibleAPIKey = "your-api-key-here"
   }
   ```

### Option 2: Build from Command Line

```bash
# Build the project
swift build

# Run tests (once added)
swift test
```

### Option 3: Create Xcode Project

To create a proper `.xcodeproj`:

```bash
# Install if needed
brew install xcodegen

# Create project configuration
# Then run
xcodegen generate
```

## Development Notes

### Architecture

- **SwiftUI** for all UI components
- **MVVM** pattern with `@StateObject` and `@EnvironmentObject`
- **UserDefaults** for local data storage
- **Async/await** for API calls (TODO)

### Data Flow

```
View → DataManager → UserDefaults
  ↓         ↓
Models ← API Service (TODO)
```

### Next Steps

1. **API Integration**
   - Create `BibleAPIService.swift`
   - Add network layer
   - Implement search functions
   - Add Combine publishers

2. **UI Polish**
   - Add animations
   - Improve empty states
   - Add pull-to-refresh
   - Better error messages

3. **Testing**
   - Unit tests for DataManager
   - Unit tests for API service
   - UI tests for critical flows

## Differences from Web Version

| Feature | Web | iOS |
|---------|-----|-----|
| **UI Framework** | Vanilla JS | SwiftUI |
| **Storage** | localStorage (sql.js) | UserDefaults |
| **Navigation** | Single page + hash routing | TabView + NavigationStack |
| **Styling** | CSS | SwiftUI modifiers |
| **Offline** | Service Worker | Native + URLCache |
| **Installation** | PWA | App Store |

## API Service Implementation

Here's how to add the Bible API service:

```swift
// TODO: Create Services/BibleAPIService.swift
import Foundation

class BibleAPIService {
    private let baseURL = "http://localhost:3000/api"

    func searchVerse(_ reference: String) async throws -> VerseResult {
        // Implement API call
    }

    func searchKeyword(_ keyword: String) async throws -> [VerseResult] {
        // Implement API call
    }
}
```

## Contributing

This iOS app mirrors the web version's functionality. When adding features:

1. Keep parity with web features
2. Follow SwiftUI best practices
3. Maintain offline-first approach
4. Preserve user privacy (local-only data)

## License

Same as the main Faith Dive project.

---

**Created:** 2025-12-22
**Status:** Initial setup complete, API integration pending
