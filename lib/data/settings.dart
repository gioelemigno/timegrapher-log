import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart' show ThemeMode;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../domain/limits.dart';
import '../domain/positions.dart';
import '../domain/refresh_table.dart';

/// Overridden in `main()` once SharedPreferences has loaded.
final sharedPrefsProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError('sharedPrefsProvider must be overridden'),
);

/// Defaults for new sessions (section 6.1).
class AppSettings {
  const AppSettings({
    this.sequence = defaultSequence,
    this.periodS = 12,
    this.beatRateBph,
    this.liftAngleDeg = 52,
    this.settleS = 30,
    this.fullUpdatesN = 3,
    this.restMin = 15,
    this.beep = true,
    this.vibration = true,
    this.clockTimer = true,
    this.mountingPhoto = true,
    this.extraPhoto = false,
    this.burnLabel = true,
    this.themeMode = ThemeMode.system,
    this.refreshOverrides = const {},
    this.restLimits = DelayLimits.rest,
    this.placementLimits = DelayLimits.placement,
    this.recheckLateMin = 120,
  });

  final List<SeqEntry> sequence;
  final int periodS;

  /// The Weishi beat rate: a number in bph, or null for Auto.
  final int? beatRateBph;

  /// The lift angle set on the Weishi, in degrees.
  final double liftAngleDeg;
  final int settleS;
  final int fullUpdatesN;
  final int restMin;
  final bool beep;
  final bool vibration;

  /// Also start a timer in the phone's Clock app for the rest.
  final bool clockTimer;
  final bool mountingPhoto;
  final bool extraPhoto;
  final bool burnLabel;
  final ThemeMode themeMode;
  final Map<int, RefreshProfile> refreshOverrides;

  /// Late limits for the rest after winding and for placing each position.
  final DelayLimits restLimits;
  final DelayLimits placementLimits;

  /// The 24 h reading is flagged as late after this many minutes.
  final int recheckLateMin;

  RefreshTable get refreshTable => RefreshTable(overrides: refreshOverrides);

  /// `t_last` in seconds for the current period and "full updates to wait".
  double get tLastSeconds =>
      refreshTable.profileFor(periodS).tLast(fullUpdatesN);

  List<String> get enabledCodes => [
    for (final e in sequence)
      if (e.enabled) e.code,
  ];

  AppSettings copyWith({
    List<SeqEntry>? sequence,
    int? periodS,
    int? beatRateBph,
    bool autoBeatRate = false,
    double? liftAngleDeg,
    int? settleS,
    int? fullUpdatesN,
    int? restMin,
    bool? beep,
    bool? vibration,
    bool? clockTimer,
    bool? mountingPhoto,
    bool? extraPhoto,
    bool? burnLabel,
    ThemeMode? themeMode,
    Map<int, RefreshProfile>? refreshOverrides,
    DelayLimits? restLimits,
    DelayLimits? placementLimits,
    int? recheckLateMin,
  }) {
    return AppSettings(
      sequence: sequence ?? this.sequence,
      periodS: periodS ?? this.periodS,
      beatRateBph: autoBeatRate ? null : (beatRateBph ?? this.beatRateBph),
      liftAngleDeg: liftAngleDeg ?? this.liftAngleDeg,
      settleS: settleS ?? this.settleS,
      fullUpdatesN: fullUpdatesN ?? this.fullUpdatesN,
      restMin: restMin ?? this.restMin,
      beep: beep ?? this.beep,
      vibration: vibration ?? this.vibration,
      clockTimer: clockTimer ?? this.clockTimer,
      mountingPhoto: mountingPhoto ?? this.mountingPhoto,
      extraPhoto: extraPhoto ?? this.extraPhoto,
      burnLabel: burnLabel ?? this.burnLabel,
      themeMode: themeMode ?? this.themeMode,
      refreshOverrides: refreshOverrides ?? this.refreshOverrides,
      restLimits: restLimits ?? this.restLimits,
      placementLimits: placementLimits ?? this.placementLimits,
      recheckLateMin: recheckLateMin ?? this.recheckLateMin,
    );
  }

  factory AppSettings.load(SharedPreferences p) {
    final period = p.getInt('periodS') ?? 12;
    return AppSettings(
      sequence: decodeSequence(p.getString('sequence')),
      periodS: period,
      beatRateBph: p.getInt('beatRateBph'),
      liftAngleDeg: p.getDouble('liftAngleDeg') ?? 52,
      settleS: p.getInt('settleS') ?? 30,
      fullUpdatesN:
          p.getInt('fullUpdatesN') ?? RefreshTable.defaultFullUpdates(period),
      restMin: p.getInt('restMin') ?? 15,
      beep: p.getBool('beep') ?? true,
      vibration: p.getBool('vibration') ?? true,
      clockTimer: p.getBool('clockTimer') ?? true,
      mountingPhoto: p.getBool('mountingPhoto') ?? true,
      extraPhoto: p.getBool('extraPhoto') ?? false,
      burnLabel: p.getBool('burnLabel') ?? true,
      themeMode: ThemeMode.values.firstWhere(
        (m) => m.name == p.getString('themeMode'),
        orElse: () => ThemeMode.system,
      ),
      refreshOverrides: _decodeOverrides(p.getString('refreshOverrides')),
      restLimits: _loadLimits(p, 'rest', DelayLimits.rest),
      placementLimits: _loadLimits(p, 'place', DelayLimits.placement),
      recheckLateMin: p.getInt('recheckLateMin') ?? 120,
    );
  }

