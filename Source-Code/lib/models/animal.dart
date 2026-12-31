/// Core Animal entity. Related records link to this entity via [id] (`animalId`).
class Animal {
  const Animal({
    required this.id,
    required this.name,
    required this.species,
    required this.breed,
    required this.ageLabel,
    required this.sex,
    required this.status,
    required this.intakeDate,
    this.identificationDetails = '',
    this.assignedEnclosure = '',
    this.notes = '',
    this.isFictional = true,
  });

  final String id;
  final String name;
  final String species; // Dog, Cat, Rabbit, Bird, Other
  final String breed;
  final String ageLabel;
  final String sex; // Male, Female, Unknown
  final String status; // In Care, Available, Pending Adoption, Adopted
  final DateTime intakeDate;
  final String identificationDetails;
  final String assignedEnclosure;
  final String notes;
  final bool isFictional;

  Animal copyWith({
    String? status,
    String? assignedEnclosure,
    String? identificationDetails,
    String? notes,
  }) =>
      Animal(
        id: id,
        name: name,
        species: species,
        breed: breed,
        ageLabel: ageLabel,
        sex: sex,
        status: status ?? this.status,
        intakeDate: intakeDate,
        identificationDetails: identificationDetails ?? this.identificationDetails,
        assignedEnclosure: assignedEnclosure ?? this.assignedEnclosure,
        notes: notes ?? this.notes,
        isFictional: isFictional,
      );

  String? validate() {
    if (id.trim().isEmpty) return 'Animal ID is required.';
    if (name.trim().isEmpty) return 'Animal name is required.';
    if (species.trim().isEmpty) return 'Species is required.';
    return null;
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'species': species,
        'breed': breed,
        'ageLabel': ageLabel,
        'sex': sex,
        'status': status,
        'intakeDate': intakeDate.toIso8601String(),
        'identificationDetails': identificationDetails,
        'assignedEnclosure': assignedEnclosure,
        'notes': notes,
        'isFictional': isFictional,
      };

  factory Animal.fromJson(Map<String, dynamic> json) => Animal(
        id: json['id'] as String,
        name: json['name'] as String,
        species: json['species'] as String,
        breed: (json['breed'] as String?) ?? 'Mixed',
        ageLabel: (json['ageLabel'] as String?) ?? 'Unknown',
        sex: (json['sex'] as String?) ?? 'Unknown',
        status: (json['status'] as String?) ?? 'In Care',
        intakeDate: DateTime.parse(json['intakeDate'] as String),
        identificationDetails: (json['identificationDetails'] as String?) ?? '',
        assignedEnclosure: (json['assignedEnclosure'] as String?) ?? '',
        notes: (json['notes'] as String?) ?? '',
        isFictional: (json['isFictional'] as bool?) ?? true,
      );
}
