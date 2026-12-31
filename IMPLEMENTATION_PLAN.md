# Implementation Plan — Animal Shelter Manager (Offline Prototype)

## Goal
Build a reliable, **offline-first** Flutter prototype for **Animal Shelter Manager**, a student app for organizing day-to-day shelter work. It brings animal intake and care records, volunteer scheduling, donation tracking, adoption management, and reporting into one place using **fictional demo data**.

## Privacy, Security & Future Sync Strategy
- **Local-only prototype**: All data is stored locally on the device using `shared_preferences` (JSON serialization). No network calls or external APIs.
- **Protected private info**: Sensitive fields (adopter/donor/volunteer contact details, phone numbers, emails) are masked in list views and only shown on explicit tap inside detail views, with a clear "Demo / Fictional Data" banner.
- **No fake multi-user sync**: Multi-user synchronization is intentionally deferred to a future phase requiring proper server-side authentication, role-based access control (RBAC), and encrypted transport. The Settings/About view documents this clearly.

## Screens & Bottom Navigation
Bottom navigation bar (5 destinations):
1. **Home (Dashboard)** — Quick KPI cards (animals in care, upcoming shifts, monthly donations, pending adoptions), recent activity, and quick-add shortcuts.
2. **Animals** — Searchable/filterable animal intake list (species, status: Available / In Care / Pending / Adopted), add animal form, and animal detail view with care & medical log.
3. **Volunteers** — Volunteer shift schedule list, filter by status/date, add shift form, and check-in toggle (private phone/email masked by default).
4. **Operations** — Tabbed view covering:
   - **Donations**: Record monetary/in-kind donations, view totals, masked donor contact details.
   - **Adoptions**: Track adoption applications, review status (Pending / Approved / Completed / Rejected), masked adopter contact details.
5. **Reports** — Summary metrics, species breakdown, donation totals, adoption rate, and offline backup/reset demo data controls.

## Data Model & Local Persistence
All models live under `Source-Code/lib/models/` with `toJson()` / `fromJson()`:
- `Animal` (`id`, `name`, `species`, `breed`, `age`, `intakeDate`, `status`, `notes`, `careLogs`)
- `CareLog` (`id`, `date`, `type` [Feeding/Medical/Grooming/Exercise], `notes`, `recordedBy`)
- `VolunteerShift` (`id`, `volunteerName`, `contactMasked`, `contactFull`, `role`, `date`, `timeSlot`, `completed`)
- `Donation` (`id`, `donorName`, `contactMasked`, `contactFull`, `amount`, `type` [Cash/Card/In-Kind], `date`, `purpose`)
- `AdoptionRecord` (`id`, `animalId`, `animalName`, `applicantName`, `contactMasked`, `contactFull`, `status`, `applicationDate`, `notes`)

Persistence: `Source-Code/lib/services/shelter_storage_service.dart` saves and loads all collections as JSON in `shared_preferences`, with a built-in fictional seed dataset (`Source-Code/lib/data/fictional_seed_data.dart`) loaded automatically on first launch.

## Theme & Folder Structure
- **Theme**: Material 3, light + dark theme (`Source-Code/lib/theme/app_theme.dart`) with a warm teal/green shelter palette.
- **Folder Structure (`Source-Code/lib/`)**:
  - `main.dart`, `app.dart`
  - `theme/app_theme.dart`
  - `models/` (`animal.dart`, `volunteer_shift.dart`, `donation.dart`, `adoption_record.dart`)
  - `data/fictional_seed_data.dart`
  - `services/shelter_storage_service.dart`
  - `providers/shelter_store.dart` (ChangeNotifier state management)
  - `screens/` (`dashboard_screen.dart`, `animals_screen.dart`, `volunteers_screen.dart`, `operations_screen.dart`, `reports_screen.dart`)
  - `widgets/` (`privacy_badge.dart`, `masked_contact_row.dart`, `stat_card.dart`)

## Milestones
| Milestone | Delivers | Screenshot |
|---|---|---|
| **M1 — Foundation & Theme** | Update `pubspec.yaml` metadata, Material 3 light/dark theme, "Fictional Demo Data" privacy badge, bottom nav shell | `02-shell-dashboard.png` |
| **M2 — Models, Fictional Seed Data & Storage** | Models (`Animal`, `CareLog`, `CareReminder`, `VolunteerShift`, `Donation`, `AdoptionRecord`), clearly labelled fictional animals/volunteers/donors, `shared_preferences` storage service, `ShelterStore` | — |
| **M3 — Animals, Medical Logs & Reminders** | Animals list, filters, add animal dialog, detail view with medical/care logs and care reminders | `03-animals.png` |
| **M4 — Volunteer Profiles & Scheduling** | Volunteer profiles, shift list, add shift dialog, completion toggle, masked contact reveal | `04-volunteers.png` |
| **M5 — Donations & Adoption Listings** | Operations tabbed screen (Donations + Adoptions), add forms, status updates, masked contacts | `05-operations.png` |
| **M6 — Printable Funder Reports & Demo Reset** | Privacy-safe funder summary report (no raw personal contact info), species/donation breakdown, offline fictional-data notice, reset demo data | `06-reports.png` |
| **Optional Future Stage — Multi-User Sync** | Server-side authentication, RBAC permissions, encrypted transport, and cloud sync (explicitly out of scope for the offline prototype) | — |

## Verification (Every Milestone)
- `flutter analyze` → 0 errors
- `flutter test` → all tests pass
- Manual UI check on Chrome (`flutter run -d chrome --web-port=8080`) or Android

## Risks & Open Questions
- Template starter currently has `name: rainwater_calculator` in `pubspec.yaml` and old template screens (`calculator_screen.dart`, `guide_screen.dart`, `history_screen.dart`). We will replace those with the Animal Shelter Manager screens.
- Real authentication, encryption-at-rest (e.g., SQLCipher/Keystore), and cloud sync are out of scope for this offline student prototype.
