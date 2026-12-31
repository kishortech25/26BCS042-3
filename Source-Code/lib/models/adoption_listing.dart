/// Public-facing adoption listing preview containing ONLY staff-approved, non-confidential data.
///
/// Internal staff notes, medical details, and private applicant/contact information
/// are intentionally excluded from this model.
class AdoptionListing {
  const AdoptionListing({
    required this.animalId,
    required this.displayName,
    required this.species,
    required this.observedTemperament,
    required this.careRequirements,
    required this.availability,
    this.photoLabel = 'Demo placeholder photo',
    this.photoApproved = false,
    this.staffApproved = false,
    this.approvedBy,
    this.approvedAt,
  });

  final String animalId;
  final String displayName;
  final String species;
  final String observedTemperament;
  final String careRequirements;
  final String availability; // Available, Pending Adoption, Adopted
  final String photoLabel;
  final bool photoApproved;
  final bool staffApproved;
  final String? approvedBy;
  final DateTime? approvedAt;

  /// A listing may only be published once a staff member has approved both the listing and photo.
  bool get canPublish => staffApproved && photoApproved;

  AdoptionListing copyWith({
    String? species,
    String? observedTemperament,
    String? careRequirements,
    String? availability,
    String? photoLabel,
    bool? photoApproved,
    bool? staffApproved,
    String? approvedBy,
    DateTime? approvedAt,
  }) =>
      AdoptionListing(
        animalId: animalId,
        displayName: displayName,
        species: species ?? this.species,
        observedTemperament: observedTemperament ?? this.observedTemperament,
        careRequirements: careRequirements ?? this.careRequirements,
        availability: availability ?? this.availability,
        photoLabel: photoLabel ?? this.photoLabel,
        photoApproved: photoApproved ?? this.photoApproved,
        staffApproved: staffApproved ?? this.staffApproved,
        approvedBy: approvedBy ?? this.approvedBy,
        approvedAt: approvedAt ?? this.approvedAt,
      );
}
