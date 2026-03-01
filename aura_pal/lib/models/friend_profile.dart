class FriendSharedSummary {
  final String? auraArchetypeName;
  final String? auraHexColor;
  final int? energyScore;
  final String? horoscopeSnippet;
  final String? lastReadingDate;

  const FriendSharedSummary({
    this.auraArchetypeName,
    this.auraHexColor,
    this.energyScore,
    this.horoscopeSnippet,
    this.lastReadingDate,
  });

  Map<String, dynamic> toJson() => {
        'auraArchetypeName': auraArchetypeName,
        'auraHexColor': auraHexColor,
        'energyScore': energyScore,
        'horoscopeSnippet': horoscopeSnippet,
        'lastReadingDate': lastReadingDate,
      };

  factory FriendSharedSummary.fromJson(Map<String, dynamic> json) =>
      FriendSharedSummary(
        auraArchetypeName: json['auraArchetypeName'] as String?,
        auraHexColor: json['auraHexColor'] as String?,
        energyScore: json['energyScore'] as int?,
        horoscopeSnippet: json['horoscopeSnippet'] as String?,
        lastReadingDate: json['lastReadingDate'] as String?,
      );
}

class FriendProfile {
  final String friendId;
  final String displayName;
  final String? zodiacSign;
  final FriendSharedSummary? latestSharedSummary;
  final int? compatibilityScore;

  const FriendProfile({
    required this.friendId,
    required this.displayName,
    this.zodiacSign,
    this.latestSharedSummary,
    this.compatibilityScore,
  });

  Map<String, dynamic> toJson() => {
        'friendId': friendId,
        'displayName': displayName,
        'zodiacSign': zodiacSign,
        'latestSharedSummary': latestSharedSummary?.toJson(),
        'compatibilityScore': compatibilityScore,
      };

  factory FriendProfile.fromJson(Map<String, dynamic> json) => FriendProfile(
        friendId: json['friendId'] as String,
        displayName: json['displayName'] as String,
        zodiacSign: json['zodiacSign'] as String?,
        latestSharedSummary: json['latestSharedSummary'] != null
            ? FriendSharedSummary.fromJson(
                json['latestSharedSummary'] as Map<String, dynamic>)
            : null,
        compatibilityScore: json['compatibilityScore'] as int?,
      );

  FriendProfile copyWith({
    String? friendId,
    String? displayName,
    String? zodiacSign,
    FriendSharedSummary? latestSharedSummary,
    int? compatibilityScore,
  }) =>
      FriendProfile(
        friendId: friendId ?? this.friendId,
        displayName: displayName ?? this.displayName,
        zodiacSign: zodiacSign ?? this.zodiacSign,
        latestSharedSummary: latestSharedSummary ?? this.latestSharedSummary,
        compatibilityScore: compatibilityScore ?? this.compatibilityScore,
      );
}
