/// Waar de opname van een wandeling staat.
enum RecordStatus {
  /// Nog niet gestart.
  idle,

  /// De gsm meet de plaats.
  recording,

  /// Even gepauzeerd: de tijd en het spoor staan stil tot je hervat.
  paused,

  /// De wandeling gaat naar de server.
  saving,

  /// Bewaard: het resultaat is er.
  saved,

  /// Er ging iets mis (zie de melding).
  error,
}
