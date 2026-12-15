/// Getallen, afstanden, duur en datums leesbaar maken, overal op dezelfde
/// manier (Nederlands, met een komma).
class Formatters {
  const Formatters._();

  static const List<String> _months = [
    'jan.',
    'feb.',
    'mrt.',
    'apr.',
    'mei',
    'jun.',
    'jul.',
    'aug.',
    'sep.',
    'okt.',
    'nov.',
    'dec.',
  ];

  /// `850 m` of `2,3 km`.
  static String distance(num meters) {
    if (meters < 1000) {
      return '${meters.round()} m';
    }
    return '${(meters / 1000).toStringAsFixed(1).replaceAll('.', ',')} km';
  }

  /// `4` of `3,7`: een getal met hoogstens één decimaal, met een komma.
  static String decimal(num value) {
    final String text = value.toStringAsFixed(1);
    final String trimmed = text.endsWith('.0')
        ? text.substring(0, text.length - 2)
        : text;
    return trimmed.replaceAll('.', ',');
  }

  /// `0:42` (minuten:seconden) of `1:05:09` (uren:minuten:seconden).
  static String clock(Duration duration) {
    final String minutes = duration.inMinutes.remainder(60).toString();
    final String seconds = duration.inSeconds
        .remainder(60)
        .toString()
        .padLeft(2, '0');
    if (duration.inHours == 0) {
      return '$minutes:$seconds';
    }
    return '${duration.inHours}:${minutes.padLeft(2, '0')}:$seconds';
  }

  /// `42 min` of `1 u 05`.
  static String duration(Duration duration) {
    if (duration.inHours == 0) {
      return '${duration.inMinutes} min';
    }
    final String minutes = duration.inMinutes
        .remainder(60)
        .toString()
        .padLeft(2, '0');
    return '${duration.inHours} u $minutes';
  }

  /// `14 dec. 17:05`.
  static String dateTime(DateTime moment) {
    final String hour = moment.hour.toString().padLeft(2, '0');
    final String minute = moment.minute.toString().padLeft(2, '0');
    return '${moment.day} ${_months[moment.month - 1]} $hour:$minute';
  }
}
