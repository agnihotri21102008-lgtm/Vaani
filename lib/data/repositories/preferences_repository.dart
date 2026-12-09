import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/glass/app_glass.dart';
import '../catalog/voice_catalog.dart';

class AppPreferences {
  const AppPreferences({
    required this.themeMode,
    required this.glassEffectMode,
    required this.defaultVoiceId,
    required this.wifiOnlyDownloads,
    required this.onboardingCompleted,
    required this.defaultSpeed,
    required this.selectedSpeakerId,
  });

  final ThemeMode themeMode;
  final AppGlassEffectMode glassEffectMode;
  final String defaultVoiceId;
  final bool wifiOnlyDownloads;
  final bool onboardingCompleted;
  final double defaultSpeed;
  final int selectedSpeakerId;

  AppPreferences copyWith({
    ThemeMode? themeMode,
    AppGlassEffectMode? glassEffectMode,
    String? defaultVoiceId,
    bool? wifiOnlyDownloads,
    bool? onboardingCompleted,
    double? defaultSpeed,
    int? selectedSpeakerId,
  }) {
    return AppPreferences(
      themeMode: themeMode ?? this.themeMode,
      glassEffectMode: glassEffectMode ?? this.glassEffectMode,
      defaultVoiceId: defaultVoiceId ?? this.defaultVoiceId,
      wifiOnlyDownloads: wifiOnlyDownloads ?? this.wifiOnlyDownloads,
      onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
      defaultSpeed: defaultSpeed ?? this.defaultSpeed,
      selectedSpeakerId: selectedSpeakerId ?? this.selectedSpeakerId,
    );
  }
}

class PreferencesController extends Notifier<AppPreferences> {
  static const _kThemeMode = 'vaani_theme_mode';
  static const _kGlassMode = 'vaani_glass_mode';
  static const _kDefaultVoice = 'vaani_default_voice';
  static const _kWifiOnly = 'vaani_wifi_only';
  static const _kOnboardingDone = 'vaani_onboarding_done';
  static const _kDefaultSpeed = 'vaani_default_speed';
  static const _kSpeakerId = 'vaani_speaker_id';

  late SharedPreferences _prefs;

  @override
  AppPreferences build() {
    _prefs = ref.watch(sharedPreferencesProvider);
    var savedVoice =
        _prefs.getString(_kDefaultVoice) ?? VoiceCatalog.defaultVoiceId;
    if (savedVoice.endsWith('-fp16')) {
      savedVoice = '${savedVoice.substring(0, savedVoice.length - 5)}-int8';
      unawaited(_prefs.setString(_kDefaultVoice, savedVoice));
    }

    return AppPreferences(
      themeMode: _parseTheme(_prefs.getString(_kThemeMode)),
      glassEffectMode: _parseGlass(_prefs.getString(_kGlassMode)),
      defaultVoiceId: savedVoice,
      wifiOnlyDownloads: _prefs.getBool(_kWifiOnly) ?? false,
      onboardingCompleted: _prefs.getBool(_kOnboardingDone) ?? false,
      defaultSpeed: _prefs.getDouble(_kDefaultSpeed) ?? 1.0,
      selectedSpeakerId: _prefs.getInt(_kSpeakerId) ?? 0,
    );
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    state = state.copyWith(themeMode: mode);
    await _prefs.setString(_kThemeMode, mode.name);
  }

  Future<void> setGlassEffectMode(AppGlassEffectMode mode) async {
    state = state.copyWith(glassEffectMode: mode);
    await _prefs.setString(_kGlassMode, mode.name);
  }

  Future<void> setDefaultVoiceId(String voiceId) async {
    state = state.copyWith(defaultVoiceId: voiceId, selectedSpeakerId: 0);
    await _prefs.setString(_kDefaultVoice, voiceId);
    await _prefs.setInt(_kSpeakerId, 0);
  }

  Future<void> setSelectedSpeakerId(int speakerId) async {
    state = state.copyWith(selectedSpeakerId: speakerId);
    await _prefs.setInt(_kSpeakerId, speakerId);
  }

  Future<void> setWifiOnlyDownloads(bool value) async {
    state = state.copyWith(wifiOnlyDownloads: value);
    await _prefs.setBool(_kWifiOnly, value);
  }

  Future<void> setOnboardingCompleted(bool value) async {
    state = state.copyWith(onboardingCompleted: value);
    await _prefs.setBool(_kOnboardingDone, value);
  }

  Future<void> setDefaultSpeed(double speed) async {
    final clamped = double.parse(speed.clamp(0.5, 2.0).toStringAsFixed(2));
    state = state.copyWith(defaultSpeed: clamped);
    await _prefs.setDouble(_kDefaultSpeed, clamped);
  }

  static ThemeMode _parseTheme(String? raw) {
    return switch (raw) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
  }

  static AppGlassEffectMode _parseGlass(String? raw) {
    return switch (raw) {
      'reduced' => AppGlassEffectMode.reduced,
      'off' => AppGlassEffectMode.off,
      _ => AppGlassEffectMode.auto,
    };
  }
}

final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('sharedPreferencesProvider must be overridden');
});

final preferencesProvider =
    NotifierProvider<PreferencesController, AppPreferences>(
  PreferencesController.new,
);
