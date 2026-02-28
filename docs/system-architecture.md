# Lispea System Architecture

## Overview

Lispea is built on a layered MVVM + Services architecture. The system separates concerns into distinct layers:
- **Presentation Layer** (Views) - SwiftUI + AppKit UI
- **Logic Layer** (ViewModels + Services) - State management and business logic
- **Integration Layer** (Utilities) - System API wrappers

This document describes the architecture, component interactions, and data flow.

---

## Architectural Layers

```
┌─────────────────────────────────────────────────┐
│              PRESENTATION LAYER                 │
│  (SwiftUI Views + AppKit ViewControllers)      │
│  • TranslatorPopoverView      • CaptureOverlay  │
│  • HotKeySettingsView         • ResultWindow    │
│  • QuickNotificationView      • LogView         │
└────────┬────────────────────────────┬───────────┘
         │                            │
         │ ViewModel Bindings        │ Menu-bar
         │ (@ObservedObject)         │ Integration
         │                            │
┌────────▼────────────────────────────▼───────────┐
│               LOGIC LAYER                        │
│  ┌─────────────────────────────────────────┐   │
│  │         ViewModels (Combine)             │   │
│  │  • CaptureViewModel                     │   │
│  │  • ResultViewModel                      │   │
│  │  • HotKeyViewModel                      │   │
│  └─────────────────────────────────────────┘   │
└────────┬──────────────────────────┬─────────────┘
         │                          │
         │ Service Calls           │
         │ (Task.detached)         │
         │                          │
┌────────▼──────────────────────────▼─────────────┐
│            SERVICES LAYER                        │
│  ┌──────────────────────────────────────────┐  │
│  │  Core Services                           │  │
│  │  • TranslationService    • OCRService    │  │
│  │  • CaptureService        • SpeechService │  │
│  │  • LogService            • StatusBarMgr  │  │
│  │  • HotKeyService         • EscapeKeySvc  │  │
│  │  • GlobalMouseService                    │  │
│  └──────────────────────────────────────────┘  │
└────────┬──────────────────────────┬─────────────┘
         │                          │
         │ Provider Selection      │ System APIs
         │ (Fallback Logic)         │
         │                          │
┌────────▼──────────────────────────▼─────────────┐
│        TRANSLATION PROVIDERS & UTILITIES         │
│  ┌──────────────────────────────────────────┐  │
│  │  Providers                               │  │
│  │  • MyMemoryProvider                      │  │
│  │  • LibreTranslateProvider                │  │
│  │  • GoogleTranslateProvider               │  │
│  │  • DeepLProvider                         │  │
│  └──────────────────────────────────────────┘  │
│  ┌──────────────────────────────────────────┐  │
│  │  Utilities                               │  │
│  │  • HotKeyManager (Carbon API)            │  │
│  └──────────────────────────────────────────┘  │
└────────┬──────────────────────────┬─────────────┘
         │                          │
         │ HTTP Requests           │ System Events
         │ (URLSession)             │
         │                          │
┌────────▼──────────────────────────▼─────────────┐
│         EXTERNAL SYSTEMS & FRAMEWORKS            │
│  ┌──────────────────────────────────────────┐  │
│  │  Translation APIs                        │  │
│  │  • MyMemory.translated.net               │  │
│  │  • LibreTranslate                        │  │
│  │  • Google Translate                      │  │
│  │  • DeepL                                 │  │
│  └──────────────────────────────────────────┘  │
│  ┌──────────────────────────────────────────┐  │
│  │  System Frameworks                       │  │
│  │  • Vision (OCR)                          │  │
│  │  • ScreenCaptureKit (Screenshot)         │  │
│  │  • AVFoundation (TTS)                    │  │
│  │  • Carbon API (Global Hotkeys)           │  │
│  │  • AppKit (Menu-bar)                     │  │
│  └──────────────────────────────────────────┘  │
└──────────────────────────────────────────────────┘
```

---

## Component Interaction Diagram

### Capture → OCR → Translate → Display

