/// Donation record (record-keeping only; no payment processing).
/// Donor contact info is masked in lists and excluded from funder reports.
class Donation {
  const Donation({
    required this.id,
    required this.donorName,
    required this.donorEmail,
    required this.amount,
    required this.type,
    required this.date,
    required this.purpose,
    this.currency = 'USD',
    this.quantityLabel = '',
    this.isAnonymous = false,
    this.isRestricted = false,
    this.restrictionNote = '',
    this.correctionCount = 0,
    this.isFictional = true,
  });

  final String id;
  final String donorName;
  final String donorEmail;
  final double amount; // Must be > 0 for monetary donations (or estimated value for in-kind)
  final String type; // Cash, Bank, In-Kind
  final String currency; // USD, INR, EUR, GBP
  final String quantityLabel; // e.g., "10 kg dog food" for In-Kind donations
  final DateTime date;
  final String purpose; // Medical Fund, Food & Supplies, General Care
  final bool isAnonymous;
  final bool isRestricted;
  final String restrictionNote;
  final int correctionCount;
  final bool isFictional;

  String get displayDonor => isAnonymous ? 'Anonymous Donor' : donorName;

  String? validate() {
    if (id.trim().isEmpty) return 'Donation ID is required.';
    if (!isAnonymous && donorName.trim().isEmpty) return 'Donor name is required unless anonymous.';
    if (type != 'In-Kind' && amount <= 0) return 'Amount must be greater than zero.';
    if (type == 'In-Kind' && quantityLabel.trim().isEmpty && amount <= 0) {
      return 'Provide a quantity or estimated value for in-kind donations.';
    }
    return null;
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'donorName': donorName,
        'donorEmail': donorEmail,
        'amount': amount,
        'type': type,
        'currency': currency,
        'quantityLabel': quantityLabel,
        'date': date.toIso8601String(),
        'purpose': purpose,
        'isAnonymous': isAnonymous,
        'isRestricted': isRestricted,
        'restrictionNote': restrictionNote,
        'correctionCount': correctionCount,
        'isFictional': isFictional,
      };

  factory Donation.fromJson(Map<String, dynamic> json) => Donation(
        id: json['id'] as String,
        donorName: (json['donorName'] as String?) ?? '',
        donorEmail: (json['donorEmail'] as String?) ?? '',
        amount: (json['amount'] as num).toDouble(),
        type: json['type'] as String,
        currency: (json['currency'] as String?) ?? 'USD',
        quantityLabel: (json['quantityLabel'] as String?) ?? '',
        date: DateTime.parse(json['date'] as String),
        purpose: json['purpose'] as String,
        isAnonymous: (json['isAnonymous'] as bool?) ?? false,
        isRestricted: (json['isRestricted'] as bool?) ?? false,
        restrictionNote: (json['restrictionNote'] as String?) ?? '',
        correctionCount: (json['correctionCount'] as int?) ?? 0,
        isFictional: (json['isFictional'] as bool?) ?? true,
      );
}
