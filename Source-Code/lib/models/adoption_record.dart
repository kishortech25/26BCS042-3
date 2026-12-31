/// Adoption record linked to an [Animal] via [animalId].
class AdoptionRecord {
  const AdoptionRecord({
    required this.id,
    required this.animalId,
    required this.animalName,
    required this.applicantName,
    required this.applicantContact,
    required this.applicationDate,
    required this.status,
    this.notes = '',
    this.isFictional = true,
  });

  final String id;
  final String animalId; // FK -> Animal.id
  final String animalName;
  final String applicantName;
  final String applicantContact;
  final DateTime applicationDate;
  final String status; // Pending, Approved, Completed, Rejected
  final String notes;
  final bool isFictional;

  String? validate() {
    if (id.trim().isEmpty) return 'Adoption ID is required.';
    if (animalId.trim().isEmpty) return 'Linked animal ID is required.';
    if (applicantName.trim().isEmpty) return 'Applicant name is required.';
    return null;
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'animalId': animalId,
        'animalName': animalName,
        'applicantName': applicantName,
        'applicantContact': applicantContact,
        'applicationDate': applicationDate.toIso8601String(),
        'status': status,
        'notes': notes,
        'isFictional': isFictional,
      };

  factory AdoptionRecord.fromJson(Map<String, dynamic> json) => AdoptionRecord(
        id: json['id'] as String,
        animalId: json['animalId'] as String,
        animalName: json['animalName'] as String,
        applicantName: json['applicantName'] as String,
        applicantContact: (json['applicantContact'] as String?) ?? '',
        applicationDate: DateTime.parse(json['applicationDate'] as String),
        status: json['status'] as String,
        notes: (json['notes'] as String?) ?? '',
        isFictional: (json['isFictional'] as bool?) ?? true,
      );
}
