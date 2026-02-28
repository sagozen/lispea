# Lispea Project Roadmap

## Current Status: v2.1.1 (Latest Stable Release)

**Release Date:** 2024-11-15
**Stability:** Production-ready
**User Base:** Open source, community-driven
**Maintenance Mode:** Active (bug fixes + minor improvements)

---

## Release Timeline

### v2.1.1 (Current) — November 2024
**Status:** ✅ Released & Stable

**Features Included:**
- ✅ Screenshot capture with region selection
- ✅ OCR text extraction (English, Vietnamese)
- ✅ 4 translation providers with auto-fallback (MyMemory, LibreTranslate, Google, DeepL)
- ✅ 15+ language support for translation
- ✅ Text-to-speech (15+ languages)
- ✅ Custom hotkey configuration
- ✅ Auto-close popover (configurable delay)
- ✅ Selected text translation (Cmd+Shift+X)
- ✅ Dark mode support
- ✅ Settings persistence (UserDefaults)
- ✅ Smart popover reuse
- ✅ Chinese OCR prioritization option

**Bug Fixes:**
- Fixed popover positioning on multi-monitor setups
- Improved OCR accuracy for small text
- Resolved memory leaks in hotkey listener
- Fixed crash when translation API timeout

**Known Limitations:**
- [ ] No offline translation support
- [ ] OCR limited to English & Vietnamese
- [ ] Carbon API (deprecated, but functional on macOS 12+)
- [ ] Intel Mac support untested (Apple Silicon only)

---

## Future Roadmap

### Phase 1: v2.2.x — Short-Term Improvements (Q2 2026)

**Goal:** Enhance usability and reliability without major refactoring.

#### Planned Features

| Feature | Priority | Description | Effort |
|---------|----------|-------------|--------|
| **Clipboard History** | Medium | Translate from clipboard history | 2 days |
| **Drag-and-Drop Images** | Medium | Drag images directly onto popover to OCR | 3 days |
| **Better Error Messages** | High | User-friendly error notifications | 1 day |
| **Keyboard Shortcuts UI** | Medium | Visual keyboard customization in settings | 2 days |
| **Translation Memory** | Low | Save recent translations for quick access | 2 days |
| **Batch Screenshot Translation** | Low | Translate multiple images in sequence | 3 days |

#### Bug Fixes & Refinement
- [ ] Improve OCR accuracy for handwriting
- [ ] Fix edge cases in multi-monitor setups
- [ ] Reduce memory footprint to <50 MB
- [ ] Optimize translation latency (target: <1s)
- [ ] Better handling of special characters in OCR

#### Success Metrics
- Download count increases by 50%
- User issues resolved within 1 week
- Crash rate remains <1%
- Translation success rate >95%

---

### Phase 2: v3.0 — Mid-Term Expansion (Q4 2026)

**Goal:** Add significant features while maintaining simplicity.

#### Planned Features

| Feature | Priority | Description | Effort |
|---------|----------|-------------|--------|
| **Offline Translation** | High | Core ML model for common languages | 4 weeks |
| **Extended OCR Languages** | High | Add French, Spanish, German, Japanese | 3 weeks |
| **Clipboard Monitor** | Medium | Optional background clipboard monitoring | 2 weeks |
| **Translation API Management** | Medium | User-provided API keys for all providers | 1 week |
| **Export/Import Settings** | Low | Backup and restore settings | 1 week |
| **Batch PDF Translation** | Low | Translate PDFs in bulk | 3 weeks |
| **Custom Translation Provider** | Low | Allow users to add custom API endpoints | 2 weeks |

#### Architecture Improvements
- [ ] Modularize TranslationProviders.swift (split into per-provider files)
- [ ] Extract TranslatorPopoverView into smaller sub-components
- [ ] Add comprehensive unit tests (target: >80% coverage)
- [ ] Migrate from Carbon API to newer hotkey framework (if available)
- [ ] Implement provider response time profiling

#### Success Metrics
- Support 10+ OCR languages
- Offline translation works for 3+ languages
- User satisfaction score >4.5/5 stars
- Community contributions increase

---

### Phase 3: v4.0 — Long-Term Vision (2027)

**Goal:** Establish Lispea as essential translation tool for macOS ecosystem.

#### Planned Features

