import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../models/models.dart';
import '../services/services.dart';
import 'service_providers.dart';

class UserNotifier extends StateNotifier<UserProfile?> {
  final StorageService _storage;
  final FriendEngine _friendEngine;

  UserNotifier(this._storage, this._friendEngine) : super(null) {
    _load();
  }

  void _load() {
    state = _storage.getUserProfile();
  }

  Future<void> createProfile({
    required String displayName,
    String? zodiacSign,
  }) async {
    final userId = const Uuid().v4();
    final inviteCode = _friendEngine.generateInviteCode(userId);
    final profile = UserProfile(
      userId: userId,
      displayName: displayName,
      zodiacSign: zodiacSign,
      inviteCode: inviteCode,
    );
    await _storage.saveUserProfile(profile);
    state = profile;
  }

  Future<void> updateProfile({
    String? displayName,
    String? zodiacSign,
    bool? shareEnabled,
  }) async {
    if (state == null) return;
    final updated = state!.copyWith(
      displayName: displayName,
      zodiacSign: zodiacSign,
      shareEnabled: shareEnabled,
    );
    await _storage.saveUserProfile(updated);
    state = updated;
  }

  Future<void> deleteAll() async {
    await _storage.deleteAllData();
    state = null;
  }
}

final userProvider =
    StateNotifierProvider<UserNotifier, UserProfile?>((ref) {
  return UserNotifier(
    ref.read(storageServiceProvider),
    ref.read(friendEngineProvider),
  );
});