```
┌──────────────────────────────────────────────────────────────┐
│ User Action: Press Cmd+Ctrl+C                                │
└────────────────────┬─────────────────────────────────────────┘
                     │
                     ▼
            ┌─────────────────────┐
            │  HotKeyService      │ (Carbon API listener)
            │  detectHotKeyEvent()│
            └────────────┬────────┘
                         │
                         ▼
         ┌───────────────────────────────┐
         │ CaptureViewModel              │
         │ isCapturing = true            │
         │ notifyViewsOfCaptureStart()   │
         └────────────┬──────────────────┘
                      │
                      ▼
      ┌───────────────────────────────────────┐
      │ CaptureOverlayViewController (AppKit)  │
      │ Shows transparent overlay with cursor │
      │ Monitors mouse drag to selectedRect   │
      └────────────┬────────────────────────┘
                   │
                   ▼
        User drags to select region
               ▲        │
               │        ▼
     Region stored  CaptureService
     in selectedRect  captureScreenRegion(rect)
                      │
                      ▼
         ┌──────────────────────────┐
         │ ScreenCaptureKit         │
         │ Captures bitmap from rect│
         └────────────┬─────────────┘
                      │
                      ▼
      ┌───────────────────────────────────┐
      │ ResultViewModel                   │
      │ capturedImage = bitmap            │
      │ sourceLang = "English" (default)  │
      └────────────┬──────────────────────┘
                   │
                   ▼
       ┌───────────────────────────┐
       │ OCRService                │
       │ extractText(image)        │
       │ Language: English, VN     │
       └────────────┬──────────────┘
                    │
                    ▼
       ┌───────────────────────────┐
       │ Vision Framework          │
       │ VNRecognizeTextRequest   │
       │ Detects text blocks      │
       └────────────┬──────────────┘
                    │
                    ▼
      ┌──────────────────────────────┐
      │ ResultViewModel              │
      │ ocrText = extracted text     │
      │ Notifies TranslatorPopover   │
      └────────────┬─────────────────┘
                   │
                   ▼
    ┌──────────────────────────────────────┐
    │ TranslationService                   │
    │ translate(text, "English", targetLang)
    │ Provider: MyMemory (primary)         │
    └────────────┬──────────────────────┬──┘
                 │                      │
         Success │              Failure │
                 │                      ▼
                 │          ┌────────────────────────┐
                 │          │ Try LibreTranslate     │
                 │          │ (fallback provider 2)  │
                 │          └────────┬───────────────┘
                 │                   │
                 │          Success? ▼
                 │                 │
                 │                 ├─ Yes → [Continue below]
                 │                 │
                 │                 └─ No → Try Google (provider 3)
                 │                          → Try DeepL (provider 4)
                 │
                 ▼
    ┌──────────────────────────────────┐
    │ ResultViewModel                  │
    │ translatedText = result          │
    │ Notifies TranslatorPopoverView   │
    └────────────┬─────────────────────┘
                 │
                 ▼
    ┌──────────────────────────────────┐
    │ TranslatorPopoverView (SwiftUI)  │
    │ Displays OCR + Translation       │
    │ Shows speaker icon (TTS)         │
    │ Shows copy button                │
    │ Auto-closes after delay          │
    └────────────┬─────────────────────┘
                 │
       User clicks speaker? ▼
                 │
                 ▼
    ┌──────────────────────────────┐
    │ SpeechService                │
    │ synthesize(translatedText)   │
    │ Voice: selected language     │
    └────────────┬─────────────────┘
                 │
                 ▼
    ┌──────────────────────────────┐
    │ AVSpeechSynthesizer          │
    │ Plays audio to speakers      │
    └──────────────────────────────┘
```

---

## Translation Provider Fallback Logic

