/// Waar de opname van een wandeling staat.
enum RecordStatus {
  /// Nog niet gestart.
  idle,

  /// De gsm meet de plaats.
  recording,

  /// De wandeling gaat naar de server.
  saving,

  /// Bewaard: het resultaat is er.
  saved,

  /// Er ging iets mis (zie de melding).
  error,
}
