# Lispea Codebase Summary

## Overview

**Total Lines of Code:** 4,443 LOC
**Total Files:** 20 Swift files
**Architecture:** MVVM + Services
**Primary Framework:** Swift Package Manager (SPM)

---

## Directory Structure & File Purposes

```
Sources/Lispea/
├── App/                          # Application entry point & lifecycle
│   ├── main.swift                (31 LOC)  — NSApplication setup, menu bar initialization
│   └── LispeaApp.swift    (307 LOC) — AppDelegate, lifecycle events, permission handling
│
├── Services/                     # Backend business logic layer
│   ├── CaptureService.swift      (63 LOC)  — ScreenCaptureKit region selection, bitmap capture
│   ├── EscapeKeyService.swift    (244 LOC) — ESC key listener, popover close detection
│   ├── GlobalMouseService.swift  (97 LOC)  — Global mouse event monitoring
│   ├── HotKeyService.swift       (191 LOC) — Carbon API global hotkey registration & callbacks
│   ├── LogService.swift          (43 LOC)  — Application logging infrastructure
│   ├── OCRService.swift          (82 LOC)  — Vision Framework text extraction, language config
│   ├── SpeechService.swift       (123 LOC) — AVSpeechSynthesizer TTS, voice selection
│   ├── StatusBarManager.swift    (293 LOC) — NSStatusBar menu-bar icon, popover management
│   ├── TranslationProviders.swift(598 LOC) — MyMemory, LibreTranslate, Google, DeepL APIs
│   ├── TranslationService.swift  (127 LOC) — Provider orchestration, fallback logic, retry
│   └── [SUBTOTAL]               (1,359 LOC)
│
├── ViewModels/                   # State management (Combine)
│   ├── CaptureViewModel.swift    (211 LOC) — Capture flow state, selection coordinates
│   ├── HotKeyViewModel.swift     (33 LOC)  — Hotkey preference state
│   └── ResultViewModel.swift     (198 LOC) — OCR/translation result state, language prefs
│   └── [SUBTOTAL]               (442 LOC)
│
├── Views/                        # UI layer (SwiftUI + AppKit)
│   ├── CaptureOverlayViewController.swift (200 LOC) — Drag-to-select overlay window
│   ├── HotKeySettingsView.swift  (385 LOC) — Settings panel, hotkey customization
│   ├── LogView.swift             (76 LOC)  — Debug log display panel
│   ├── QuickNotificationView.swift(109 LOC) — Toast notification body (SwiftUI)
│   ├── QuickNotificationWindow.swift(101 LOC) — Toast window container (AppKit)
│   ├── ResultPopoverView.swift   (224 LOC) — OCR result display popover
│   ├── ResultWindow.swift        (39 LOC)  — Result window container
│   ├── TranslatorPopoverView.swift(549 LOC) — Main translator UI, input/output, controls
│   └── [SUBTOTAL]               (1,683 LOC)
│
└── Utilities/                    # Helper modules
    └── HotKeyManager.swift       (119 LOC) — Carbon API hotkey event wrappers
    └── [SUBTOTAL]               (119 LOC)

[GRAND TOTAL]                     (4,443 LOC)
```

---

## Module Responsibilities

### App Layer (`App/`)
**Responsibility:** Application initialization, lifecycle management, system permissions.

**Key Classes:**
- `LispeaApp` - AppDelegate, handles launch, permissions polling, system integration
- Entry point via `main.swift` - NSApplication configuration

**Key Outputs:**
- Menu-bar icon registration
- Permission status tracking
- App lifecycle events

---

### Services Layer (`Services/`)
**Responsibility:** Core business logic, external integrations, event handling.

| Service | Purpose | Dependencies |
|---------|---------|--------------|
| **CaptureService** | Screenshot capture via ScreenCaptureKit, bitmap export | ScreenCaptureKit, CoreGraphics |
| **EscapeKeyService** | Global ESC key listener, popover close detection | NSEvent monitoring |
| **GlobalMouseService** | Global mouse event monitoring for overlay positioning | NSEvent, NSScreen |
| **HotKeyService** | Global hotkey registration via Carbon API | Carbon, HotKeyManager |
| **LogService** | Application logging with timestamps | Foundation |
| **OCRService** | Vision Framework OCR, language config, text recognition | Vision, CoreImage |
| **SpeechService** | AVSpeechSynthesizer TTS with voice selection | AVFoundation |
| **StatusBarManager** | NSStatusBar menu-bar icon, popover lifecycle | AppKit, ViewModels |
| **TranslationProviders** | 4 translation provider implementations, HTTP requests | URLSession, Foundation |
| **TranslationService** | Provider orchestration, fallback logic, retry mechanism | TranslationProviders, LogService |