```
┌────────────────────────────────────────────────────────────┐
│ TranslationService.translate(text, from, to)               │
└────────────┬───────────────────────────────────────────────┘
             │
             ▼
    ┌────────────────────────┐
    │ Initialize Provider    │
    │ Provider #1: MyMemory  │
    │ Retry Count: 0         │
    └────────────┬───────────┘
                 │
     ┌───────────▼────────────┐
     │ Attempt Translation    │
     │ URLSession.data()      │
     │ Timeout: 10s           │
     └───────────┬────────────┘
                 │
         ┌───────┴──────────┐
         │                  │
    Success           Error/Timeout
         │                  │
         │                  ▼
         │         ┌─────────────────┐
         │         │ Retry Count++   │
         │         │ Count < 3?      │
         │         └────┬────────┬───┘
         │              │        │
         │            Yes       No
         │              │        │
         │              │        ▼
         │              ▼   ┌─────────────────┐
         │         Retry #  │ Next Provider   │
         │         (same)   │ Provider #2: LT │
         │              │   └────┬────────────┘
         │              │        │
         │              └────┬───┘
         │                   │
         │         ┌─────────▼──────────┐
         │         │ All providers tried│
         │         │ but all failed?    │
         │         └────┬────────┬──────┘
         │              │        │
         │            No        Yes
         │              │        │
         ▼              ▼        ▼
    Return Result   Loop   Throw Error
    Success!        Back   (NoProviders)
                    to     │
                    P#2    ▼
                    (or User sees
                     P#3,  notification:
                     P#4)  "Translation
                           failed"
```

---

## Service Dependencies & Data Flow

### Translation Request Flow

```
┌──────────────────────────────┐
│ ResultViewModel              │
│ translate(sourceText)        │
└──────────────┬───────────────┘
               │
               ▼
        ┌────────────────────────────┐
        │ TranslationService.shared  │
        │ translate(text, from, to)  │
        └──────────┬─────────────────┘
                   │
         ┌─────────┴─────────────────┐
         │                           │
         ▼                           ▼
    ┌──────────────────┐    ┌──────────────────┐
    │ MyMemoryProvider │    │ HTTPRequest via  │
    │ .translate()     │    │ URLSession       │
    └────────┬─────────┘    └────────┬─────────┘
             │                       │
             ▼                       ▼
    Parse Response          Decode JSON
             │                │
             ▼                ▼
    ┌──────────────────────────────┐
    │ LogService.debug()           │
    │ (Log translation result)     │
    └──────────────┬───────────────┘
                   │
                   ▼
    ┌──────────────────────────────┐
    │ ResultViewModel              │
    │ @Published translatedText    │
    │ Notifies View of change      │
    └──────────────┬───────────────┘
                   │
                   ▼
    ┌──────────────────────────────┐
    │ TranslatorPopoverView        │
    │ Re-renders with new text     │
    └──────────────────────────────┘
```

---

## State Management Flow

### Combine Publisher Chain

```
┌──────────────────────────┐
│ ResultViewModel          │
├──────────────────────────┤
│ @Published var ocrText   │ ◄─ User edits text in TextField
│ @Published var sourceLang│ ◄─ User selects language
│ @Published var targetLang│ ◄─ User swaps languages
└──────────┬───────────────┘
           │
           ▼
    ┌──────────────────────┐
    │ $ocrText Publisher   │
    │ .debounce(300ms)     │
    │ .removeDuplicates()  │
    └──────────┬───────────┘
               │
               ▼
    ┌──────────────────────────────┐
    │ Task.detached {              │
    │   await translate()          │
    │ }                            │
    └──────────┬───────────────────┘
               │
               ▼
    ┌──────────────────────────────┐
    │ ResultViewModel              │
    │ @Published translatedText    │
    │ [Updated with result]        │
    └──────────┬───────────────────┘
               │
               ▼
    ┌──────────────────────────────┐
    │ SwiftUI View                 │
    │ @ObservedObject viewModel    │
    │ body re-computes             │
    └──────────────────────────────┘
```

---

## Global Event Handling

### Hotkey Detection Loop

