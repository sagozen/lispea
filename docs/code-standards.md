# Lispea Code Standards & Development Guidelines

## Overview

This document establishes Swift coding conventions, architectural patterns, and quality standards for the Lispea project. All contributors must follow these guidelines to maintain consistency, readability, and maintainability.

---

## Swift Language Standards

### 1. Naming Conventions

#### Types (Classes, Structs, Enums, Protocols)
- **Convention:** PascalCase
- **Example:** `TranslationService`, `CaptureViewModel`, `ResultWindow`
- **Rule:** Always capitalize first letter; describe the entity's role

#### Variables & Properties
- **Convention:** camelCase
- **Example:** `sourceLanguage`, `translatedText`, `isCapturing`
- **Rule:** Start lowercase; use descriptive names; avoid single-letter variables

#### Functions & Methods
- **Convention:** camelCase, verb-first for actions
- **Example:** `captureScreenRegion()`, `translateText()`, `stopPlayback()`
- **Rule:** Action methods start with verbs (get, set, fetch, submit, etc.)

#### Constants
- **Convention:** camelCase (no SCREAMING_SNAKE_CASE)
- **Example:** `let defaultLanguage = "English"`, `let apiTimeout = 10.0`
- **Rule:** Immutable values use camelCase like variables

#### Enum Cases
- **Convention:** camelCase
- **Example:** `case myMemory`, `case librTranslate`, `case deepL`
- **Rule:** Associated values and raw values use appropriate types

### 2. Code Formatting

#### Indentation
- **Standard:** 4 spaces (no tabs)
- **Consistency:** Xcode default formatting with Editor > Unindent Text

#### Line Length
- **Soft Limit:** 100 characters
- **Hard Limit:** 120 characters (absolute max)
- **Exception:** URLs and string literals may exceed if breaking would reduce clarity

#### Braces & Blocks
```swift
// Preferred: Opening brace on same line
if condition {
    statement()
}

// Preferred: Closure parameters
viewModel.$translatedText
    .debounce(for: .milliseconds(300), scheduler: DispatchQueue.main)
    .assign(to: &$results)

// Avoid: Unnecessary braces
if condition { statement() }  // Only if single line and very simple
```

#### Spacing
- One blank line between methods in a class/struct
- Two blank lines between logical sections (marked with `// MARK:`)
- No trailing whitespace

### 3. Comments & Documentation

#### Single-Line Comments
```swift
// Explanation of why, not what (code is obvious)
let timeout = 10  // seconds
```

#### Multi-Line Comments
```swift
/*
 Fallback order for translation providers:
 1. MyMemory (most stable)
 2. LibreTranslate (self-hostable)
 3. Google Translate (fast)
 4. DeepL (highest quality)
 */
```

#### MARK Sections
```swift
class TranslationService {
    // MARK: - Properties
    var providers: [TranslationProvider] = []

    // MARK: - Initialization
    init() { }

    // MARK: - Translation Methods
    func translateText(_ text: String) { }

    // MARK: - Provider Fallback
    private func tryNextProvider() { }
}
```

#### Documentation Comments (SwiftUI, Public APIs)
```swift
/// Captures a screen region and extracts text using OCR.
/// - Parameters:
///   - rect: The rectangular region to capture
/// - Returns: Extracted text with confidence scores
/// - Throws: CaptureError if screen recording permission missing
func captureAndExtract(rect: CGRect) throws -> [TextBlock] {
    // Implementation
}
```

---

## Architectural Patterns

### 1. MVVM Architecture

#### Model Layer
- Data structures representing domain concepts
- No UI logic; pure data containers
- Lightweight property accessors

```swift
struct TranslationResult {
    let original: String
    let translated: String
    let sourceLang: String
    let targetLang: String
    let provider: String
}
```

#### ViewModel Layer
- State management via Combine publishers
- Business logic coordination
- No direct UI rendering

```swift
class ResultViewModel: ObservableObject {
    @Published var ocrText: String = ""
    @Published var translatedText: String = ""
    @Published var sourceLang: String = "English"

    func translate() {
        // Coordinate services, update @Published properties
    }
}
```

