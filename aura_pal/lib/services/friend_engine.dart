import 'dart:math';
import '../models/models.dart';

/// Handles invite code generation, parsing, and compatibility scoring.
///
/// For entertainment and self-reflection only.
class FriendEngine {
  /// Generate a 6-character alphanumeric invite code from a userId.
  String generateInviteCode(String userId) {
    const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789'; // no ambiguous chars
    final hash = _hashString(userId);
    final rng = Random(hash);
    return List.generate(6, (_) => chars[rng.nextInt(chars.length)]).join();
  }

  /// Validate an invite code format (6 alphanumeric characters).
  bool isValidInviteCode(String code) {
    return RegExp(r'^[A-Z0-9]{6}$').hasMatch(code.toUpperCase());
  }

  /// Parse and normalize an invite code.
  String? parseInviteCode(String input) {
    final cleaned = input.trim().toUpperCase().replaceAll(RegExp(r'[^A-Z0-9]'), '');
    if (isValidInviteCode(cleaned)) return cleaned;
    return null;
  }

  /// Compute compatibility score (0–100) between two users.
  ///
  /// Based on:
  /// - Aura distance matrix (how complementary are their aura archetypes)
  /// - Palm trait overlap (how similar are their palm traits)
  /// - Mood overlap is optional; defaults to 50 if not available.
  int computeCompatibility({
    AuraArchetype? myAura,
    AuraArchetype? friendAura,
    PalmTraits? myPalm,
    PalmTraits? friendPalm,
    List<String>? myMoods,
    List<String>? friendMoods,
  }) {
    double auraScore = 50;
    double palmScore = 50;
    double moodScore = 50;

    if (myAura != null && friendAura != null) {
      auraScore = _auraCompatibility(myAura, friendAura);
    }

    if (myPalm != null && friendPalm != null) {
      palmScore = _palmOverlap(myPalm, friendPalm);
    }

    if (myMoods != null &&
        myMoods.isNotEmpty &&
        friendMoods != null &&
        friendMoods.isNotEmpty) {
      moodScore = _moodOverlap(myMoods, friendMoods);
    }

    // Weighted average
    final composite = auraScore * 0.4 + palmScore * 0.3 + moodScore * 0.3;
    return composite.round().clamp(0, 100);
  }

  /// Generate a compatibility summary.
  Map<String, String> generateCompatibilitySummary(int score) {
    if (score >= 75) {
      return {
        'greatFor': 'Deep conversations, creative collaborations, and mutual growth',
        'watchOut': 'You may be so aligned that you avoid necessary disagreements',
        'tryThis': 'Challenge each other with a new shared activity this week',
      };
    } else if (score >= 50) {
      return {
        'greatFor': 'Balanced perspectives, learning from differences, and complementary strengths',
        'watchOut': 'Different energy levels might cause misunderstandings',
        'tryThis': 'Share your current daily horoscopes and discuss what resonates',
      };
    } else {
      return {
        'greatFor': 'Expanding your worldview and discovering new interests',
        'watchOut': 'Very different communication styles — be patient and curious',
        'tryThis': 'Find one thing you both enjoy and make it a regular ritual',
      };
    }
  }

  // -- Private helpers --

  double _auraCompatibility(AuraArchetype a, AuraArchetype b) {
    // Complementary pairs score highest; same scores well; opposites are moderate
    const complementary = {
      AuraArchetype.blue: AuraArchetype.orange,
      AuraArchetype.orange: AuraArchetype.blue,
      AuraArchetype.green: AuraArchetype.red,
      AuraArchetype.red: AuraArchetype.green,
      AuraArchetype.purple: AuraArchetype.yellow,
      AuraArchetype.yellow: AuraArchetype.purple,
      AuraArchetype.indigo: AuraArchetype.indigo,
    };

    if (a == b) return 80;
    if (complementary[a] == b) return 90;

    // Distance-based: nearby in enum = similar energy
    final dist = (a.index - b.index).abs();
    if (dist <= 1) return 70;
    if (dist <= 2) return 60;
    return 50;
  }

  double _palmOverlap(PalmTraits a, PalmTraits b) {
    int matches = 0;
    if (a.heartLine == b.heartLine) matches++;
    if (a.headLine == b.headLine) matches++;
    if (a.lifeLine == b.lifeLine) matches++;
    // 0 matches = 40, 1 = 55, 2 = 70, 3 = 85
    return 40.0 + matches * 15.0;
  }

  double _moodOverlap(List<String> a, List<String> b) {
    final setA = a.map((m) => m.toLowerCase()).toSet();
    final setB = b.map((m) => m.toLowerCase()).toSet();
    final intersection = setA.intersection(setB).length;
    final union = setA.union(setB).length;
    if (union == 0) return 50;
    return 40 + (intersection / union * 60);
  }

  int _hashString(String s) {
    int hash = 0;
    for (int i = 0; i < s.length; i++) {
      hash = ((hash << 5) - hash + s.codeUnitAt(i)) & 0x7FFFFFFF;
    }
    return hash;
  }
}
