/// Simulated user roles for the local offline prototype.
///
/// IMPORTANT: Role switching in this app is for demo/UI preview only.
/// For real multi-user use, permissions must be enforced by a backend server
/// with authenticated access; hiding a screen in the client app is NOT security.
enum DemoRole { manager, staff, volunteer }

extension DemoRoleX on DemoRole {
  String get label => switch (this) {
        DemoRole.manager => 'Manager (Simulated)',
        DemoRole.staff => 'Staff (Simulated)',
        DemoRole.volunteer => 'Volunteer (Simulated)',
      };

  String get description => switch (this) {
        DemoRole.manager => 'Full local demo view: intake, medical logs, shifts, donations, adoptions, and funder reports.',
        DemoRole.staff => 'Day-to-day shelter work: animal intake, medical logs, care reminders, and shift coordination.',
        DemoRole.volunteer => 'Focused helper view: assigned shifts, care tasks, and public-safe animal profiles.',
      };

  List<String> get visibleFeatures => switch (this) {
        DemoRole.manager => const [
            'Shelter Dashboard & KPIs',
            'Animal Intake & Care Status Updates',
            'Medical Log & Authorised Corrections',
            'Care Reminders',
            'Volunteer Profiles & Shift Scheduling',
            'Donations Tracking (No Payment Processing)',
            'Adoption Listings Approval & Workflow',
            'Funder Reports & PDF Preview',
          ],
        DemoRole.staff => const [
            'Shelter Dashboard & KPIs',
            'Animal Intake & Profiles',
            'Medical Log (Vet-Supplied Entries)',
            'Care Reminders',
            'Volunteer Shift Coordination',
            'Adoption Enquiries & Stage Updates',
          ],
        DemoRole.volunteer => const [
            'Assigned Volunteer Shifts & Attendance',
            'Public-Safe Animal Profiles',
            'Assigned Care Reminders',
          ],
      };

  List<String> get restrictedInRealApp => switch (this) {
        DemoRole.manager => const [],
        DemoRole.staff => const [
            'Funder PDF Export & Financial Reconciliation (Manager only on server)',
            'Publishing Approval Override (Manager only on server)',
          ],
        DemoRole.volunteer => const [
            'Private Donor Records & Financial Totals (Server-restricted)',
            'Confidential Applicant Contact Info (Server-restricted)',
            'Medical Log Corrections (Authorised Staff/Vet only on server)',
          ],
      };
}
