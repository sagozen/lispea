# Lispea Documentation

Welcome to the Lispea documentation suite. This directory contains comprehensive guides for understanding, developing, and maintaining the Lispea macOS screenshot translation application.

---

## Quick Start

### New to Lispea?
1. Start here: **[Project Overview & PDR](./project-overview-pdr.md)** — Understand the product vision, features, and requirements
2. Then read: **[Codebase Summary](./codebase-summary.md)** — Learn the structure and navigate the code
3. Finally: **[System Architecture](./system-architecture.md)** — See how everything connects

### Ready to Develop?
1. Read: **[Code Standards](./code-standards.md)** — Follow Swift conventions and patterns
2. Reference: **[System Architecture](./system-architecture.md)** — Understand component interactions
3. Check: **[Project Roadmap](./project-roadmap.md)** — Find what to work on

### Planning Features?
1. Check: **[Project Roadmap](./project-roadmap.md)** — See what's planned
2. Reference: **[Project Overview & PDR](./project-overview-pdr.md)** — Understand product constraints
3. Design: Use **[System Architecture](./system-architecture.md)** for integration points

---

## Documentation Files

| File | Purpose | Audience | Read Time |
|------|---------|----------|-----------|
| **[project-overview-pdr.md](./project-overview-pdr.md)** | Product vision, features, requirements, success metrics | Product Managers, Leads | 15 min |
| **[codebase-summary.md](./codebase-summary.md)** | Code structure, module breakdown, 4,443 LOC across 20 files | Developers, Architects | 20 min |
| **[code-standards.md](./code-standards.md)** | Swift conventions, patterns, best practices, code review checklist | All Developers | 25 min |
| **[system-architecture.md](./system-architecture.md)** | Architecture diagrams, data flows, component interactions | Architects, Senior Devs | 25 min |
| **[project-roadmap.md](./project-roadmap.md)** | Current status, future phases, milestones, risk assessment | Product Leads, Managers | 20 min |

**Total Reading Time:** ~105 minutes for complete understanding

---

## Key Information at a Glance

### Project Status
- **Current Version:** v2.1.1 (stable)
- **Platform:** macOS 12.0+
- **Language:** Swift 5.9+
- **Build System:** Swift Package Manager
- **Total LOC:** 4,443 across 20 files

### Architecture
- **Pattern:** MVVM + Services
- **Layers:** Views (SwiftUI/AppKit) → ViewModels (Combine) → Services → External APIs
- **Key Services:** 11 core services (translation, OCR, capture, TTS, hotkeys, etc.)
- **Translation Providers:** 4 (MyMemory, LibreTranslate, Google, DeepL) with auto-fallback

### Core Features
- ✅ Screenshot capture with OCR (English, Vietnamese)
- ✅ Instant translation (15+ languages)
- ✅ Text-to-speech (15+ languages)
- ✅ Custom hotkeys
- ✅ Selected text translation
- ✅ Dark mode support
- ✅ 100% privacy-focused (no data collection)

### Development Standards
- **File Size Limit:** 200 LOC per file (soft), 300 LOC (hard)
- **Naming:** PascalCase (types), camelCase (variables/functions)
- **Concurrency:** async/await (no completion handlers)
- **Error Handling:** Custom error enums with LocalizedError
- **State Management:** Combine publishers in ViewModels

---

## Common Tasks

### Adding a New Feature
1. Review feature scope in **[project-roadmap.md](./project-roadmap.md)**
2. Check design in **[system-architecture.md](./system-architecture.md)**
3. Follow **[code-standards.md](./code-standards.md)** during implementation
4. Test with **[code-standards.md](./code-standards.md)** test checklist

### Onboarding New Developer
1. **Day 1:** Read project-overview-pdr.md + codebase-summary.md
2. **Day 2:** Study code-standards.md + system-architecture.md
3. **Day 3:** Clone repo, run `./run-debug.sh`, explore Services/ directory
4. **Day 4:** Attempt small bug fix or documentation improvement

### Refactoring Code
1. Check current file sizes in **[codebase-summary.md](./codebase-summary.md)** (Files Exceeding 300 LOC section)
2. Review **[code-standards.md](./code-standards.md)** (File Organization & Sizing section)
3. Plan split using MARK sections and MVVM separation
4. Test against **[code-standards.md](./code-standards.md)** code review checklist

