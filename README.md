# Decision Maker

> **Think, compare, decide.**  
> A structured, criteria-based mobile decision-support application built with **Flutter**, **Dart**, and **SQLite** for **Arab Academy for Science, Technology and Maritime Transport (AASTMT)** — *Professional Training in Mobile Apps*.

---

## 1. Project Overview & Problem Statement

Everyday academic, career, and personal decisions (choosing a laptop, selecting a university major, comparing job offers, or planning a trip) require weighing multiple competing criteria. Simple pros-and-cons lists do not quantify how much each factor matters or explain why one option beats another.

**Decision Maker** solves this by guiding users through a structured weighted-matrix workflow:
1. Define the decision, category, options (minimum 2), and criteria with relative weights (1–100).
2. Rate every option against every criterion on a 0–10 scale with live score previews.
3. View ranked percentage results, tie detection, winning margin, and top weighted factor breakdown.
4. Save, revisit, favorite, edit, or complete decisions with full local **SQLite** persistence and per-user data isolation.

---

## 2. Features

- **Onboarding & Authentication**: Splash screen, 3-step walkthrough, Sign Up, Log In, persistent local session (`SharedPreferences`), Edit Profile (with duplicate-email protection), and offline Recovery-Keyword Password Reset.
- **Security**: Per-user 16-byte random salt + 10,000-iteration HMAC-SHA256 key stretching (`v2$<salt>$<hash>`) with constant-time comparison and automatic legacy hash migration.
- **Full Decision CRUD**: Create, edit, draft, complete, delete (with confirmation dialog), search, filter by status (`All`, `Draft`, `Active`, `Completed`), and star favorites.
- **Weighted Scoring Engine**: Pure deterministic engine calculating `Score = sum(rating * weight) / sum(weights)` (displayed as `0–100%`), with tie handling (`1e-6` epsilon) and zero-weight validation.
- **Templates & Statistics**: Reusable starter blueprints, completed decision history (newest/oldest sort), category breakdowns, and unread notification reminders.
- **Multi-User Isolation**: Relational `user_id` foreign key on `decisions` (`ON DELETE CASCADE`) plus user-scoped preferences (`favorites`, `unread`, custom `categories`).
- **Light & Dark Theme**: Responsive layouts tested across 320px, 390px, and 800px viewports using the approved brand palette (`#1064E8`, `#102552`, `#37D6BD`, `#F4F7FD`) and local `DMRoboto` font family.

---

## 3. Architecture & Folder Structure

Decision Maker uses a clean layered architecture with `ChangeNotifier` + `InheritedNotifier` (`AppStateScope`) and zero third-party state bloat:

```text
lib/
├── main.dart                         # App entry point, ThemeMode, 22 named routes
├── data/
│   ├── database_helper.dart          # SQLite schema v2, FK enforcement, migrations, salted HMAC-SHA256
│   └── samples.dart                  # 6 starter blueprints (Laptop, Major, Job, Phone, Car, Travel)
├── models/                           # Immutable domain models (AppUser, Decision, DecisionOption, Criterion, ComparisonResult)
├── repositories/
│   └── decision_repository.dart      # DecisionRepository interface + SqliteDecisionRepository & MemoryDecisionRepository
├── services/
│   └── auth_service.dart             # AuthService interface + LocalAuthService & DemoAuthService
├── state/
│   └── app_state.dart                # ChangeNotifier state, async CRUD, error handling, user-scoped prefs
├── screens/                          # 22 destinations across 7 modular screen files
│   ├── welcome.dart                  # Splash, 3-step Walkthrough
│   ├── account.dart                  # Login, Sign Up, Local Password Reset, Edit Profile
│   ├── dashboard.dart                # Home Dashboard, Statistics
│   ├── editor.dart                   # Create & Edit Decision (options, criteria, weights)
│   ├── scoring.dart                  # Interactive Ratings sliders & Comparison Results
│   ├── library.dart                  # My Decisions, Compare Hub, History, Favorites, Templates, Details
│   └── profile.dart                  # Profile, Notifications, Settings & Help FAQ
├── theme/app_theme.dart              # Light/dark Material 3 themes & InkColors
├── utils/                            # Pure DecisionEngine, DecisionValidator, shortDate
└── widgets/common.dart               # Shared PageFrame, Panel, Primary button, Meter, DecisionTile
```

