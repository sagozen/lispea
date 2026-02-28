# Lispea Project Overview & Product Development Requirements

## Executive Summary

**Lispea** is a lightweight, privacy-first macOS menu-bar application that enables instant screenshot translation using OCR and multi-provider translation APIs. Launch with a hotkey, capture any region, extract text, translate automatically, and copy results—all with zero user tracking or data collection.

**Version:** v2.1.1
**Platform:** macOS 12.0+
**Language:** Swift 5.9+
**Build:** Swift Package Manager

---

## Product Vision

Empower non-English speakers and polyglots to translate visual content instantly without switching windows, using a simple hotkey and a single-purpose, distraction-free interface.

---

## Target Users

1. **Language Learners** - Students, researchers, and professionals translating foreign language materials
2. **Polyglots & Translators** - Quick reference tool for verifying terminology or content in other languages
3. **Content Creators** - Rapidly translate captions, subtitles, or UI text during content production
4. **Privacy-Conscious Users** - Developers and security-minded individuals who prefer client-side processing
5. **macOS Power Users** - Developers and professionals who value keyboard shortcuts and menu-bar efficiency

---

## Core Features

### 1. Screenshot Capture & OCR
- Hotkey-triggered region selection (`Cmd+Ctrl+C`)
- Vision Framework text extraction (English, Vietnamese)
- Confidence scoring per text block
- Instant result display in floating popover

### 2. Multi-Provider Translation
- **4 Translation Engines:** MyMemory, LibreTranslate, Google Translate, DeepL
- **Automatic Fallback:** Seamless provider switching on failure
- **Retry Logic:** 3 automatic attempts per request
- **Language Support:** 15+ languages (English, Vietnamese, Spanish, French, German, Italian, Portuguese, Russian, Japanese, Korean, Chinese, Thai, Arabic, Hindi, Indonesian)

### 3. Selected Text Translation
- Hotkey detection for user-highlighted text (`Cmd+Shift+X`)
- Accessibility API integration for clipboard extraction
- Auto-display in Translator popover

### 4. Text-to-Speech (TTS)
- Native AVSpeechSynthesizer (macOS native voices)
- 15+ language voices with automatic pronunciation optimization
- Adjustable speech speed (word vs. sentence optimization)
- Play/Pause/Stop controls in UI

### 5. Translator Popover (Main Interface)
- Real-time translation as-you-type
- Language swap in one click
- Copy to clipboard button
- Paste from clipboard button
- Translation history display
- Custom language selection
- Full dark mode support

### 6. Customizable Hotkeys & Settings
- User-configurable capture hotkey
- User-configurable translate hotkey
- Custom ESC key behavior
- Auto-close popover delay (1-3600 seconds, default 10s)
- DeepL API key configuration
- Persistent UserDefaults storage

---

## Non-Functional Requirements

### Performance
| Metric | Target |
|--------|--------|
| OCR Processing | < 500ms |
| Translation | 500ms - 2s |
| UI Response | < 100ms |
| Memory Usage | 50-100 MB |
| App Launch | ~1-2 seconds |

### Scalability & Capacity
- Support 15+ languages
- Handle 4 concurrent translation providers
- Support unlimited translations per session (bounded by available memory)
- Resilient to API failures via fallback logic

### Reliability
- 99.5% uptime (subject to translation API availability)
- Auto-fallback to alternative providers on failure
- Graceful error handling with user-friendly notifications
- Persistent settings recovery on app restart

### Security & Privacy
- **100% Client-Side Processing** - No server storage or data collection
- **No User Tracking** - No analytics, no telemetry
- **Public APIs Only** - All external requests use public endpoints
- **Optional Authentication** - DeepL API key stored encrypted in UserDefaults
- **Accessibility Compliance** - Secure Accessibility API usage for text extraction

### Compatibility
- **OS:** macOS 12.0 (Monterey) or later
- **Processor:** Apple Silicon recommended (Intel untested)
- **Memory:** Minimum 50 MB available
- **Disk Space:** ~20 MB application size

### Maintainability
- MVVM architectural pattern for clear separation of concerns
- Service-oriented design for modularity
- Comprehensive error handling with logging
- Self-documenting code with clear naming conventions
- Modularized files (target: 200 LOC per file)

---

## Key Design Decisions

