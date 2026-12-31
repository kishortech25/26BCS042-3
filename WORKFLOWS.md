# Workflows & Acceptance Criteria — Animal Shelter Manager

> **Scope:** Offline-first student prototype using fictional demo data. Real multi-user authentication, role-based access control (RBAC), and cloud synchronization are deferred to a future server-backed phase.

---

## 1. User Roles (Logical Workflows)

| Role | Primary Responsibilities |
|---|---|
| **Shelter Manager** | Oversees daily shelter operations, approves adoptions, reviews donations, manages volunteer schedules, and generates printable funder reports. |
| **Shelter Staff** | Logs animal intake, records medical/care updates, manages care reminders, updates adoption listings, and checks in volunteers. |
| **Volunteer** | Views assigned shifts, checks shift details and care instructions, marks shifts complete, and assists with daily feeding/grooming/exercise. |

---

## 2. Core Feature Workflows

### 2.1 Animal Intake
- **Actor:** Staff / Manager
- **Workflow:** Open **Animals** → tap **Add Animal** → enter name, species, breed, age, intake date, initial status (`In Care` / `Available`), and notes → save to local storage.
- **Expected Behaviour:** New animal appears immediately in the list and updates dashboard KPI counts. Data persists across app restarts.
- **Acceptance Criteria:**
  - [ ] Required fields (name, species, intake date) are validated before saving.
  - [ ] Users can filter by species and status, and search by name/breed.
  - [ ] Newly added animals are persisted locally via `shared_preferences`.

### 2.2 Medical Records & Care Logs
- **Actor:** Staff / Manager
- **Workflow:** Open an animal's detail view → open **Medical & Care Logs** → tap **Add Log** → select type (`Medical`, `Vaccination`, `Feeding`, `Grooming`, `Exercise`), date, notes, and recorder name → save.
- **Expected Behaviour:** Logs are displayed in reverse chronological order under the animal's profile, clearly showing medical history.
- **Acceptance Criteria:**
  - [ ] Each animal supports multiple care/medical log entries.
  - [ ] Medical entries are visually distinct (icon/badge) from routine care logs.
  - [ ] Logs persist locally across app restarts.

### 2.3 Care Reminders
- **Actor:** Staff / Volunteer / Manager
- **Workflow:** Create or review upcoming care reminders (e.g., vaccinations, medication, grooming) linked to an animal → mark reminder as completed once done.
- **Expected Behaviour:** Due/overdue reminders surface on the **Dashboard** and animal detail view so nothing is missed during daily rounds.
- **Acceptance Criteria:**
  - [ ] Reminders show animal name, task title, due date, and completion state.
  - [ ] Marking a reminder complete immediately updates the dashboard count.
  - [ ] Overdue or due-today reminders are highlighted clearly.

### 2.4 Volunteer Profiles & Shift Scheduling
- **Actor:** Manager (scheduling) / Volunteer (viewing & check-in)
- **Workflow:** Open **Volunteers** → view volunteer profiles and upcoming shifts → tap **Add Shift** to assign a volunteer, role, date, and time slot → toggle **Completed** on check-in/completion.
- **Expected Behaviour:** Volunteer contact details (phone/email) are **masked by default** in list views and only revealed on explicit user action inside the profile/detail sheet.
- **Acceptance Criteria:**
  - [ ] Volunteer profiles display name, role/skills, and masked contact info.
  - [ ] Users can add new shifts and filter by upcoming vs. completed.
  - [ ] Toggling shift completion updates dashboard counts and persists locally.

### 2.5 Donation Tracking
- **Actor:** Manager / Staff
- **Workflow:** Open **Operations → Donations** → tap **Add Donation** → enter donor name, contact (masked in lists), amount, type (`Cash`, `Card`, `In-Kind`), date, and purpose → save.
- **Expected Behaviour:** Totals update immediately across the Donations tab and Reports screen. Donor contact details stay masked in summary lists.
- **Acceptance Criteria:**
  - [ ] Positive numeric validation is enforced for monetary amounts.
  - [ ] Donations can be categorized as `Cash`, `Card`, or `In-Kind`.
  - [ ] Monthly/total donation summaries recalculate automatically and persist locally.

### 2.6 Adoption Listings & Management
- **Actor:** Staff / Manager
- **Workflow:** Animals marked `Available` appear as adoption listings. Open **Operations → Adoptions** → record an adoption application → update status (`Pending` → `Approved` → `Completed` or `Rejected`).
- **Expected Behaviour:** Applicant contact details are masked by default. Marking an adoption `Completed` links cleanly with the animal's status (`Adopted`).
- **Acceptance Criteria:**
  - [ ] Adoption records show animal name, applicant name, masked contact, date, and status.
  - [ ] Status transitions persist locally and update the dashboard pending count.
  - [ ] Completed adoptions are reflected in the Reports summary.

### 2.7 Printable Funder Reports
- **Actor:** Manager
- **Workflow:** Open **Reports** → review aggregated metrics (animals in care, species breakdown, completed adoptions, volunteer hours/shifts, total donations) → tap **Print / Export Summary** to generate a clean, print-ready report view/text.
- **Expected Behaviour:** Report contains **only aggregated, non-sensitive data** (no raw phone numbers or emails of donors, adopters, or volunteers) and clearly states it is generated from offline demo data.
- **Acceptance Criteria:**
  - [ ] Displays totals for animals, species breakdown, adoptions, shifts, and donations.
  - [ ] Excludes private personal contact details from the printable output.
  - [ ] Includes a clear "Offline Prototype — Fictional Demo Data" disclaimer.
