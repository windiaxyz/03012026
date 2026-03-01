import 'dart:typed_data';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import '../models/models.dart';
import '../services/services.dart';
import 'service_providers.dart';
import 'user_provider.dart';

/// State for the reading flow.
class ReadingState {
  final bool isProcessing;
  final AuraReading? latestAura;
  final PalmReading? latestPalm;
  final DailyProfile? todayProfile;
  final List<AuraReading> auraHistory;
  final List<PalmReading> palmHistory;
  final String? error;

  const ReadingState({
    this.isProcessing = false,
    this.latestAura,
    this.latestPalm,
    this.todayProfile,
    this.auraHistory = const [],
    this.palmHistory = const [],
    this.error,
  });

  ReadingState copyWith({
    bool? isProcessing,
    AuraReading? latestAura,
    PalmReading? latestPalm,
    DailyProfile? todayProfile,
    List<AuraReading>? auraHistory,
    List<PalmReading>? palmHistory,
    String? error,
  }) =>
      ReadingState(
        isProcessing: isProcessing ?? this.isProcessing,
        latestAura: latestAura ?? this.latestAura,
        latestPalm: latestPalm ?? this.latestPalm,
        todayProfile: todayProfile ?? this.todayProfile,
        auraHistory: auraHistory ?? this.auraHistory,
        palmHistory: palmHistory ?? this.palmHistory,
        error: error,
      );
}

class ReadingNotifier extends StateNotifier<ReadingState> {
  final StorageService _storage;
  final ImageMetricsService _imageMetrics;
  final AuraEngine _auraEngine;
  final PalmEngine _palmEngine;
  final HoroscopeEngine _horoscopeEngine;
  final Ref _ref;

  ReadingNotifier(
    this._storage,
    this._imageMetrics,
    this._auraEngine,
    this._palmEngine,
    this._horoscopeEngine,
    this._ref,
  ) : super(const ReadingState()) {
    _loadHistory();
  }

  void _loadHistory() {
    final today = DateFormat('yyyy-MM-dd').format(DateTime.now());
    final auraReadings = _storage.getAllAuraReadings();
    final palmReadings = _storage.getAllPalmReadings();
    final todayProfile = _storage.getDailyProfile(today);

    state = state.copyWith(
      auraHistory: auraReadings,
      palmHistory: palmReadings,
      todayProfile: todayProfile,
      latestAura: auraReadings.isNotEmpty ? auraReadings.first : null,
      latestPalm: palmReadings.isNotEmpty ? palmReadings.first : null,
    );
  }

  Future<AuraReading> processAuraScan({
    required Uint8List imageBytes,
    required List<String> moodTags,
    required int energySlider,
  }) async {
    state = state.copyWith(isProcessing: true, error: null);

    try {
      final metrics = _imageMetrics.computeFromBytes(imageBytes);
      final composite = _imageMetrics.computeComposite(
        metrics: metrics,
        moodTags: moodTags,
        energySlider: energySlider,
      );

      final archetype = _auraEngine.mapToArchetype(composite);
      final energyScore = _auraEngine.computeEnergyScore(composite);
      final interpretation =
          _auraEngine.generateInterpretation(archetype, energyScore);
      final prompts = _auraEngine.generatePrompts(archetype);

      final reading = AuraReading(
        id: const Uuid().v4(),
        dateTime: DateTime.now(),
        auraArchetype: archetype,
        hexColor: archetype.hexColor,
        metrics: metrics,
        energyScore: energyScore,
        moodTags: moodTags,
        interpretation: interpretation,
        prompts: prompts,
      );

      await _storage.saveAuraReading(reading);
      await _updateDailyProfile(auraReadingId: reading.id);

      final allAura = _storage.getAllAuraReadings();
      state = state.copyWith(
        isProcessing: false,
        latestAura: reading,
        auraHistory: allAura,
      );

      return reading;
    } catch (e) {
      state = state.copyWith(isProcessing: false, error: e.toString());
      rethrow;
    }
  }

  Future<AuraReading> processAuraDemo() async {
    final reading = DemoService.generateFakeAuraReading();
    await _storage.saveAuraReading(reading);
    await _updateDailyProfile(auraReadingId: reading.id);

    final allAura = _storage.getAllAuraReadings();
    state = state.copyWith(
      latestAura: reading,
      auraHistory: allAura,
    );
    return reading;
  }

  Future<PalmReading> processPalmReading({
    required PalmTraits traits,
    double qualityScore = 0.75,
  }) async {
    state = state.copyWith(isProcessing: true, error: null);

    try {
      final reading = _palmEngine.generateReading(
        id: const Uuid().v4(),
        traits: traits,
        qualityScore: qualityScore,
      );

      await _storage.savePalmReading(reading);
      await _updateDailyProfile(palmReadingId: reading.id);

      final allPalm = _storage.getAllPalmReadings();
      state = state.copyWith(
        isProcessing: false,
        latestPalm: reading,
        palmHistory: allPalm,
      );

      return reading;
    } catch (e) {
      state = state.copyWith(isProcessing: false, error: e.toString());
      rethrow;
    }
  }

  Future<PalmReading> processPalmDemo() async {
    final reading = DemoService.generateFakePalmReading();
    await _storage.savePalmReading(reading);
    await _updateDailyProfile(palmReadingId: reading.id);

    final allPalm = _storage.getAllPalmReadings();
    state = state.copyWith(
      latestPalm: reading,
      palmHistory: allPalm,
    );
    return reading;
  }

  Future<void> _updateDailyProfile({
    String? auraReadingId,
    String? palmReadingId,
  }) async {
    final today = DateFormat('yyyy-MM-dd').format(DateTime.now());
    var profile = _storage.getDailyProfile(today) ??
        DailyProfile(date: today);

    profile = profile.copyWith(
      auraReadingId: auraReadingId,
      palmReadingId: palmReadingId,
    );

    // Generate horoscope if we have enough data
    final user = _ref.read(userProvider);
    if (user != null) {
      AuraArchetype? archetype;
      PalmTraits? palmTraits;

      if (profile.auraReadingId != null) {
        final aura = _storage.getAuraReading(profile.auraReadingId!);
        archetype = aura?.auraArchetype;
      }
      if (profile.palmReadingId != null) {
        final palm = _storage.getPalmReading(profile.palmReadingId!);
        palmTraits = palm?.traits;
      }

      final horoscope = _horoscopeEngine.generateDaily(
        userId: user.userId,
        date: today,
        auraArchetype: archetype,
        palmTraits: palmTraits,
        zodiacSign: user.zodiacSign,
      );
      profile = profile.copyWith(horoscope: horoscope);
    }

    await _storage.saveDailyProfile(profile);
    state = state.copyWith(todayProfile: profile);
  }

  void refresh() => _loadHistory();
}

final readingProvider =
    StateNotifierProvider<ReadingNotifier, ReadingState>((ref) {
  return ReadingNotifier(
    ref.read(storageServiceProvider),
    ref.read(imageMetricsServiceProvider),
    ref.read(auraEngineProvider),
    ref.read(palmEngineProvider),
    ref.read(horoscopeEngineProvider),
    ref,
  );
});
