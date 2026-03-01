class Horoscope {
  final String text;
  final String luckyColor;
  final String focusTheme;
  final String doAdvice;
  final String dontAdvice;

  const Horoscope({
    required this.text,
    required this.luckyColor,
    required this.focusTheme,
    required this.doAdvice,
    required this.dontAdvice,
  });

  Map<String, dynamic> toJson() => {
        'text': text,
        'luckyColor': luckyColor,
        'focusTheme': focusTheme,
        'doAdvice': doAdvice,
        'dontAdvice': dontAdvice,
      };

  factory Horoscope.fromJson(Map<String, dynamic> json) => Horoscope(
        text: json['text'] as String,
        luckyColor: json['luckyColor'] as String,
        focusTheme: json['focusTheme'] as String,
        doAdvice: json['doAdvice'] as String,
        dontAdvice: json['dontAdvice'] as String,
      );
}

class DailyProfile {
  final String date; // YYYY-MM-DD
  final String? auraReadingId;
  final String? palmReadingId;
  final Horoscope? horoscope;

  const DailyProfile({
    required this.date,
    this.auraReadingId,
    this.palmReadingId,
    this.horoscope,
  });

  Map<String, dynamic> toJson() => {
        'date': date,
        'auraReadingId': auraReadingId,
        'palmReadingId': palmReadingId,
        'horoscope': horoscope?.toJson(),
      };

  factory DailyProfile.fromJson(Map<String, dynamic> json) => DailyProfile(
        date: json['date'] as String,
        auraReadingId: json['auraReadingId'] as String?,
        palmReadingId: json['palmReadingId'] as String?,
        horoscope: json['horoscope'] != null
            ? Horoscope.fromJson(json['horoscope'] as Map<String, dynamic>)
            : null,
      );

  DailyProfile copyWith({
    String? date,
    String? auraReadingId,
    String? palmReadingId,
    Horoscope? horoscope,
  }) =>
      DailyProfile(
        date: date ?? this.date,
        auraReadingId: auraReadingId ?? this.auraReadingId,
        palmReadingId: palmReadingId ?? this.palmReadingId,
        horoscope: horoscope ?? this.horoscope,
      );
}
