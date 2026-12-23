enum MeetingType {
  zoom('zoom'),
  googleMeet('googleMeet');

  const MeetingType(this.value);

  final String value;

  static MeetingType fromValue(String value) {
    return MeetingType.values.firstWhere(
      (type) => type.value == value,
      orElse: () => throw ArgumentError.value(value),
    );
  }

  bool matchesUrl(String url) {
    final Uri? uri = Uri.tryParse(url.trim());

    if (uri == null || !uri.hasScheme || uri.host.isEmpty) return false;

    final String scheme = uri.scheme.toLowerCase();

    if (scheme != 'http' && scheme != 'https') return false;

    final String host = uri.host.toLowerCase();

    switch (this) {
      case MeetingType.zoom:
        return host == 'zoom.us' || host.endsWith('.zoom.us');

      case MeetingType.googleMeet:
        return host == 'meet.google.com';
    }
  }
}