### Architecture: MVVM + Services
- **Views** (SwiftUI + AppKit) - UI rendering and user interaction
- **ViewModels** (Combine) - State management and business logic
- **Services** - Reusable backend logic (translation, OCR, hotkeys, TTS)
- **Utilities** - Helper functions (Carbon API wrappers, managers)

**Rationale:** Clear separation enables independent testing, feature isolation, and easy refactoring.

### Multi-Provider Translation with Fallback
- **Priority Order:** MyMemory → LibreTranslate → Google Translate → DeepL
- **Rationale:** MyMemory is most stable and free; providers offer different strengths; fallback ensures service resilience

### Persistent State (UserDefaults)
- Hotkey preferences, language selections, API keys stored locally
- **Rationale:** Fast, simple, sufficient for user settings without server overhead

### Global Hotkeys via Carbon API
- Lower-level than NSEvent for reliable background listening
- **Rationale:** Works when app is in background or other apps are focused

---

## Success Metrics

### User Adoption
- ✅ Download count
- ✅ GitHub star/fork counts
- ✅ Community engagement (issues, discussions)

### Feature Completeness
- ✅ All hotkeys functional
- ✅ All 4 translation providers operational
- ✅ TTS working in 15+ languages
- ✅ Settings persisted correctly

### Quality & Stability
- ✅ <1% crash rate
- ✅ Translation success rate >95%
- ✅ OCR accuracy >85%
- ✅ Zero data breaches or privacy incidents

### Performance
- ✅ App launch <2 seconds
- ✅ OCR processing <500ms
- ✅ Translation delivery <2 seconds
- ✅ Memory footprint <100 MB

---

## Future Roadmap (Beyond v2.1.1)

### Short Term (v2.2.x)
- [ ] Drag-and-drop image translation
- [ ] Keyboard shortcut customization UI improvements
- [ ] Translation history persistence

### Medium Term (v3.0)
- [ ] Clipboard monitoring (optional)
- [ ] Batch screenshot translation
- [ ] Additional OCR language support (French, Spanish, etc.)
- [ ] Custom translation provider support

### Long Term
- [ ] Offline translation model (via Core ML)
- [ ] Browser extension for web content translation
- [ ] iOS companion app
- [ ] Collaborative translation sharing

---

## Constraints & Dependencies

### Technical Constraints
- **macOS Only:** Exclusive to Apple ecosystem; no Windows or Linux support
- **Internet Dependency:** Translation requires active internet (capture/OCR work offline)
- **Carbon API Deprecation Risk:** HotKey implementation uses Carbon API, which is deprecated (mitigation: monitor for macOS EOL)

### External Dependencies
- **MyMemory API:** Free tier, 500 character limit per request
- **LibreTranslate API:** Free tier or self-hosted option
- **Google Translate:** Reverse-engineered endpoint, not officially supported
- **DeepL API:** Optional, requires API key purchase

### Permissions
- **Screen Recording:** Required for screenshot capture
- **Accessibility:** Required for Cmd+Shift+X (selected text detection)

---

## Acceptance Criteria

### Functional
1. ✅ Hotkey `Cmd+Ctrl+C` triggers region capture without lag
2. ✅ OCR extracts text with >85% accuracy from screenshots
3. ✅ Translation appears in popover within 2 seconds
4. ✅ All 4 providers fail-over correctly
5. ✅ TTS plays audio in 15+ languages
6. ✅ Custom hotkeys persist across app restarts
7. ✅ Escape key closes popover / cancels capture

### Non-Functional
1. ✅ No crashes during normal operation
2. ✅ Memory usage stays <100 MB
3. ✅ CPU usage <5% when idle
4. ✅ Zero data collection or analytics
5. ✅ Privacy permissions are minimal and justified

### User Experience
1. ✅ First-time launch prompts for required permissions
2. ✅ Settings UI is intuitive and discoverable
3. ✅ Error messages are clear and actionable
4. ✅ Dark mode fully supported
5. ✅ Menu-bar icon always accessible

---

## Version History

| Version | Release Date | Key Changes |
|---------|--------------|-------------|
| v2.1.1  | 2024-11-15   | Polish, stability fixes |
| v2.0.0  | 2024-10-01   | Multi-provider translation, TTS, custom hotkeys |
| v1.0.0  | 2024-08-01   | Initial release: capture, OCR, basic translation |

---

## Document Control

- **Last Updated:** 2026-02-28
- **Owner:** Lispea Development Team
- **Version:** 1.0
- **Status:** Active
