import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/models.dart';
import '../services/services.dart';
import 'service_providers.dart';

class FriendsState {
  final List<FriendProfile> friends;
  final bool isLoading;
  final String? error;

  const FriendsState({
    this.friends = const [],
    this.isLoading = false,
    this.error,
  });

  FriendsState copyWith({
    List<FriendProfile>? friends,
    bool? isLoading,
    String? error,
  }) =>
      FriendsState(
        friends: friends ?? this.friends,
        isLoading: isLoading ?? this.isLoading,
        error: error,
      );
}

class FriendsNotifier extends StateNotifier<FriendsState> {
  final StorageService _storage;
  final FriendEngine _friendEngine;

  FriendsNotifier(this._storage, this._friendEngine)
      : super(const FriendsState()) {
    _load();
  }

  void _load() {
    final friends = _storage.getAllFriends();
    state = state.copyWith(friends: friends);
  }

  Future<void> addFriendByCode(String code) async {
    if (!_friendEngine.isValidInviteCode(code)) {
      state = state.copyWith(error: 'Invalid invite code format');
      return;
    }

    // In local mode, create a simulated friend profile
    final friend = FriendProfile(
      friendId: 'friend_${code.toLowerCase()}',
      displayName: 'Friend $code',
      latestSharedSummary: const FriendSharedSummary(
        auraArchetypeName: 'blue',
        auraHexColor: '#4A90D9',
        energyScore: 60,
        horoscopeSnippet: 'A thoughtful day awaits.',
      ),
      compatibilityScore: 65,
    );

    await _storage.saveFriend(friend);
    _load();
  }

  Future<void> addMockFriends() async {
    final mocks = DemoService.generateMockFriends();
    for (final friend in mocks) {
      await _storage.saveFriend(friend);
    }
    _load();
  }

  Future<void> removeFriend(String friendId) async {
    await _storage.removeFriend(friendId);
    _load();
  }

  void clearError() {
    state = state.copyWith(error: null);
  }

  void refresh() => _load();
}

final friendsProvider =
    StateNotifierProvider<FriendsNotifier, FriendsState>((ref) {
  return FriendsNotifier(
    ref.read(storageServiceProvider),
    ref.read(friendEngineProvider),
  );
});