---

## 4. Database Schema (SQLite v2)

Foreign keys are enforced on every connection (`PRAGMA foreign_keys = ON`).

| Table | Primary Key | Key Columns & Relationships |
|---|---|---|
| `users` | `id` | `display_name`, `email` (`UNIQUE`), `password_hash` (salted HMAC-SHA256), `recovery_hash`, `avatar_asset` |
| `decisions` | `id` | `user_id` (`FK -> users.id ON DELETE CASCADE`, indexed), `title`, `description`, `category`, `status`, `created_at`, `updated_at` |
| `options` | `(decision_id, id)` | `name`, `subtitle`, `sort_order`, `FK -> decisions.id ON DELETE CASCADE` |
| `criteria` | `(decision_id, id)` | `name`, `weight`, `is_cost`, `sort_order`, `FK -> decisions.id ON DELETE CASCADE` |
| `ratings` | `(decision_id, criterion_id, option_id)` | `score`, `FK -> decisions.id ON DELETE CASCADE` |

---

## 5. Screenshots

Real Flutter widget renders of all 22 destinations and dark mode are stored in `docs/after/` (`01.png`–`22.png`, `dark.png`), alongside Phase 1/Figma comparison references in `docs/before/`.

---

## 6. Installation & Running Locally

### Prerequisites
- Flutter SDK (`>= 3.29.0` / Dart `>= 3.7.0 < 4.0.0`)
- Android Studio / Xcode or a connected physical device / emulator

### Commands
```bash
# 1. Install dependencies
flutter pub get

# 2. Run static analysis
flutter analyze

# 3. Run all unit & widget tests
flutter test

# 4. Run the application on a connected device or emulator
flutter run

# 5. Build a release Android APK for submission
flutter build apk --release
```

### Default Seeded Local Account (for quick demo)
- **Email**: `ahmed@example.com`
- **Password**: `demo1234`
- **Offline Recovery Keyword**: `cairo`

> **Offline Architecture Note**: Decision Maker is intentionally 100% local (SQLite + SharedPreferences) with no external backend or SMTP server. Password recovery verifies the user's registered email and local recovery keyword before updating the salted password hash in SQLite.

---

## 7. Team Members — Team All in One (`[Group XX]`)

> Fill in actual English names, university IDs, and GitHub handles before final submission.

| # | Full Name | Student ID | Role & Owned Modules |
|---|---|---|---|
| 1 | `[Student 1 Full Name]` | `[Student 1 ID]` | Project Lead, Architecture, Navigation & State Management (`main.dart`, `app_state.dart`) |
| 2 | `[Student 2 Full Name]` | `[Student 2 ID]` | Database & Persistence (`database_helper.dart`, `decision_repository.dart`, ERD & migrations) |
| 3 | `[Student 3 Full Name]` | `[Student 3 ID]` | Authentication & Security (`auth_service.dart`, `account.dart`, salted hashing & recovery) |
| 4 | `[Student 4 Full Name]` | `[Student 4 ID]` | Core Decision Engine & Editor (`editor.dart`, `scoring.dart`, `decision_engine.dart`, `decision_validator.dart`) |
| 5 | `[Student 5 Full Name]` | `[Student 5 ID]` | Library, Dashboard & UI/UX (`dashboard.dart`, `library.dart`, `profile.dart`, `app_theme.dart`, `common.dart`) |
| 6 | `[Student 6 Full Name]` | `[Student 6 ID]` | QA Testing, Documentation & Presentation (`test/*`, Final Report, Presentation, GitHub QA) |

**Academy**: Arab Academy for Science, Technology and Maritime Transport (AASTMT)  
**Course**: Professional Training in Mobile Apps  
**Supervisor**: `[Supervisor Name]`  
**GitHub Repository**: `[https://github.com/your-org/decision-maker]`
