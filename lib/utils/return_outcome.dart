/// What a borrower-initiated return did on the lender's side.
enum ReturnOutcome {
  /// The lender was told and closed the loan.
  lenderNotified,

  /// The lender should have been told and was not: the loan stays open on
  /// their side until the user tells them.
  lenderNotNotified,

  /// The book came from a library of the directory that is not a connected
  /// library (ADR-078 D7): nothing is sent, by design. Not a failure.
  directoryLoan,
}

/// Reads the answer of the return route: `lender_notified`, and a `reason`
/// when the lender was not notified.
ReturnOutcome returnOutcomeFromResponse(Object? data) {
  if (data is! Map) return ReturnOutcome.lenderNotNotified;
  if (data['lender_notified'] == true) return ReturnOutcome.lenderNotified;
  if (data['reason'] == 'directory_loan') return ReturnOutcome.directoryLoan;
  return ReturnOutcome.lenderNotNotified;
}
