import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/services.dart';
import 'service_providers.dart';

class AppSettings {
  final bool shareResults;
  final bool storeThumbnails;
  final bool cloudMode;
  final bool demoMode;

  const AppSettings({
    this.shareResults = false,
    this.storeThumbnails = false,
    this.cloudMode = false,
    this.demoMode = false,
  });

  AppSettings copyWith({
    bool? shareResults,
    bool? storeThumbnails,
    bool? cloudMode,
    bool? demoMode,
  }) =>
      AppSettings(
        shareResults: shareResults ?? this.shareResults,
        storeThumbnails: storeThumbnails ?? this.storeThumbnails,
        cloudMode: cloudMode ?? this.cloudMode,
        demoMode: demoMode ?? this.demoMode,
      );
}

class SettingsNotifier extends StateNotifier<AppSettings> {
  final StorageService _storage;

  SettingsNotifier(this._storage) : super(const AppSettings()) {
    _load();
  }

  void _load() {
    state = AppSettings(
      shareResults: _storage.getBoolSetting('shareResults'),
      storeThumbnails: _storage.getBoolSetting('storeThumbnails'),
      cloudMode: _storage.getBoolSetting('cloudMode'),
      demoMode: _storage.getBoolSetting('demoMode'),
    );
  }

  Future<void> setShareResults(bool value) async {
    await _storage.setSetting('shareResults', value.toString());
    state = state.copyWith(shareResults: value);
  }

  Future<void> setStoreThumbnails(bool value) async {
    await _storage.setSetting('storeThumbnails', value.toString());
    state = state.copyWith(storeThumbnails: value);
  }

  Future<void> setCloudMode(bool value) async {
    await _storage.setSetting('cloudMode', value.toString());
    state = state.copyWith(cloudMode: value);
  }

  Future<void> setDemoMode(bool value) async {
    await _storage.setSetting('demoMode', value.toString());
    state = state.copyWith(demoMode: value);
  }
}

final settingsProvider =
    StateNotifierProvider<SettingsNotifier, AppSettings>((ref) {
  return SettingsNotifier(ref.read(storageServiceProvider));
});