#### View Layer
- SwiftUI Views and AppKit ViewControllers
- Declarative UI; responds to ViewModel changes
- Minimal logic; delegates to ViewModel

```swift
struct TranslatorPopoverView: View {
    @ObservedObject var viewModel: ResultViewModel

    var body: some View {
        VStack {
            TextField("Original", text: $viewModel.ocrText)
            Text(viewModel.translatedText)
        }
    }
}
```

### 2. Service Layer Pattern

#### Characteristics
- Singleton-per-service (stateless or lightweight state)
- Single responsibility (one service = one domain)
- Public interface; private implementation

```swift
final class TranslationService {
    static let shared = TranslationService()

    private let providers: [TranslationProvider]
    private let logger = LogService.shared

    private init() {
        self.providers = [
            MyMemoryProvider(),
            LibreTranslateProvider(),
            GoogleTranslateProvider(),
            DeepLProvider()
        ]
    }

    func translate(text: String, from: String, to: String) async throws -> String {
        // Fallback logic
    }
}
```

### 3. Error Handling Strategy

#### Custom Errors
```swift
enum TranslationError: LocalizedError {
    case noProvidersAvailable
    case networkError(URLError)
    case invalidResponse
    case decodingError

    var errorDescription: String? {
        switch self {
        case .noProvidersAvailable:
            return "No translation providers available"
        case .networkError(let error):
            return "Network error: \(error.localizedDescription)"
        case .invalidResponse:
            return "Invalid response from translation provider"
        case .decodingError:
            return "Failed to parse translation response"
        }
    }
}
```

#### Error Handling Pattern
```swift
do {
    let result = try await translationService.translate(text, from: source, to: target)
    await MainActor.run {
        self.translatedText = result
    }
} catch is TranslationError {
    logger.error("Translation failed: \(error)")
    // Show user-friendly message
    await MainActor.run {
        self.showErrorNotification("Translation failed. Retrying...")
    }
    // Trigger fallback or retry
} catch {
    logger.error("Unexpected error: \(error)")
}
```

### 4. Async/Await Concurrency

#### Functions with Network I/O
```swift
func fetchTranslation(text: String) async throws -> String {
    let url = URL(string: "https://api.example.com/translate")!
    let request = URLRequest(url: url)

    let (data, response) = try await URLSession.shared.data(for: request)

    guard let httpResponse = response as? HTTPURLResponse,
          httpResponse.statusCode == 200 else {
        throw TranslationError.invalidResponse
    }

    return try JSONDecoder().decode(String.self, from: data)
}
```

#### Main Thread Updates
```swift
// Use @MainActor for ViewModels
@MainActor
class ResultViewModel: ObservableObject {
    @Published var translatedText: String = ""
}

// Or explicitly dispatch to main thread
async {
    let result = try await service.translate(text)
    await MainActor.run {
        self.translatedText = result
    }
}
```

---

## File Organization & Sizing

### File Structure Rules

#### Size Limits
- **Target:** 200 lines of code (LOC) per file
- **Hard Limit:** 300 LOC without justification
- **Exception:** Generated files, UI components with inline closures

#### Organization Within Files
1. **MARK: - Properties** - All stored/computed properties
2. **MARK: - Initialization** - Initializers
3. **MARK: - Public Methods** - Primary API
4. **MARK: - Private Methods** - Internal helpers

#### When to Split Files

**Example: TranslationProviders.swift (598 LOC)**
Current state: Contains 4 provider implementations in one file.

**Recommended Future Structure:**
```
Services/
├── TranslationService.swift       (120 LOC) — Orchestration & fallback
├── TranslationProvider.swift      (30 LOC)  — Protocol definition
├── Providers/
│   ├── MyMemoryProvider.swift     (80 LOC)
│   ├── LibreTranslateProvider.swift(100 LOC)
│   ├── GoogleTranslateProvider.swift(100 LOC)
│   └── DeepLProvider.swift        (100 LOC)
```

---

## Combine & Reactive Patterns