| Feature | Priority | Description | Effort |
|----------|----------|-------------|--------|
| **Browser Extension** | High | Translate web content directly | 6 weeks |
| **iOS Companion App** | High | Unified translation across Apple devices | 10 weeks |
| **AI-Powered Context** | Medium | Context-aware translation suggestions | 4 weeks |
| **Collaborative Translation** | Medium | Share translations with team members | 3 weeks |
| **Advanced OCR Models** | Medium | Specialized models for receipts, IDs, etc. | 4 weeks |
| **Translation Analytics** | Low | Track translation history and patterns | 2 weeks |

#### Ecosystem Integration
- [ ] iCloud sync for settings across devices
- [ ] Handoff support (start on Mac, continue on iPhone)
- [ ] Siri shortcuts for voice translation
- [ ] Spotlight integration for quick translation
- [ ] Look Up integration in system dictionary

#### Success Metrics
- 100K+ monthly active users
- Browser extension with 50K+ installs
- iOS app with 4.5+ star rating
- Become standard tool for polyglots

---

## Feature Backlog (Unscheduled)

These features are documented but not yet scheduled for implementation:

### User Experience
- [ ] Translation presets (e.g., "Business", "Casual", "Technical")
- [ ] Translation tone adjustment (formal, casual, technical)
- [ ] Multiple translation comparison view
- [ ] Translation confidence indicators
- [ ] Reading time estimates for translations

### Advanced Features
- [ ] Machine translation fine-tuning (learn user preferences)
- [ ] Glossary management (custom terminology)
- [ ] Video subtitle translation
- [ ] Real-time conversation translation (voice to text)
- [ ] OCR confidence scoring UI

### Integration & APIs
- [ ] Zapier integration for workflow automation
- [ ] Google Docs add-on
- [ ] Microsoft Office plugin
- [ ] Slack translation bot
- [ ] Custom webhook support

### Community & Monetization
- [ ] Community translation pairs (peer support)
- [ ] Translation bounties (crowdsourced improvement)
- [ ] Premium tier with advanced features (optional)
- [ ] Open API for third-party integrations

---

## Dependency & Constraint Updates

### macOS Compatibility
| Version | Support | Notes |
|---------|---------|-------|
| 12.0 (Monterey) | ✅ Current | Minimum supported version |
| 13.0 (Ventura) | ✅ Current | Recommended for users |
| 14.0 (Sonoma) | ✅ Current | Fully tested |
| 15.0 (Sequoia) | ✅ Current | Latest release |
| 16.0 (Future) | 🔄 TBD | Will support when released |

**Decision:** Support macOS 12+ for 2+ years minimum. Reassess annually.

### Swift & Framework Evolution
| Framework | Current | Status | Risk |
|-----------|---------|--------|------|
| Swift | 5.9+ | Stable | Low |
| AppKit | Current | Stable | Low |
| SwiftUI | Current | Evolving | Medium (breaking changes possible) |
| Carbon API | Deprecated | Functional | High (may be removed in future macOS) |
| Vision Framework | Stable | Improving | Low (enhancements only) |

**Mitigation for Carbon API:**
- Monitor macOS release notes annually
- Research alternative hotkey frameworks (e.g., NSEvent monitoring improvements)
- Plan migration if Carbon removed (estimated 3-5 years away)

### External API Dependencies

| Provider | Status | SLA | Fallback |
|----------|--------|-----|----------|
| MyMemory | ✅ Stable | 99% | LibreTranslate |
| LibreTranslate | ✅ Stable | 95% | Google Translate |
| Google Translate | ✅ Functional | Unknown | DeepL |
| DeepL | ✅ Premium | 99.9% | (none, final fallback) |

---

## Completed Features (v1.0 → v2.1.1)

### v1.0 (August 2024)
- ✅ Screenshot capture with region selection
- ✅ OCR text extraction (Vision Framework)
- ✅ Basic translation (MyMemory API)
- ✅ Menu-bar interface
- ✅ Translator popover

### v1.5 (September 2024)
- ✅ Add LibreTranslate provider
- ✅ Add Google Translate provider
- ✅ Provider fallback logic
- ✅ Retry mechanism (3 attempts)
- ✅ Selected text translation (Cmd+Shift+X)

### v2.0 (October 2024)
- ✅ Add DeepL provider with API key support
- ✅ Text-to-speech (AVSpeechSynthesizer)
- ✅ Custom hotkey configuration
- ✅ Settings panel (UI)
- ✅ Language persistence
- ✅ Auto-close popover (configurable)
- ✅ Dark mode support
- ✅ 15+ language support for translation