```
┌────────────────────────────────────┐
│ LispeaApp (AppDelegate)     │
│ applicationDidFinishLaunching()    │
└──────────────┬─────────────────────┘
               │
               ▼
    ┌──────────────────────────────┐
    │ HotKeyService.shared         │
    │ registerGlobalHotkey(        │
    │   keyCode: 8,  // Cmd+Ctrl+C │
    │   modifiers: .command+ctrl   │
    │ )                            │
    └──────────────┬───────────────┘
                   │
                   ▼
    ┌──────────────────────────────┐
    │ HotKeyManager.register()     │
    │ Carbon API EventHandler setup│
    │ Installs global event hook   │
    └──────────────┬───────────────┘
                   │
     ┌─────────────┴──────────────┐
     │                            │
     ▼                            ▼
┌─────────────────┐        ┌──────────────────┐
│ User presses    │        │ Global hooked,   │
│ Cmd+Ctrl+C      │        │ waiting for      │
│ (even in other  │        │ user interaction │
│ app)            │        │ [idle]           │
└────────┬────────┘        └──────────────────┘
         │
         ▼
    ┌──────────────────────────────┐
    │ Carbon EventHandler callback  │
    │ (eventMonitor fires)         │
    └──────────────┬───────────────┘
                   │
                   ▼
    ┌──────────────────────────────┐
    │ HotKeyService               │
    │ notifyHotKeyPressed(.ocr)   │
    └──────────────┬───────────────┘
                   │
                   ▼
    ┌──────────────────────────────┐
    │ CaptureViewModel             │
    │ isCapturing = true           │
    │ Show overlay                 │
    └──────────────────────────────┘
```

### Escape Key Monitoring

```
┌──────────────────────────────────┐
│ EscapeKeyService.shared          │
│ startMonitoring()                │
└──────────┬──────────────────────┘
           │
   ┌───────┴──────────┐
   │                  │
   ▼                  ▼
┌─────────┐    ┌────────────────────┐
│ ESC     │    │ Translate Hotkey   │
│ pressed │    │ (Cmd+Shift+X)      │
└────┬────┘    │ detected           │
     │         └────────┬───────────┘
     │                  │
     ▼                  ▼
Close/Cancel      Extract selected
popover or        text from
capture overlay   clipboard

     │                  │
     └────────┬─────────┘
              │
              ▼
    ┌──────────────────────┐
    │ EscapeKeyService     │
    │ notify listeners     │
    └──────────────────────┘
```

---

## Permission Handling Flow

```
┌────────────────────────────────────────┐
│ LispeaApp.applicationDidFinish()│
└──────────────┬───────────────────────┘
               │
               ▼
    ┌──────────────────────────────────┐
    │ Check permissions:               │
    │ • Screen Recording (capture)     │
    │ • Accessibility (Cmd+Shift+X)    │
    └──────────────┬────────────────────┘
                   │
        ┌──────────┴──────────┐
        │                     │
    Missing?              Granted
        │                     │
        ▼                     ▼
    Start Polling         Start Services
    (3-minute timeout)    (HotKey, TTS, etc)
        │                     │
        ▼                     ▼
    Show Notification   User can interact
    "Grant permission"  with app fully
        │
        │ (user grants in System Settings)
        ▼
    Re-check permissions
        │
        ├─ All granted? → Start Services
        └─ Denied? → Disable capture feature
```

---

## Memory & Lifecycle Management

### Service Lifecycle (Singletons)

```
┌──────────────────────────────────────┐
│ LispeaApp (AppDelegate)       │
│ Singleton lifetimespan               │
└──────────────┬───────────────────────┘
               │ applicationDidFinish
               ▼
    ┌────────────────────────────────┐
    │ Create Service Singletons:     │
    │ • HotKeyService.shared         │
    │ • TranslationService.shared    │
    │ • OCRService.shared            │
    │ • SpeechService.shared         │
    │ • LogService.shared            │
    │ • StatusBarManager.shared      │
    └────────────────────────────────┘
               │
        ┌──────┴──────┐
        │             │
        ▼             ▼
    Services    App Running
    initialized [User uses app]
               │
               ├─ Hotkey fired → Capture/Translate
               ├─ Settings changed → UserDefaults
               ├─ Translation done → Memory cache
               │
               ▼
        ┌──────────────────────────┐
        │ App quits                │
        │ (Cmd+Q or Force Quit)    │
        └────────────┬─────────────┘
                     │
                     ▼
        ┌──────────────────────────┐
        │ Singletons deallocated   │
        │ Memory freed             │
        │ UserDefaults auto-saved  │
        └──────────────────────────┘
```

---

## Data Models & Structures

### Key Data Types

```swift
// OCR Result
struct TextBlock {
    let text: String
    let confidence: Float
    let boundingBox: CGRect
}

// Translation Result
struct TranslationResult {
    let original: String
    let translated: String
    let sourceLang: String
    let targetLang: String
    let provider: String
    let timestamp: Date
}

// Hotkey Configuration
struct HotKey {
    let keyCode: UInt32
    let modifiers: NSEvent.ModifierFlags
    let action: HotKeyAction
}

enum HotKeyAction {
    case capture
    case translateSelection
    case closePopover
}

// Speech Configuration
struct SpeechConfig {
    let language: String
    let rate: Float
    let volume: Float
}
```

