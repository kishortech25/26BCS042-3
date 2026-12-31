/// Privacy-safe data payload for generating printable/shareable funder PDF reports.
///
/// Private donor contact details and individual animal medical information are
/// excluded by default.
class FunderReportData {
  const FunderReportData({
    required this.shelterName,
    required this.reportingPeriod,
    required this.intakeCount,
    required this.inCareCount,
    required this.completedAdoptions,
    required this.volunteerHours,
    required this.completedShifts,
    required this.cashTotal,
    required this.bankTotal,
    required this.inKindCount,
    this.currency = 'USD',
    this.includePrivateDetails = false,
  });

  final String shelterName;
  final String reportingPeriod;
  final int intakeCount;
  final int inCareCount;
  final int completedAdoptions;
  final double volunteerHours;
  final int completedShifts;
  final double cashTotal;
  final double bankTotal;
  final int inKindCount;
  final String currency;
  final bool includePrivateDetails;

  double get monetaryTotal => cashTotal + bankTotal;

  /// Builds a privacy-safe text summary suitable for printing, sharing, or PDF generation
  /// (using the `pdf` and `printing` packages when Flutter is available).
  String toPrintableSummary() {
    final buf = StringBuffer()
      ..writeln(shelterName)
      ..writeln('Funder Summary Report — $reportingPeriod')
      ..writeln('Generated: ${DateTime.now().toIso8601String().split('T').first}')
      ..writeln('----------------------------------------')
      ..writeln('AGGREGATE ACTIVITY')
      ..writeln('• Animal intake: $intakeCount')
      ..writeln('  (Animals newly admitted during the reporting period.)')
      ..writeln('• Animals currently in care: $inCareCount')
      ..writeln('  (All animals with status other than Adopted.)')
      ..writeln('• Completed adoptions: $completedAdoptions')
      ..writeln('  (Adoptions finalized during the reporting period.)')
      ..writeln('• Volunteer hours: ${volunteerHours.toStringAsFixed(1)} hrs ($completedShifts shifts)')
      ..writeln('  (Sum of attended shift durations in the reporting period.)')
      ..writeln('----------------------------------------')
      ..writeln('DONATION BREAKDOWN (RECONCILED FROM RECORDS)')
      ..writeln('• Cash donations: $currency ${cashTotal.toStringAsFixed(2)}')
      ..writeln('• Bank donations: $currency ${bankTotal.toStringAsFixed(2)}')
      ..writeln('• Monetary total (Cash + Bank): $currency ${monetaryTotal.toStringAsFixed(2)}')
      ..writeln('• In-Kind donations: $inKindCount item record(s)')
      ..writeln('  (Non-monetary supplies tracked separately from cash/bank totals.)')
      ..writeln('----------------------------------------')
      ..writeln('PRIVACY NOTICE')
      ..writeln(
        includePrivateDetails
            ? 'Note: Private details explicitly enabled.'
            : 'Private donor details and individual animal medical information are excluded by default.',
      )
      ..writeln('Data source: Offline Prototype — Fictional Demo Data.');
    return buf.toString();
  }
}
