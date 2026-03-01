import '../models/models.dart';

/// Cloud service interface.
/// Local implementation works offline; Firebase implementation is stubbed.
abstract class CloudService {
  Future<void> init();
  bool get isConfigured;
  Future<void> syncUserProfile(UserProfile profile);
  Future<void> syncAuraSummary(String uid, AuraReading reading);
  Future<void> createInvite(String code, String uid);
  Future<String?> resolveInvite(String code);
  Future<void> addFriendship(String myUid, String friendUid);
  Future<List<FriendProfile>> fetchFriends(String uid);
}

/// Local-only implementation — no cloud connectivity needed.
class LocalCloudService implements CloudService {
  @override
  Future<void> init() async {
    // No-op for local mode
  }

  @override
  bool get isConfigured => false;

  @override
  Future<void> syncUserProfile(UserProfile profile) async {
    // No-op: local mode stores everything via StorageService
  }

  @override
  Future<void> syncAuraSummary(String uid, AuraReading reading) async {
    // No-op
  }

  @override
  Future<void> createInvite(String code, String uid) async {
    // No-op: invite codes are generated locally
  }

  @override
  Future<String?> resolveInvite(String code) async {
    // In local mode, we simulate resolving invite codes
    return null;
  }

  @override
  Future<void> addFriendship(String myUid, String friendUid) async {
    // No-op: friendships stored locally
  }

  @override
  Future<List<FriendProfile>> fetchFriends(String uid) async {
    return []; // Use StorageService.getAllFriends() instead
  }
}

/// Firebase implementation stub.
/// TODO: Add google-services.json (Android) and GoogleService-Info.plist (iOS)
/// TODO: Enable Firebase Anonymous Auth
/// TODO: Create Firestore collections: users, invites, friendships
class FirebaseCloudService implements CloudService {
  @override
  Future<void> init() async {
    // TODO: await Firebase.initializeApp();
    throw UnimplementedError(
      'Firebase is not configured. Add google-services.json and '
      'GoogleService-Info.plist, then uncomment firebase_core initialization.',
    );
  }

  @override
  bool get isConfigured => false;

  @override
  Future<void> syncUserProfile(UserProfile profile) async {
    // TODO: Firestore users/{uid} set profile + settings + latestSummary
    // IMPORTANT: Never store raw photos — only derived summaries
  }

  @override
  Future<void> syncAuraSummary(String uid, AuraReading reading) async {
    // TODO: Firestore users/{uid}/latestSummary update
  }

  @override
  Future<void> createInvite(String code, String uid) async {
    // TODO: Firestore invites/{code} set {uid, expiresAt}
  }

  @override
  Future<String?> resolveInvite(String code) async {
    // TODO: Firestore invites/{code} get uid
    return null;
  }

  @override
  Future<void> addFriendship(String myUid, String friendUid) async {
    // TODO: Firestore friendships/{uid}_{friendUid} set {status, createdAt}
  }

  @override
  Future<List<FriendProfile>> fetchFriends(String uid) async {
    // TODO: Query Firestore friendships collection
    return [];
  }
}