### Planning Release
1. Review **[project-roadmap.md](./project-roadmap.md)** for version schedule
2. Check completed features in **[project-roadmap.md](./project-roadmap.md)**
3. Verify success metrics in **[project-overview-pdr.md](./project-overview-pdr.md)**
4. Update **[project-roadmap.md](./project-roadmap.md)** version history

### Debugging Architecture Issues
1. Review **[system-architecture.md](./system-architecture.md)** data flow diagrams
2. Check service dependencies in **[codebase-summary.md](./codebase-summary.md)** (Module Responsibilities section)
3. Trace error handling in **[system-architecture.md](./system-architecture.md)** (Error Handling Architecture section)

---

## Document Maintenance

### When to Update Documentation

| Trigger | Document | Action |
|---------|----------|--------|
| New feature implemented | codebase-summary.md, project-roadmap.md | Add to features list, update LOC |
| Code pattern changes | code-standards.md | Update examples and guidelines |
| Architecture changes | system-architecture.md | Update diagrams and flows |
| New translation provider | codebase-summary.md, system-architecture.md | Add provider, update fallback logic |
| Bug discovered | system-architecture.md | Document in error handling section |
| Version released | project-roadmap.md | Move to completed, increment version |

### Review Cadence
- **Weekly:** Spot-check code-standards.md compliance during PR reviews
- **Monthly:** Update project-roadmap.md with progress
- **Quarterly:** Full docs audit for accuracy and relevance
- **Annually:** Strategy review for long-term roadmap alignment

---

## Related Files (Outside docs/)

| File | Purpose |
|------|---------|
| **README.md** | Quick start, feature overview, build instructions |
| **Package.swift** | Swift Package definition (dependencies, targets) |
| **run-debug.sh** | Development build script |
| **build-release.sh** | Production release build script |
| **Sources/Lispea/** | All Swift source code |

---

## FAQ

**Q: Where do I find information about X?**

- Architecture/design → [system-architecture.md](./system-architecture.md)
- Code structure → [codebase-summary.md](./codebase-summary.md)
- Coding rules → [code-standards.md](./code-standards.md)
- Product goals → [project-overview-pdr.md](./project-overview-pdr.md)
- Future plans → [project-roadmap.md](./project-roadmap.md)

**Q: How big is each file?**
- project-overview-pdr.md: 252 lines
- codebase-summary.md: 373 lines
- code-standards.md: 652 lines
- system-architecture.md: 773 lines
- project-roadmap.md: 356 lines
- **Total: 2,406 lines** (well organized, easy to navigate)

**Q: What's the recommended reading order?**
1. project-overview-pdr.md (get context)
2. codebase-summary.md (understand structure)
3. system-architecture.md (see interactions)
4. code-standards.md (learn to code)
5. project-roadmap.md (plan work)

**Q: Are there code examples?**
Yes! code-standards.md and system-architecture.md include extensive examples showing correct patterns and anti-patterns.

**Q: How often are these docs updated?**
- After major releases (version bump)
- When architecture changes
- When new code standards are adopted
- Quarterly full review
See project-roadmap.md for maintenance schedule.

---

## Contributing to Docs

### If You Find an Error
1. Open GitHub issue with title: `[Docs] {Filename}: {Issue}`
2. Cite the section and provide correction
3. PR welcome for simple fixes

### If You Have a Suggestion
1. Open GitHub discussion in Docs category
2. Propose change and rationale
3. Team will review and decide

### If You Want to Add More Docs
Suggested future additions (in priority order):
1. **Deployment Guide** — Build, release, distribution (needed for v2.2)
2. **Testing Guide** — Unit test examples and coverage targets (needed at >50% coverage)
3. **Design Guidelines** — UI/UX patterns and asset specs (needed for v3.0)
4. **Debugging Guide** — Common issues and solutions (anytime)
5. **API Documentation** — Detailed provider specs (needed for custom providers)

---

## Credits

**Documentation Created:** 2026-02-28
**By:** Lispea Development Team
**Version:** 1.0

This documentation suite is maintained as a living document and evolves with the project.

---

## Contact & Support

- **GitHub Issues:** [Report bugs or request features](https://github.com/sagozen/lispea/issues)
- **GitHub Discussions:** [Ask questions or suggest improvements](https://github.com/sagozen/lispea/discussions)
- **Email:** hello@sagozen.digital
- **Sponsors:** [GitHub Sponsors](https://github.com/sponsors/sagozen)

---

**Last Updated:** 2026-02-28
**Status:** Active & Maintained