---

## Error Handling Architecture

### Error Categories

```
TranslationError
├── noProvidersAvailable
├── networkError(URLError)
├── invalidResponse
├── decodingError
├── rateLimitExceeded
└── invalidAPIKey

CaptureError
├── screenRecordingDenied
├── noScreenAvailable
└── captureTimeout

OCRError
├── noTextDetected
├── languageNotSupported
└── processingTimeout

HotKeyError
├── invalidKeyCode
├── carbonAPIError
└── registrationFailed
```

### Error Handling Strategy

```
┌─────────────────────────────────┐
│ Error occurs in Service         │
└──────────────┬──────────────────┘
               │
               ▼
    ┌──────────────────────────────┐
    │ LogService.error()           │
    │ (Log error details)          │
    └──────────────┬───────────────┘
                   │
                   ▼
    ┌──────────────────────────────┐
    │ Determine if recoverable     │
    └──────────┬────────────────────┘
               │
        ┌──────┴──────┐
        │             │
    Recoverable  Terminal
        │             │
        ▼             ▼
    Retry        Show Error
    logic        Notification
        │             │
        ▼             ▼
    Try again    Suggest action
    or try next  (check settings,
    provider     grant permission)
```

---

## Performance Optimization Points

### Debouncing Real-Time Input
```
User types in TextField
         │
         ▼
    300ms debounce
    (collect user input)
         │
         ▼
    Only when user stops typing
    trigger translation
    (avoids 1 request per keystroke)
```

### OCR Caching
```
Same image?
         │
    ┌────┴────┐
    │          │
   Yes        No
    │          │
    ▼          ▼
  Cache    Fresh OCR
  hit      extraction
```

### Translation Caching
```
Same text + same language pair?
         │
    ┌────┴────┐
    │          │
   Yes        No
    │          │
    ▼          ▼
  Cache    API request
  hit      + cache result
```

---

## Threading & Concurrency Model

### Main Thread (UI Updates)
```
@MainActor
class ResultViewModel: ObservableObject {
    @Published var translatedText: String  // Updates trigger UI re-render
}
```

### Background Threads (Heavy Operations)
```
Task.detached { [weak self] in
    // Network request on background thread
    let result = try await translationService.translate(text)

    // Update UI back on main thread
    await MainActor.run {
        self?.translatedText = result
    }
}
```

### Hotkey Detection (Global Event Loop)
```
Carbon API provides system-level event monitoring
(runs even when app is backgrounded)
```

---

## External Integration Points

### Translation APIs
- **MyMemory:** HTTP POST, 500 char limit, free tier
- **LibreTranslate:** HTTP POST, 50,000 char limit, self-hosted option
- **Google Translate:** Reverse-engineered endpoint (unofficial)
- **DeepL:** HTTP POST, 50,000 char limit, API key required

### System Integration
- **Accessibility API:** Detect selected text for Cmd+Shift+X
- **Carbon API:** Global hotkey registration
- **ScreenCaptureKit:** Capture specific screen region
- **Vision Framework:** OCR text recognition
- **AVSpeechSynthesizer:** TTS audio playback
- **AppKit NSStatusBar:** Menu-bar icon
- **UserDefaults:** Persistent settings storage

---

## Scalability Considerations

### Horizontal (Supporting More Users)
- Stateless service design (no user-specific state on device)
- Translation APIs are cloud-based (scale independently)
- Each user instance runs independently

### Vertical (Larger Text, More Languages)
- Translation providers have size limits (5K-50K chars)
- OCR performance degrades with larger images
- Consider splitting long text into chunks for fallback providers

### Provider Fallback Resilience
- 4 providers + retry logic ensures 99.5% availability
- Adds latency trade-off when primary fails
- Can be optimized with provider response time profiling

---

## Document Control

- **Last Updated:** 2026-02-28
- **Version:** 1.0
- **Maintainer:** Lispea Development Team
- **Status:** Active
