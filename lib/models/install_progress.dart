/// Waar het bijwerken staat.
enum InstallStep {
  /// De APK wordt gedownload ([InstallProgress.percent]).
  downloading,

  /// Android toont nu zijn installatiescherm.
  installing,

  /// Het lukte niet ([InstallProgress.problem]).
  failed,
}

/// Wat er mis kan gaan bij het bijwerken.
enum InstallProblem {
  /// Downloaden mislukt (netwerk).
  download,

  /// Stepire mag geen apps installeren (instelling van Android).
  permission,

  /// Het gedownloade bestand klopt niet.
  checksum,

  /// Android kon de APK niet installeren.
  install,
}

/// Eén stap van het bijwerken.
class InstallProgress {
  const InstallProgress(this.step, {this.percent, this.problem});

  /// De stap.
  final InstallStep step;

  /// Voortgang van de download (0–100), of null.
  final int? percent;

  /// Wat er misging, enkel bij [InstallStep.failed].
  final InstallProblem? problem;
}
