/// Audit trail entry for each stage in the adoption workflow.
class AdoptionStageEntry {
  const AdoptionStageEntry({
    required this.stage,
    required this.date,
    required this.staffMember,
    this.note = '',
  });

  final String stage; // Enquiry, Application, Review, Approved, Completed, Rejected
  final DateTime date;
  final String staffMember;
  final String note;

  Map<String, dynamic> toJson() => {
        'stage': stage,
        'date': date.toIso8601String(),
        'staffMember': staffMember,
        'note': note,
      };

  factory AdoptionStageEntry.fromJson(Map<String, dynamic> json) => AdoptionStageEntry(
        stage: json['stage'] as String,
        date: DateTime.parse(json['date'] as String),
        staffMember: json['staffMember'] as String,
        note: (json['note'] as String?) ?? '',
      );
}

/// Adoption record linked to an [Animal] via [animalId].
///
/// Tracks Enquiries → Applications → Reviews → Approvals → Completed Adoptions
/// while keeping applicant contact details masked.
class AdoptionRecord {
  const AdoptionRecord({
    required this.id,
    required this.animalId,
    required this.animalName,
    required this.applicantName,
    required this.applicantContact,
    required this.applicationDate,
    required this.status,
    this.responsibleStaff = 'Staff (local demo)',
    this.stageHistory = const [],
    this.notes = '',
    this.isFictional = true,
  });

  final String id;
  final String animalId; // FK -> Animal.id
  final String animalName;
  final String applicantName;
  final String applicantContact;
  final DateTime applicationDate;
  final String status; // Enquiry, Application, Review, Approved, Completed, Rejected (or Pending)
  final String responsibleStaff;
  final List<AdoptionStageEntry> stageHistory;
  final String notes;
  final bool isFictional;

  AdoptionRecord advanceStage({
    required String newStage,
    required String staffMember,
    String note = '',
  }) {
    final entry = AdoptionStageEntry(
      stage: newStage,
      date: DateTime.now(),
      staffMember: staffMember,
      note: note,
    );
    return AdoptionRecord(
      id: id,
      animalId: animalId,
      animalName: animalName,
      applicantName: applicantName,
      applicantContact: applicantContact,
      applicationDate: applicationDate,
      status: newStage,
      responsibleStaff: staffMember,
      stageHistory: [...stageHistory, entry],
      notes: notes,
      isFictional: isFictional,
    );
  }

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
        'responsibleStaff': responsibleStaff,
        'stageHistory': stageHistory.map((e) => e.toJson()).toList(),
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
        responsibleStaff: (json['responsibleStaff'] as String?) ?? 'Staff (local demo)',
        stageHistory: (json['stageHistory'] as List<dynamic>? ?? [])
            .map((e) => AdoptionStageEntry.fromJson(e as Map<String, dynamic>))
            .toList(),
        notes: (json['notes'] as String?) ?? '',
        isFictional: (json['isFictional'] as bool?) ?? true,
      );
}