**Data Flow:**
```
CaptureService → OCRService → ResultViewModel
                           ↓
                  TranslationService → TranslatorPopoverView
                           ↓
                    (Provider fallback logic)
```

---

### ViewModels Layer (`ViewModels/`)
**Responsibility:** State management using Combine, bridge between UI and Services.

| ViewModel | Purpose | State Properties |
|-----------|---------|------------------|
| **CaptureViewModel** | Manages capture flow state | captureInProgress, selectedRect, capturedImage |
| **HotKeyViewModel** | Hotkey configuration preferences | captureHotkey, translateHotkey, settingsVisible |
| **ResultViewModel** | OCR/translation results, language selection | ocrText, translatedText, sourceLang, targetLang |

**Pattern:** Uses `@ObservedObject` and `@StateObject` for SwiftUI reactivity.

---

### Views Layer (`Views/`)
**Responsibility:** User interface rendering (SwiftUI + AppKit), user interaction handling.

| View | Type | Purpose |
|------|------|---------|
| **CaptureOverlayViewController** | AppKit NSViewController | Drag-to-select overlay, region highlighting |
| **HotKeySettingsView** | SwiftUI View | Settings panel, hotkey customization, language prefs |
| **LogView** | SwiftUI View | Debug log display, development tool |
| **QuickNotificationView** | SwiftUI View | Toast notification body |
| **QuickNotificationWindow** | AppKit NSWindow | Toast window container, positioning |
| **ResultPopoverView** | SwiftUI View | OCR result display, copy button |
| **ResultWindow** | AppKit NSWindow | Result window container |
| **TranslatorPopoverView** | SwiftUI View | Main translator interface, input/output controls |

**Key Interactions:**
- SwiftUI-AppKit interop via NSViewControllerRepresentable
- Menu-bar popover lifecycle
- Keyboard event handling

---

### Utilities Layer (`Utilities/`)
**Responsibility:** Low-level helpers and wrapper functions.

| Utility | Purpose |
|---------|---------|
| **HotKeyManager** | Carbon API event ID wrappers, hotkey registration helpers |

---

## Data Flow Architecture

### Capture → OCR → Translate → Display Pipeline

```
1. User presses Cmd+Ctrl+C
   ↓
2. HotKeyService detects hotkey event
   ↓
3. CaptureOverlayViewController shows drag overlay
   ↓
4. User drags to select region
   ↓
5. CaptureViewModel stores selectedRect
   ↓
6. CaptureService captures bitmap from screen region
   ↓
7. OCRService extracts text using Vision Framework
   ↓
8. ResultViewModel stores ocrText, sets sourceLang to "English"
   ↓
9. TranslationService orchestrates providers (fallback if needed)
   ↓
10. TranslatorPopoverView displays OCR + translated text
   ↓
11. User can copy, paste, adjust language, or use TTS
```

### Selected Text Translation Pipeline

```
1. User selects text in any app
   ↓
2. User presses Cmd+Shift+X
   ↓
3. HotKeyService detects hotkey, EscapeKeyService monitors for selection
   ↓
4. GlobalMouseService detects clipboard content
   ↓
5. ResultViewModel populates with selected text
   ↓
6. TranslationService translates automatically
   ↓
7. TranslatorPopoverView displays result
   ↓
8. Popover auto-closes after configured delay (default 10s)
```

---

## Translation Provider Fallback Logic

**Implementation:** `TranslationService.swift` orchestrates provider priority.

```
Request Translation:
  ↓
Try MyMemory (free, stable)
  ├─ Success? → Return result
  └─ Fail → Try next provider (retry up to 3 times)
      ↓
Try LibreTranslate (free, self-hostable)
  ├─ Success? → Return result
  └─ Fail → Try next provider (retry up to 3 times)
      ↓
Try Google Translate (fast, unofficial)
  ├─ Success? → Return result
  └─ Fail → Try next provider (retry up to 3 times)
      ↓
Try DeepL (premium, high quality)
  ├─ Success? → Return result
  └─ Fail → Notify user of translation error
```

