/// Een badge in het profiel, behaald of niet.
class Badge {
  const Badge({
    required this.badgeId,
    required this.name,
    required this.description,
    required this.isEarned,
    required this.progress,
    required this.target,
  });

  /// Leest één item van `GET /badges`.
  factory Badge.fromJson(Map<String, dynamic> json) {
    return Badge(
      badgeId: json['badgeId'] as String,
      name: json['name'] as String,
      description: json['description'] as String? ?? '',
      isEarned: json['earned'] as bool? ?? false,
      progress: (json['progress'] as num?)?.toInt() ?? 0,
      target: (json['target'] as num?)?.toInt() ?? 1,
    );
  }

  /// Vaste sleutel, bv. ONTDEKKER.
  final String badgeId;

  /// Naam.
  final String name;

  /// Wat je ervoor moet doen.
  final String description;

  /// Behaald.
  final bool isEarned;

  /// Hoever je staat.
  final int progress;

  /// Doel.
  final int target;
}
