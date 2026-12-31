/// Donation record. Donor contact info is masked in lists and excluded from funder reports.
class Donation {
  const Donation({
    required this.id,
    required this.donorName,
    required this.donorEmail,
    required this.amount,
    required this.type,
    required this.date,
    required this.purpose,
    this.isFictional = true,
  });

  final String id;
  final String donorName;
  final String donorEmail;
  final double amount; // Must be > 0 for monetary donations
  final String type; // Cash, Card, In-Kind
  final DateTime date;
  final String purpose; // Medical Fund, Food & Supplies, General Care
  final bool isFictional;

  String? validate() {
    if (id.trim().isEmpty) return 'Donation ID is required.';
    if (donorName.trim().isEmpty) return 'Donor name is required.';
    if (amount <= 0) return 'Amount must be greater than zero.';
    return null;
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'donorName': donorName,
        'donorEmail': donorEmail,
        'amount': amount,
        'type': type,
        'date': date.toIso8601String(),
        'purpose': purpose,
        'isFictional': isFictional,
      };

  factory Donation.fromJson(Map<String, dynamic> json) => Donation(
        id: json['id'] as String,
        donorName: json['donorName'] as String,
        donorEmail: (json['donorEmail'] as String?) ?? '',
        amount: (json['amount'] as num).toDouble(),
        type: json['type'] as String,
        date: DateTime.parse(json['date'] as String),
        purpose: json['purpose'] as String,
        isFictional: (json['isFictional'] as bool?) ?? true,
      );
}
