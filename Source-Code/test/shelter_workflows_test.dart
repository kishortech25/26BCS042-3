import 'package:flutter_test/flutter_test.dart';

import 'package:rainwater_calculator/models/adoption_listing.dart';
import 'package:rainwater_calculator/models/adoption_record.dart';
import 'package:rainwater_calculator/models/animal.dart';
import 'package:rainwater_calculator/models/care_reminder.dart';
import 'package:rainwater_calculator/models/demo_role.dart';
import 'package:rainwater_calculator/models/donation.dart';
import 'package:rainwater_calculator/models/intake_record.dart';
import 'package:rainwater_calculator/models/medical_event.dart';
import 'package:rainwater_calculator/models/volunteer_shift.dart';
import 'package:rainwater_calculator/services/funder_report_service.dart';
import 'package:rainwater_calculator/services/query_pagination_helper.dart';

void main() {
  group('Intake validation', () {
    test('rejects missing enclosure and staff name', () {
      final record = IntakeRecord(
        id: 'INT-1',
        animalId: 'SHL-9001',
        intakeDate: DateTime(2026, 12, 30),
        source: 'Stray',
        conditionOnArrival: 'Healthy',
        recordedBy: '',
        assignedEnclosure: '',
      );
      expect(record.validate(), isNotNull);
    });

    test('accepts complete fictional intake record', () {
      final record = IntakeRecord(
        id: 'INT-2',
        animalId: 'SHL-9002',
        intakeDate: DateTime(2026, 12, 30),
        source: 'Surrender',
        conditionOnArrival: 'Needs Monitoring',
        recordedBy: 'Staff Demo',
        assignedEnclosure: 'Kennel B2',
        identificationDetails: 'Microchip #000-123',
      );
      expect(record.validate(), isNull);
    });
  });

  group('Animal status changes & medical edit history', () {
    test('copyWith updates animal status without mutating original', () {
      final animal = Animal(
        id: 'SHL-9001',
        name: 'Biscuit',
        species: 'Dog',
        breed: 'Mixed',
        ageLabel: '2 years',
        sex: 'Male',
        status: 'In Care',
        intakeDate: DateTime(2026, 12, 1),
      );
      final updated = animal.copyWith(status: 'Available');
      expect(animal.status, 'In Care');
      expect(updated.status, 'Available');
    });

    test('medical correction retains previous summary in editHistory', () {
      final event = MedicalEvent(
        id: 'MED-1',
        animalId: 'SHL-9001',
        eventDate: DateTime(2026, 12, 10),
        type: 'Vaccination',
        summary: 'Initial note',
        recordedBy: 'Dr. Demo',
      );
      final corrected = event.applyCorrection(
        newType: 'Vaccination',
        newSummary: 'Corrected booster note',
        newInstructions: 'Monitor for 24h',
        editedBy: 'Nurse Demo',
        reason: 'Typo fix',
      );
      expect(corrected.editHistory.length, 1);
      expect(corrected.editHistory.first.previousSummary, 'Initial note');
      expect(corrected.summary, 'Corrected booster note');
    });
  });

  group('Reminder rescheduling & statuses', () {
    final now = DateTime(2026, 12, 31);

    test('detects overdue, upcoming, and completed states', () {
      final overdue = CareReminder(
        id: 'R1',
        animalId: 'SHL-1',
        animalName: 'Milo',
        title: 'Checkup',
        category: 'Veterinary Appointment',
        dueDate: DateTime(2026, 12, 29),
      );
      expect(overdue.statusAt(now), CareReminderStatus.overdue);

      final rescheduled = overdue.reschedule(DateTime(2027, 1, 5));
      expect(rescheduled.statusAt(now), CareReminderStatus.upcoming);

      final completed = rescheduled.markCompleted(staffName: 'Staff Demo');
      expect(completed.statusAt(now), CareReminderStatus.completed);
      expect(completed.completedBy, 'Staff Demo');
    });
  });

  group('Shift conflict checks & substitutions', () {
    final day = DateTime(2026, 12, 31);

    test('detects same day and slot overlap', () {
      final shift = VolunteerShift(
        id: 'S1',
        volunteerId: 'V1',
        volunteerName: 'Asha Demo',
        date: day,
        timeSlot: '09:00 - 12:00',
        taskArea: 'Dog Walking',
      );
      expect(shift.sameDayAndSlot(day, '09:00 - 12:00'), isTrue);
      expect(shift.sameDayAndSlot(day, '12:00 - 15:00'), isFalse);

      final substituted = shift.withSubstitute(
        newVolunteerId: 'V2',
        newVolunteerName: 'Rohan Demo',
      );
      expect(substituted.substituteFor, 'Asha Demo');
      expect(substituted.attendanceStatus, 'Substituted');
    });
  });

  group('Donation validation & funder report privacy', () {
    test('rejects zero/negative monetary donation', () {
      final invalid = Donation(
        id: 'D1',
        donorName: 'Test Donor',
        donorEmail: 't@demo.local',
        amount: 0,
        type: 'Cash',
        date: DateTime(2026, 12, 31),
        purpose: 'General Care',
      );
      expect(invalid.validate(), isNotNull);
    });

    test('accepts anonymous in-kind donation with quantity', () {
      final inKind = Donation(
        id: 'D2',
        donorName: '',
        donorEmail: '',
        amount: 0,
        type: 'In-Kind',
        quantityLabel: '5 bags of food',
        date: DateTime(2026, 12, 31),
        purpose: 'Food & Supplies',
        isAnonymous: true,
      );
      expect(inKind.validate(), isNull);
      expect(inKind.displayDonor, 'Anonymous Donor');
    });

    test('report separates cash + bank from in-kind and hides private details by default', () {
      const report = FunderReportData(
        shelterName: 'Demo Shelter',
        reportingPeriod: '30 Days',
        intakeCount: 2,
        inCareCount: 2,
        completedAdoptions: 1,
        volunteerHours: 6,
        completedShifts: 2,
        cashTotal: 400,
        bankTotal: 250,
        inKindCount: 1,
      );
      expect(report.monetaryTotal, 650);
      final text = report.toPrintableSummary();
      expect(text, contains('USD 650.00'));
      expect(text, contains('In-Kind donations: 1'));
      expect(text, contains('excluded by default'));
    });
  });

  group('Adoption listing approval, workflow & role restrictions', () {
    test('listing cannot be published until both photo and staff approved', () {
      const draft = AdoptionListing(
        animalId: 'SHL-1001',
        displayName: 'Milo',
        species: 'Dog',
        observedTemperament: 'Friendly',
        careRequirements: 'Daily walks',
        availability: 'Available',
        photoApproved: true,
        staffApproved: false,
      );
      expect(draft.canPublish, isFalse);
      expect(draft.copyWith(staffApproved: true).canPublish, isTrue);
    });

    test('adoption stage advancement appends history entry', () {
      final record = AdoptionRecord(
        id: 'ADP-1',
        animalId: 'SHL-1001',
        animalName: 'Milo',
        applicantName: 'Kiran Demo',
        applicantContact: 'k@demo.local',
        applicationDate: DateTime(2026, 12, 27),
        status: 'Enquiry',
      );
      final next = record.advanceStage(
        newStage: 'Approved',
        staffMember: 'Manager Demo',
      );
      expect(next.status, 'Approved');
      expect(next.stageHistory.length, 1);
    });

    test('volunteer role lists server-restricted items', () {
      expect(DemoRole.volunteer.restrictedInRealApp, isNotEmpty);
      expect(DemoRole.manager.restrictedInRealApp, isEmpty);
    });
  });

  group('Pagination edge cases', () {
    test('handles empty list and out-of-bounds page safely', () {
      expect(QueryPaginationHelper.paginate<int>(const [], page: 0), isEmpty);
      expect(QueryPaginationHelper.paginate([1, 2, 3], page: 5, pageSize: 2), isEmpty);
      expect(QueryPaginationHelper.paginate([1, 2, 3], page: 1, pageSize: 2), [3]);
      expect(QueryPaginationHelper.pageCount(5, pageSize: 2), 3);
    });
  });
}
