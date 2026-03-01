import 'dart:convert';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/models.dart';

/// Local persistence using Hive boxes.
/// Stores only derived results and metadata — never raw photos.
class StorageService {
  static const _auraBox = 'aura_readings';
  static const _palmBox = 'palm_readings';
  static const _profileBox = 'daily_profiles';
  static const _userBox = 'user_profile';
  static const _friendsBox = 'friends';
  static const _settingsBox = 'settings';

  Future<void> init() async {
    await Hive.initFlutter();
    await Future.wait([
      Hive.openBox<String>(_auraBox),
      Hive.openBox<String>(_palmBox),
      Hive.openBox<String>(_profileBox),
      Hive.openBox<String>(_userBox),
      Hive.openBox<String>(_friendsBox),
      Hive.openBox<String>(_settingsBox),
    ]);
  }

  // -- Aura Readings --

  Future<void> saveAuraReading(AuraReading reading) async {
    final box = Hive.box<String>(_auraBox);
    await box.put(reading.id, jsonEncode(reading.toJson()));
  }

  AuraReading? getAuraReading(String id) {
    final box = Hive.box<String>(_auraBox);
    final json = box.get(id);
    if (json == null) return null;
    return AuraReading.fromJson(jsonDecode(json) as Map<String, dynamic>);
  }

  List<AuraReading> getAllAuraReadings() {
    final box = Hive.box<String>(_auraBox);
    return box.values
        .map((json) =>
            AuraReading.fromJson(jsonDecode(json) as Map<String, dynamic>))
        .toList()
      ..sort((a, b) => b.dateTime.compareTo(a.dateTime));
  }

  // -- Palm Readings --

  Future<void> savePalmReading(PalmReading reading) async {
    final box = Hive.box<String>(_palmBox);
    await box.put(reading.id, jsonEncode(reading.toJson()));
  }

  PalmReading? getPalmReading(String id) {
    final box = Hive.box<String>(_palmBox);
    final json = box.get(id);
    if (json == null) return null;
    return PalmReading.fromJson(jsonDecode(json) as Map<String, dynamic>);
  }

  List<PalmReading> getAllPalmReadings() {
    final box = Hive.box<String>(_palmBox);
    return box.values
        .map((json) =>
            PalmReading.fromJson(jsonDecode(json) as Map<String, dynamic>))
        .toList()
      ..sort((a, b) => b.dateTime.compareTo(a.dateTime));
  }

  // -- Daily Profiles --

  Future<void> saveDailyProfile(DailyProfile profile) async {
    final box = Hive.box<String>(_profileBox);
    await box.put(profile.date, jsonEncode(profile.toJson()));
  }

  DailyProfile? getDailyProfile(String date) {
    final box = Hive.box<String>(_profileBox);
    final json = box.get(date);
    if (json == null) return null;
    return DailyProfile.fromJson(jsonDecode(json) as Map<String, dynamic>);
  }

  List<DailyProfile> getAllDailyProfiles() {
    final box = Hive.box<String>(_profileBox);
    return box.values
        .map((json) =>
            DailyProfile.fromJson(jsonDecode(json) as Map<String, dynamic>))
        .toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  // -- User Profile --

  Future<void> saveUserProfile(UserProfile profile) async {
    final box = Hive.box<String>(_userBox);
    await box.put('current', jsonEncode(profile.toJson()));
  }

  UserProfile? getUserProfile() {
    final box = Hive.box<String>(_userBox);
    final json = box.get('current');
    if (json == null) return null;
    return UserProfile.fromJson(jsonDecode(json) as Map<String, dynamic>);
  }

  // -- Friends --

  Future<void> saveFriend(FriendProfile friend) async {
    final box = Hive.box<String>(_friendsBox);
    await box.put(friend.friendId, jsonEncode(friend.toJson()));
  }

  Future<void> removeFriend(String friendId) async {
    final box = Hive.box<String>(_friendsBox);
    await box.delete(friendId);
  }

  List<FriendProfile> getAllFriends() {
    final box = Hive.box<String>(_friendsBox);
    return box.values
        .map((json) =>
            FriendProfile.fromJson(jsonDecode(json) as Map<String, dynamic>))
        .toList();
  }

  // -- Settings --

  Future<void> setSetting(String key, String value) async {
    final box = Hive.box<String>(_settingsBox);
    await box.put(key, value);
  }

  String? getSetting(String key) {
    final box = Hive.box<String>(_settingsBox);
    return box.get(key);
  }

  bool getBoolSetting(String key, {bool defaultValue = false}) {
    final val = getSetting(key);
    if (val == null) return defaultValue;
    return val == 'true';
  }

  // -- Data management --

  Future<String> exportAllDataAsJson() async {
    final data = {
      'auraReadings': getAllAuraReadings().map((r) => r.toJson()).toList(),
      'palmReadings': getAllPalmReadings().map((r) => r.toJson()).toList(),
      'dailyProfiles': getAllDailyProfiles().map((p) => p.toJson()).toList(),
      'userProfile': getUserProfile()?.toJson(),
      'friends': getAllFriends().map((f) => f.toJson()).toList(),
    };
    return const JsonEncoder.withIndent('  ').convert(data);
  }

  Future<void> deleteAllData() async {
    await Future.wait([
      Hive.box<String>(_auraBox).clear(),
      Hive.box<String>(_palmBox).clear(),
      Hive.box<String>(_profileBox).clear(),
      Hive.box<String>(_userBox).clear(),
      Hive.box<String>(_friendsBox).clear(),
      Hive.box<String>(_settingsBox).clear(),
    ]);
  }
}
