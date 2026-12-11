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
    switch (this) {
      case MeetingType.zoom:
        return RegExp(
          r'^(https?:\/\/)?(www\.)?(zoom\.us|zoom\.us\/j|zoom\.us\/wc|zoom\.us\/s).+',
        ).hasMatch(url);

      case MeetingType.googleMeet:
        return RegExp(r'^(https?:\/\/)?(www\.)?meet\.google\.com\/.+')
            .hasMatch(url);
    }
  }
}
