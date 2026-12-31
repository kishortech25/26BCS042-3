# Animal Shelter Manager

> **Chest No:** `26BCS042-3`  
> **Platform:** Android (Flutter)  
> **Target Release Artifact:** `apk/Animal_Shelter_Manager.apk` *(not built yet in this environment — Flutter/Android SDK missing)*  
> **Status:** Offline Prototype (Fictional Demo Data)

---

## Project Overview

Animal Shelter Manager is an offline-first student prototype for organising day-to-day animal shelter work. It brings animal intake and care records, vet-supplied medical logs, care reminders, volunteer profiles and shift scheduling, donation tracking (record-keeping only, no payment processing), adoption listings and workflows, and privacy-safe funder reports into one Material 3 application. All sample data is fictional and clearly labelled, private contact details are masked in list views, and multi-user synchronisation is deferred to a future server-authenticated backend.

---

## Key Features

- **Dashboard & KPIs:** Summary cards for animals in care, upcoming medical appointments, open volunteer shifts, adoption progress, and donation totals by date range.
- **Animal Intake & Profiles:** Searchable animal list (by shelter ID, name, species, breed) with status/availability/intake-date filters, duplicate shelter ID prevention, intake records (source, condition, enclosure, identification), and authorised care-status updates.
- **Medical Log & Care Reminders:** Vet/staff-supplied entries with prescribed medication instructions, follow-up dates, authorised corrections retaining edit history (`MedicalEditEntry`), and local reminders clearly distinguishing overdue, upcoming, and completed tasks (with a notice that reminders are not proof of care).
- **Volunteer Profiles & Shift Scheduling:** Minimal masked contact details, availability, assigned duties, shift overlap and capacity checks, substitutions, and attendance confirmation.
- **Donation Tracking:** Record Cash, Bank, and In-Kind donations with currency, quantity, anonymous donor toggle, restricted funds, and corrections — no payment processing.
- **Adoption Listings & Workflow:** Editable public-facing previews requiring staff and photo approval before publishing, separate from internal adoption workflow tracking (`Enquiry` → `Application` → `Review` → `Approved` → `Completed`/`Rejected`) with stage history.
- **Reports & Privacy-Safe PDF Preview:** Reconciled totals calculated directly from underlying records, Cash & Bank shown separately from In-Kind donations, visual breakdown bar chart, print/share/PDF preview options, and private donor/medical info excluded by default.
- **Role-Aware Demo & Privacy Controls:** Simulated Manager/Staff/Volunteer views (`RoleDemoScreen`), user-controlled export/backup/delete (`PrivacyControlsScreen`), `ShelterError` recovery guidance, and `QueryPaginationHelper` for lower-memory Android devices.

---

## Technology Used

| Category | Technology / Tool |
|---|---|
| **Framework & Language** | Flutter, Dart (`sdk: ^3.14.3`) |
| **UI & Design** | Material 3 (`material_ui: ^1.14.0`), light/dark themes, accessible `StatusChip` (icon + text + colour) |
| **Local Storage** | `shared_preferences: ^2.5.3` (offline JSON; encrypted SQLite/secure storage recommended for production) |
| **Recommended Free Packages** | `sqflite` + `path`, `image_picker`, `flutter_local_notifications` + `timezone`, `pdf` + `printing` |
| **Testing & Linting** | `flutter_test`, `flutter_lints: ^6.0.0` |
| **Version Control** | Git, GitHub (`commit-progression-changelog-builder` workflow) |

---

## Demo Scope & Backend Requirements

- **Current Scope:** Offline single-device prototype using **fictional demo data**. Roles in `RoleDemoScreen` are simulated locally for preview only.
- **Future Backend Requirements (Production):** Authenticated multi-user access, server-enforced role-based permissions (hiding screens in the app is not sufficient security), encrypted transport (HTTPS/TLS), and encrypted local/cloud storage.
- See [PRIVACY.md](PRIVACY.md) for Git safety rules (no passwords, API keys, real personal records, or private animal photos).

---

## Setup & Release APK Build Steps

1. Install **Flutter SDK**, **Android SDK** (with `adb` and platform-tools), and **JDK 17+**.
2. Clone this repository and navigate to `Source-Code/`:
   ```bash
   cd Source-Code
   flutter pub get
   ```
3. Verify code quality and run automated tests:
   ```bash
   flutter analyze
   flutter test
   ```
4. Build the release APK and copy it to `apk/`:
   ```bash
   flutter build apk --release
   copy build\app\outputs\flutter-apk\app-release.apk ..\apk\Animal_Shelter_Manager.apk
   ```

---

## Test Results & Verification Status

See [VERIFICATION.md](VERIFICATION.md) for the full honest audit:
- `flutter analyze`: **NOT RUN** (Flutter SDK not installed on `PATH` in this environment)
- `flutter test`: **NOT RUN** (Flutter SDK not installed on `PATH`)
- `flutter build apk --release` (`apk/Animal_Shelter_Manager.apk`): **NOT BUILT** (Flutter, Android SDK, and `gradlew.bat` are missing in this environment)
- Physical Android device testing: **NOT PERFORMED** (no `adb` / connected device available)

---

## Screenshots

| App Shell |
| :---: |
| ![App Shell](assets/screenshots/01-app-shell.png) |