### Publishers in ViewModels
```swift
class CaptureViewModel: ObservableObject {
    @Published var isCapturing: Bool = false
    @Published var selectedRect: CGRect = .zero
    @Published var capturedImage: NSImage?

    func startCapture() {
        self.isCapturing = true
        // Trigger CaptureService
    }
}
```

### Subscriber in Views
```swift
struct CaptureView: View {
    @ObservedObject var viewModel: CaptureViewModel

    var body: some View {
        if viewModel.isCapturing {
            CaptureOverlay(rect: $viewModel.selectedRect)
        }
    }
}
```

### Debouncing Real-Time Inputs
```swift
@Published var searchText: String = ""
@Published var results: [TranslationResult] = []

init() {
    $searchText
        .debounce(for: .milliseconds(300), scheduler: DispatchQueue.main)
        .removeDuplicates()
        .sink { [weak self] text in
            self?.translateText(text)
        }
        .store(in: &cancellables)
}
```

---

## Memory Management

### Weak References in Closures
```swift
// Avoid retain cycles with weak self
let cancellable = publisher
    .sink { [weak self] value in
        self?.updateUI(value)
    }
```

### Manual Cancellation
```swift
class Service {
    private var cancellables = Set<AnyCancellable>()

    func startListening() {
        publisher
            .sink { [weak self] value in
                self?.handle(value)
            }
            .store(in: &cancellables)
    }

    deinit {
        cancellables.removeAll()  // Explicit cleanup
    }
}
```

### Avoiding Strong Reference Cycles
```swift
// ❌ Avoid: Strong cycle (AppDelegate → ViewModel → AppDelegate)
class AppDelegate: NSApplicationDelegate {
    let viewModel = ResultViewModel(delegate: self)
}

// ✅ Prefer: Weak delegate reference
class ResultViewModel {
    weak var delegate: ResultDelegate?
}
```

---

## AppKit & SwiftUI Interop

### Hosting SwiftUI in AppKit
```swift
import SwiftUI
import AppKit

let hostingController = NSHostingController(rootView: MySwiftUIView())
window.contentViewController = hostingController
```

### Bridging AppKit to SwiftUI
```swift
struct TranslatorPopoverRepresentable: NSViewControllerRepresentable {
    func makeNSViewController(context: Context) -> NSViewController {
        let controller = TranslatorViewController()
        return controller
    }

    func updateNSViewController(_ controller: NSViewController, context: Context) {
        // Update on state changes
    }
}
```

---

## Testing Strategy

### Unit Test File Naming
```
Sources/Lispea/Services/TranslationService.swift
Tests/TranslationServiceTests.swift  (or TranslationService+Tests.swift)
```

### Mock Objects for Testing
```swift
protocol TranslationProvider {
    func translate(_ text: String, from: String, to: String) async throws -> String
}

class MockTranslationProvider: TranslationProvider {
    var shouldFail = false

    func translate(_ text: String, from: String, to: String) async throws -> String {
        if shouldFail {
            throw TranslationError.networkError(URLError(.networkConnectionLost))
        }
        return "Mock translation of: \(text)"
    }
}
```

### Testing Async Code
```swift
func testTranslationFallback() async throws {
    let service = TranslationService()
    let result = try await service.translate("Hello", from: "en", to: "vi")
    XCTAssertFalse(result.isEmpty)
}
```

---

## Performance Guidelines

### Avoid Heavy Operations on Main Thread
```swift
// ❌ Bad: Heavy computation on main thread
@MainActor
func processImage(_ image: NSImage) {
    let processed = expensiveFilter(image)  // Blocks UI
    self.image = processed
}

// ✅ Good: Compute off-main, update on-main
func processImage(_ image: NSImage) {
    Task {
        let processed = await expensiveFilter(image)
        await MainActor.run {
            self.image = processed
        }
    }
}
```

### Network Timeouts
```swift
let configuration = URLSessionConfiguration.default
configuration.timeoutIntervalForRequest = 10.0  // seconds
configuration.timeoutIntervalForResource = 30.0  // seconds
let session = URLSession(configuration: configuration)
```

