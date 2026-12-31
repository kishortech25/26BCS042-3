/// Volunteer profile. Private contact fields should be masked in list views.
class Volunteer {
  const Volunteer({
    required this.id,
    required this.fullName,
    required this.role,
    required this.email,
    required this.phone,
    this.availability = 'Weekdays (flexible)',
    this.assignedDuties = const [],
    this.active = true,
    this.isFictional = true,
  });

  final String id;
  final String fullName;
  final String role; // Dog Walker, Care Assistant, Adoption Helper, Vet Support
  final String email;
  final String phone;
  final String availability;
  final List<String> assignedDuties;
  final bool active;
  final bool isFictional;

  String? validate() {
    if (id.trim().isEmpty) return 'Volunteer ID is required.';
    if (fullName.trim().isEmpty) return 'Volunteer name is required.';
    if (role.trim().isEmpty) return 'Role is required.';
    return null;
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'fullName': fullName,
        'role': role,
        'email': email,
        'phone': phone,
        'availability': availability,
        'assignedDuties': assignedDuties,
        'active': active,
        'isFictional': isFictional,
      };

  factory Volunteer.fromJson(Map<String, dynamic> json) => Volunteer(
        id: json['id'] as String,
        fullName: json['fullName'] as String,
        role: json['role'] as String,
        email: (json['email'] as String?) ?? '',
        phone: (json['phone'] as String?) ?? '',
        availability: (json['availability'] as String?) ?? 'Weekdays (flexible)',
        assignedDuties: (json['assignedDuties'] as List<dynamic>? ?? [])
            .map((e) => e as String)
            .toList(),
        active: (json['active'] as bool?) ?? true,
        isFictional: (json['isFictional'] as bool?) ?? true,
      );
}