  static DelayLimits _loadLimits(
    SharedPreferences p,
    String key,
    DelayLimits fallback,
  ) {
    final grace = p.getInt('${key}GraceS') ?? fallback.graceS;
    final expire = p.getInt('${key}ExpireS') ?? fallback.expireS;
    return DelayLimits(graceS: grace, expireS: expire < grace ? grace : expire);
  }

  Future<void> save(SharedPreferences p) async {
    await p.setInt('restGraceS', restLimits.graceS);
    await p.setInt('restExpireS', restLimits.expireS);
    await p.setInt('placeGraceS', placementLimits.graceS);
    await p.setInt('placeExpireS', placementLimits.expireS);
    await p.setInt('recheckLateMin', recheckLateMin);
    await p.setString('sequence', encodeSequence(sequence));
    await p.setInt('periodS', periodS);
    if (beatRateBph == null) {
      await p.remove('beatRateBph');
    } else {
      await p.setInt('beatRateBph', beatRateBph!);
    }
    await p.setDouble('liftAngleDeg', liftAngleDeg);
    await p.setInt('settleS', settleS);
    await p.setInt('fullUpdatesN', fullUpdatesN);
    await p.setInt('restMin', restMin);
    await p.setBool('beep', beep);
    await p.setBool('vibration', vibration);
    await p.setBool('clockTimer', clockTimer);
    await p.setBool('mountingPhoto', mountingPhoto);
    await p.setBool('extraPhoto', extraPhoto);
    await p.setBool('burnLabel', burnLabel);
    await p.setString('themeMode', themeMode.name);
    await p.setString(
      'refreshOverrides',
      jsonEncode({
        for (final e in refreshOverrides.entries) '${e.key}': e.value.toJson(),
      }),
    );
  }

  static Map<int, RefreshProfile> _decodeOverrides(String? raw) {
    if (raw == null) return const {};
    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      return {
        for (final e in map.entries)
          int.parse(e.key): RefreshProfile.fromJson(
            e.value as Map<String, dynamic>,
          ),
      };
    } catch (_) {
      return const {};
    }
  }
}

class SettingsNotifier extends Notifier<AppSettings> {
  SharedPreferences get _prefs => ref.read(sharedPrefsProvider);

  @override
  AppSettings build() => AppSettings.load(ref.read(sharedPrefsProvider));

  void _update(AppSettings next) {
    state = next;
    unawaited(next.save(_prefs));
  }

  void setSequence(List<SeqEntry> v) => _update(state.copyWith(sequence: v));

  /// Changing the period also resets "full updates to wait" to its default.
  void setPeriod(int v) => _update(
    state.copyWith(
      periodS: v,
      fullUpdatesN: RefreshTable.defaultFullUpdates(v),
    ),
  );

  /// `null` is Auto.
  void setBeatRate(int? v) => _update(
    v == null
        ? state.copyWith(autoBeatRate: true)
        : state.copyWith(beatRateBph: v),
  );

  void setLiftAngle(double v) => _update(state.copyWith(liftAngleDeg: v));

  void setSettle(int v) => _update(state.copyWith(settleS: v));
  void setFullUpdates(int v) => _update(state.copyWith(fullUpdatesN: v));
  void setRest(int v) => _update(state.copyWith(restMin: v));
  void setRestLimits(DelayLimits v) => _update(state.copyWith(restLimits: v));
  void setPlacementLimits(DelayLimits v) =>
      _update(state.copyWith(placementLimits: v));
  void setRecheckLateMin(int v) => _update(state.copyWith(recheckLateMin: v));
  void setBeep(bool v) => _update(state.copyWith(beep: v));
  void setVibration(bool v) => _update(state.copyWith(vibration: v));
  void setClockTimer(bool v) => _update(state.copyWith(clockTimer: v));
  void setMountingPhoto(bool v) => _update(state.copyWith(mountingPhoto: v));
  void setExtraPhoto(bool v) => _update(state.copyWith(extraPhoto: v));
  void setBurnLabel(bool v) => _update(state.copyWith(burnLabel: v));
  void setThemeMode(ThemeMode v) => _update(state.copyWith(themeMode: v));
}

final settingsProvider = NotifierProvider<SettingsNotifier, AppSettings>(
  SettingsNotifier.new,
);