### Caching Strategies
```swift
// Simple memory cache for translations
private var translationCache: [String: String] = [:]

func translate(_ text: String) async throws -> String {
    let cacheKey = "\(text)_\(sourceLang)_\(targetLang)"

    if let cached = translationCache[cacheKey] {
        return cached
    }

    let result = try await service.translate(text)
    translationCache[cacheKey] = result
    return result
}
```

---

## Security Best Practices

### Sensitive Data Handling
```swift
// Store API keys securely
import Security

func storeAPIKey(_ key: String, for service: String) {
    let data = key.data(using: .utf8)!
    let query = [kSecClass: kSecClassGenericPassword,
                 kSecAttrAccount: service,
                 kSecValueData: data] as [String: Any]
    SecItemAdd(query as CFDictionary, nil)
}

func retrieveAPIKey(for service: String) -> String? {
    let query = [kSecClass: kSecClassGenericPassword,
                 kSecAttrAccount: service,
                 kSecReturnData: true] as [String: Any]
    var result: AnyObject?
    SecItemCopyMatching(query as CFDictionary, &result)
    return (result as? Data).flatMap { String(data: $0, encoding: .utf8) }
}
```

### Input Validation
```swift
func validateInput(_ text: String) throws -> String {
    let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)

    guard !trimmed.isEmpty else {
        throw ValidationError.emptyInput
    }

    guard trimmed.count <= 5000 else {
        throw ValidationError.inputTooLong
    }

    return trimmed
}
```

---

## Documentation Standards

### Code Comments Philosophy
- **Why, Not What:** Comments explain reasoning, not obvious code
- **Avoid Redundancy:** Don't comment self-documenting code
- **Update on Changes:** Keep comments in sync with code

```swift
// ❌ Bad: Redundant comment
let count = items.count  // Get the count of items

// ✅ Good: Explains reasoning
// We limit to 100 items to avoid performance degradation
let count = min(items.count, 100)
```

### Documenting Complex Logic
```swift
/// Attempts translation using multiple providers in priority order.
/// Falls back to next provider if current fails (max 3 retries per provider).
/// - Parameters:
///   - text: Text to translate (max 5000 characters)
///   - from: Source language code (e.g., "en", "vi")
///   - to: Target language code (e.g., "en", "vi")
/// - Returns: Translated text
/// - Throws: TranslationError if all providers fail
func translate(text: String, from: String, to: String) async throws -> String
```

---

## Code Review Checklist

Before submitting a pull request, verify:

- [ ] Code follows naming conventions (PascalCase types, camelCase variables)
- [ ] File size is under 300 LOC (justify if exceeding)
- [ ] All error cases handled with try/catch or throws
- [ ] MARK sections organize code logically
- [ ] Async/await used instead of completion handlers
- [ ] No retain cycles in closures
- [ ] Main thread updates via @MainActor or MainActor.run
- [ ] Comments explain "why", not "what"
- [ ] No hardcoded strings (use constants or localization)
- [ ] Tests pass and cover happy path + error cases
- [ ] No sensitive data logged or committed

---

## Prohibited Practices

| Practice | Reason | Alternative |
|----------|--------|-------------|
| Completion handlers | Callback hell, error-prone | Use async/await |
| `DispatchQueue.main.async` callbacks | Hard to track execution | Use @MainActor or MainActor.run |
| Global variables | Side effects, hard to test | Use singletons or dependency injection |
| Force unwrapping (!) | Crashes on nil | Use optional binding or nil coalescing |
| Try? everywhere | Silently ignores errors | Handle errors explicitly with do/catch |
| Single-letter variables | Confusing, hard to search | Use descriptive names (text, index, etc.) |

---

## Version Control Standards

### Commit Messages
- **Format:** `type: brief description` (e.g., `feat: add screenshot OCR`)
- **Length:** First line ≤ 50 characters
- **Body:** Wrapped at 72 characters, explains "why"
- **Types:** feat, fix, refactor, test, docs, chore

### Branch Naming
- Feature: `feature/short-description`
- Bug fix: `fix/short-description`
- Refactor: `refactor/short-description`
- Example: `feature/multi-provider-translation`

---

## Document Control

- **Last Updated:** 2026-02-28
- **Version:** 1.0
- **Maintainer:** Lispea Development Team
- **Status:** Active