### v2.1 (November 2024)
- ✅ Smart popover reuse (no duplicate windows)
- ✅ Chinese OCR prioritization
- ✅ Memory optimization
- ✅ Bug fixes & stability improvements
- ✅ Improved error handling

### v2.1.1 (November 2024)
- ✅ Popover positioning fixes
- ✅ OCR accuracy improvements
- ✅ Memory leak resolution
- ✅ Translation timeout fixes

---

## Risk Assessment & Mitigation

### Technical Risks

| Risk | Likelihood | Impact | Mitigation |
|------|-----------|--------|-----------|
| **Carbon API removal** | Medium (3-5 years) | High | Research alternative frameworks now; plan migration |
| **OCR accuracy plateaus** | Medium | Medium | Investigate Core ML models; add user feedback loop |
| **API provider outages** | Low | Low | Fallback logic (4 providers); monitor SLAs |
| **macOS incompatibility** | Low | Medium | Test on latest OS beta; maintain 2-version support |
| **Regex engine changes** | Low | Low | Avoid regex; use standard string operations |

### Product Risks

| Risk | Likelihood | Impact | Mitigation |
|------|-----------|--------|-----------|
| **User adoption plateaus** | Medium | Medium | Improve UX; add new languages; market on forums |
| **Competing products emerge** | Medium | Medium | Stay focused on simplicity; respond to feedback |
| **Data privacy concerns** | Low | High | Emphasize no data collection; open-source codebase |
| **Free API sustainability** | Medium | Low | Diversify providers; consider paid tier (optional) |

---

## Success Metrics & KPIs

### Adoption Metrics
- [ ] GitHub stars: Target 5,000+ by v3.0
- [ ] Monthly downloads: Target 5,000+ by v3.0
- [ ] Community contributions: Target 20+ PRs by v3.0

### Quality Metrics
- [ ] Crash rate: Maintain <1%
- [ ] Translation success rate: Maintain >95%
- [ ] OCR accuracy: Improve from 85% to 90%+
- [ ] Mean response time: <1.5 seconds

### User Satisfaction
- [ ] GitHub issue resolution: <1 week average
- [ ] User rating: Maintain >4.5/5 stars
- [ ] Feature request response: Address within 2 weeks
- [ ] Community engagement: Weekly Discord/GitHub activity

---

## Milestone Schedule

### Short-Term (Next 6 Months)
- Q1 2026: v2.2.x (minor features, bug fixes)
- Q2 2026: Community gathering, feedback synthesis

### Medium-Term (6-12 Months)
- Q3 2026: v3.0 alpha (offline translation, extended OCR)
- Q4 2026: v3.0 release (stable, tested)

### Long-Term (12+ Months)
- 2027: v4.0 planning (browser extension, iOS app)
- 2027+: Ecosystem expansion

---

## Decision Log

### Decision: Stay macOS-Only (v1.0)
- **Rationale:** Limited resources; macOS users have unique translation needs
- **Impact:** Excludes Windows/Linux users but allows focused development
- **Revisit:** If community requests iOS app, assess after v3.0

### Decision: Multi-Provider Strategy (v1.5)
- **Rationale:** Avoid vendor lock-in; improve reliability
- **Impact:** Added complexity but increased resilience
- **Revisit:** Monitor provider SLAs; add more if needed

### Decision: Keep Offline Translation Out of v2 (v2.0)
- **Rationale:** Adds complexity; internet available for most users
- **Impact:** Allows faster releases; plan for v3.0
- **Revisit:** Implement Core ML models in v3.0

### Decision: No Subscription Model (v1.0+)
- **Rationale:** Align with open-source ethos; build user trust
- **Impact:** Rely on GitHub sponsors + community support
- **Revisit:** If funding needed, consider optional premium tier (not mandatory)

---

## Contributing & Community

### How to Influence Roadmap
1. **GitHub Issues:** Vote on feature requests (👍 emoji)
2. **GitHub Discussions:** Share ideas and use cases
3. **Pull Requests:** Contribute code for backlog items
4. **Sponsorships:** Support development via GitHub Sponsors

### Code of Conduct
- Respectful, inclusive community
- Focus on solving user problems
- Transparency in decision-making
- Open feedback loop with maintainers

---

## Document Control

- **Last Updated:** 2026-02-28
- **Version:** 1.0
- **Maintainer:** Lispea Development Team
- **Next Review:** 2026-05-28 (quarterly)
- **Status:** Active & Living Document
