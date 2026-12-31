/// Intake record linked 1:1 or N:1 to an [Animal] via [animalId].
class IntakeRecord {
  const IntakeRecord({
    required this.id,
    required this.animalId,
    required this.intakeDate,
    required this.source,
    required this.conditionOnArrival,
    required this.recordedBy,
    this.notes = '',
  });

  final String id;
  final String animalId; // FK -> Animal.id
  final DateTime intakeDate;
  final String source; // Stray, Surrender, Rescue Transfer
  final String conditionOnArrival; // Healthy, Injured, Needs Monitoring
  final String recordedBy;
  final String notes;

  String? validate() {
    if (id.trim().isEmpty) return 'Intake record ID is required.';
    if (animalId.trim().isEmpty) return 'Linked animal ID is required.';
    if (recordedBy.trim().isEmpty) return 'Staff name is required.';
    return null;
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'animalId': animalId,
        'intakeDate': intakeDate.toIso8601String(),
        'source': source,
        'conditionOnArrival': conditionOnArrival,
        'recordedBy': recordedBy,
        'notes': notes,
      };

  factory IntakeRecord.fromJson(Map<String, dynamic> json) => IntakeRecord(
        id: json['id'] as String,
        animalId: json['animalId'] as String,
        intakeDate: DateTime.parse(json['intakeDate'] as String),
        source: json['source'] as String,
        conditionOnArrival: json['conditionOnArrival'] as String,
        recordedBy: json['recordedBy'] as String,
        notes: (json['notes'] as String?) ?? '',
      );
}
