import '../models/adoption_record.dart';
import '../models/animal.dart';
import '../models/donation.dart';
import '../models/intake_record.dart';
import '../models/medical_event.dart';
import '../models/volunteer.dart';
import '../models/volunteer_shift.dart';

/// Repository contract decoupling UI/state from storage (local JSON now, SQLite/API later).
abstract interface class ShelterRepository {
  Future<List<Animal>> loadAnimals();
  Future<void> saveAnimals(List<Animal> items);

  Future<List<IntakeRecord>> loadIntakeRecords();
  Future<void> saveIntakeRecords(List<IntakeRecord> items);

  Future<List<MedicalEvent>> loadMedicalEvents();
  Future<void> saveMedicalEvents(List<MedicalEvent> items);

  Future<List<Volunteer>> loadVolunteers();
  Future<void> saveVolunteers(List<Volunteer> items);

  Future<List<VolunteerShift>> loadShifts();
  Future<void> saveShifts(List<VolunteerShift> items);

  Future<List<Donation>> loadDonations();
  Future<void> saveDonations(List<Donation> items);

  Future<List<AdoptionRecord>> loadAdoptions();
  Future<void> saveAdoptions(List<AdoptionRecord> items);
}
