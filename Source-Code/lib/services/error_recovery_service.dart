/// Standardised error messages and recovery guidance for common shelter app failures.
///
/// Always explains what went wrong, what the user can do next, and preserves
/// unsaved work wherever possible.
class ShelterError {
  const ShelterError({
    required this.title,
    required this.message,
    required this.nextStep,
    this.preservesUnsavedWork = true,
  });

  final String title;
  final String message;
  final String nextStep;
  final bool preservesUnsavedWork;

  static const missingPhoto = ShelterError(
    title: 'Photo Unavailable',
    message: 'The selected animal photo could not be loaded.',
    nextStep: 'A placeholder image is shown instead. You can retry selecting a photo later.',
  );

  static ShelterError duplicateAnimalId(String id) => ShelterError(
        title: 'Duplicate Shelter ID',
        message: 'An animal with Shelter ID "$id" already exists.',
        nextStep: 'Your form entries are preserved. Enter a unique Shelter ID and save again.',
      );

  static const invalidDonationAmount = ShelterError(
    title: 'Invalid Donation Amount',
    message: 'Monetary donations must have a valid amount greater than zero.',
    nextStep: 'Your other entries are preserved. Correct the amount or switch to In-Kind.',
  );

  static ShelterError overlappingShift(String volunteerName, String slot) => ShelterError(
        title: 'Overlapping Shift',
        message: '$volunteerName already has a shift assigned for $slot on this date.',
        nextStep: 'Choose a different time slot, date, or volunteer and try again.',
      );

  static const failedPdfExport = ShelterError(
    title: 'PDF Export Failed',
    message: 'The funder report could not be exported as a PDF.',
    nextStep: 'Your report data is unchanged. Check storage/permissions or use the text preview.',
  );

  static const databaseError = ShelterError(
    title: 'Local Storage Error',
    message: 'Changes could not be saved to local storage right now.',
    nextStep: 'Your unsaved work is kept on screen. Retry saving or create an export backup.',
  );
}
