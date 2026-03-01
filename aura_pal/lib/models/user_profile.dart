class UserProfile {
  final String userId;
  final String displayName;
  final String? zodiacSign;
  final bool shareEnabled;
  final String inviteCode;

  const UserProfile({
    required this.userId,
    required this.displayName,
    this.zodiacSign,
    this.shareEnabled = false,
    required this.inviteCode,
  });

  Map<String, dynamic> toJson() => {
        'userId': userId,
        'displayName': displayName,
        'zodiacSign': zodiacSign,
        'shareEnabled': shareEnabled,
        'inviteCode': inviteCode,
      };

  factory UserProfile.fromJson(Map<String, dynamic> json) => UserProfile(
        userId: json['userId'] as String,
        displayName: json['displayName'] as String,
        zodiacSign: json['zodiacSign'] as String?,
        shareEnabled: json['shareEnabled'] as bool? ?? false,
        inviteCode: json['inviteCode'] as String,
      );

  UserProfile copyWith({
    String? userId,
    String? displayName,
    String? zodiacSign,
    bool? shareEnabled,
    String? inviteCode,
  }) =>
      UserProfile(
        userId: userId ?? this.userId,
        displayName: displayName ?? this.displayName,
        zodiacSign: zodiacSign ?? this.zodiacSign,
        shareEnabled: shareEnabled ?? this.shareEnabled,
        inviteCode: inviteCode ?? this.inviteCode,
      );
}