**Retry Logic:** 3 automatic attempts per provider before moving to next.

---

## Key Design Patterns

### 1. MVVM (Model-View-ViewModel)
- **Models:** Not explicitly modeled; data lives in ViewModels and Services
- **Views:** SwiftUI views + AppKit controllers
- **ViewModels:** Combine publishers for reactive state

### 2. Service Locator
- Services are singleton instances managed by AppDelegate
- Injected into ViewModels and Views as needed

### 3. Factory Pattern
- TranslationProviders creates provider instances based on user config

### 4. Observer Pattern (Combine)
- ViewModels publish state changes
- SwiftUI views subscribe via @ObservedObject

### 5. Strategy Pattern
- Multiple translation provider implementations
- Transparent fallback strategy

---

## Dependencies

### System Frameworks
- **AppKit** - Menu-bar integration, window management, NSStatusBar
- **Vision** - OCR text recognition
- **Combine** - Reactive state management
- **CoreGraphics** - Image processing, screen capture
- **AVFoundation** - Text-to-speech synthesis
- **Carbon** - Global hotkey event handling (deprecated but functional)
- **Foundation** - Networking (URLSession), logging, data structures

### No External Package Dependencies
- Pure Swift Package Manager with framework dependencies only
- Reduces build complexity and security surface

---

## File Size Analysis

**Files Exceeding 300 LOC (Consider Splitting):**
- `TranslationProviders.swift` (598 LOC) - Contains 4 provider implementations
- `TranslatorPopoverView.swift` (549 LOC) - Main UI with multiple sub-controls
- `HotKeySettingsView.swift` (385 LOC) - Settings UI with all toggles/inputs

**Recommended Refactoring (Future):**
- Split TranslationProviders into separate files per provider
- Extract TranslatorPopoverView sub-components into separate views
- Consider breaking HotKeySettingsView into smaller sections

---

## Error Handling Strategy

### Translation Failures
- Logged to LogService
- User notified with in-app toast
- Automatic fallback to next provider
- Max 3 retries per provider

### Permission Failures
- AppDelegate detects missing permissions at launch
- Polling mechanism (3-minute timeout) to detect user grant
- UI prompts guide user to System Settings

### OCR Failures
- Vision Framework text recognition may return empty results
- App displays "No text detected" message
- User can retry capture

### Network Failures
- URLSession timeout: 10 seconds
- Fallback to next translation provider
- Offline translation not supported in current version

---

## Security Considerations

### Data Privacy
- No data collection or analytics
- No crash reporting services
- All text processing happens client-side
- No persistent text storage (except UserDefaults for API keys)

### Permissions
- **Screen Recording:** Justification - Required for screenshot OCR
- **Accessibility:** Justification - Required for Cmd+Shift+X (detect selected text)
- **Internet:** Justification - Required for translation APIs

### API Keys
- DeepL API key stored encrypted in UserDefaults
- User-provided only, never transmitted to third parties
- Cleared on app uninstall

---

## Performance Characteristics

| Operation | Target | Current |
|-----------|--------|---------|
| Hotkey Detection | <100ms | ~50ms |
| OCR Processing | <500ms | ~300-400ms |
| Translation | <2s | ~500ms-2s |
| UI Update | <100ms | ~50ms |
| App Launch | <2s | ~1-2s |
| Memory Footprint | <100MB | ~50-80MB |

---

## Testing Strategy (Current)

**Status:** Limited unit testing, mostly manual QA
- Hotkey event handling tested manually
- OCR accuracy tested against reference images
- Translation fallback logic manually verified
- TTS audio output tested across languages

**Recommended Future Coverage:**
- Unit tests for TranslationService fallback logic
- Mock tests for provider APIs
- UI snapshot tests for Views

---

## Build & Deployment

### Build Tools
- **Swift Compiler:** 5.9+
- **Package Manager:** Swift Package Manager
- **Distribution:** macOS `.app` bundle, `.dmg`, `.zip`

### Build Scripts
- `run-debug.sh` - Development build (clears cache, runs in debug mode)
- `build-release.sh` - Production build (creates `.app`, `.dmg`, `.zip`)

### Version Management
- Manual version bumps in Package.swift
- Semantic versioning (major.minor.patch)

---

## Document Control

- **Last Updated:** 2026-02-28
- **Author:** Lispea Development
- **Version:** 1.0
- **Status:** Active
