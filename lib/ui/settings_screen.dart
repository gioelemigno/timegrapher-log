import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/settings.dart';
import '../domain/limits.dart';
import '../services/clock_timer_service.dart';
import '../services/reminder_service.dart';
import '../theme/tg_colors.dart';
import 'common.dart';
import 'format.dart';
import 'pickers.dart';
import 'sequence_editor_screen.dart';

/// Defaults for new sessions (section 6.1).
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  Future<void> _pickPeriod(
    BuildContext context,
    SettingsNotifier notifier,
    int current,
  ) async {
    final picked = await showPeriodSheet(context, current);
    if (picked != null) notifier.setPeriod(picked);
  }

  /// Shows the reminder of the 24 h reading after 10 s, on its own channel.
  Future<void> _testRecheckReminder(BuildContext context, WidgetRef ref) async {
    final service = ref.read(reminderServiceProvider);
    final messenger = ScaffoldMessenger.of(context);
    await service.requestPermission();
    // Session 0 does not exist: the test never touches a real reminder.
    final r = await service.scheduleRecheck(
      0,
      DateTime.now().add(const Duration(seconds: 10)),
      body: '24 h reading of Test watch: time to measure again.',
    );
    messenger
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          persist: false,
          duration: const Duration(seconds: 8),
          content: Text(
            r.ok
                ? 'Set (${r.detail}). It appears in 10 s: leave the app now.'
                : 'Not set: ${r.detail}.',
          ),
        ),
      );
  }

  Future<void> _testReminder(BuildContext context, WidgetRef ref) async {
    final service = ref.read(reminderServiceProvider);
    final messenger = ScaffoldMessenger.of(context);
    await service.requestPermission();
    final r = await service.scheduleRestEnd(
      DateTime.now().add(const Duration(seconds: 10)),
      title: 'Test reminder',
      body: 'This is how the end of the rest will look.',
    );
    var clockNote = '';
    if (ref.read(settingsProvider).clockTimer) {
      final t = await ref.read(clockTimerServiceProvider).setTimer(
            const Duration(seconds: 10),
            label: 'Test reminder',
          );
      clockNote = t.ok ? ' Clock timer: started.' : ' Clock timer: ${t.detail}.';
    }
    messenger
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          persist: false,
          duration: const Duration(seconds: 8),
          content: Text(
            r.ok
                ? 'Set (${r.detail}). It appears in 10 s: leave the app now.$clockNote'
                : 'Not set: ${r.detail}.$clockNote',
          ),
        ),
      );
  }

  /// A lower expiry also lowers the grace, so grace never exceeds expiry.
  DelayLimits _withExpire(DelayLimits l, int expireS) => DelayLimits(
    graceS: l.graceS > expireS ? expireS : l.graceS,
    expireS: expireS,
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(settingsProvider);
    final n = ref.read(settingsProvider.notifier);

    return Scaffold(
      appBar: const TgAppBar(title: 'Settings'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
        children: [
          const SectionLabel('Weishi'),
          SettingRow(
            title: 'Test period',
            value: '${s.periodS} s',
            onTap: () => _pickPeriod(context, n, s.periodS),
          ),
          SettingRow(
            title: 'Beat rate',
            subtitle: 'Auto, or a fixed number set on the Weishi',
            value: s.beatRateBph == null ? 'Auto' : '${s.beatRateBph} bph',
            onTap: () async {
              final c = await showBeatRateSheet(context, s.beatRateBph);
              if (c != null) n.setBeatRate(c.bph);
            },
          ),
          SettingRow(
            title: 'Lift angle',
            subtitle: 'Default for each new session',
            value: '${fmtNum(s.liftAngleDeg)}°',
            onTap: () async {
              final v = await showLiftAngleDialog(context, s.liftAngleDeg);
              if (v != null) n.setLiftAngle(v);
            },
          ),
          const SectionLabel('Procedure'),
          SettingRow(
            title: 'Position sequence',
            subtitle: s.enabledCodes.join(' · '),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const SequenceEditorScreen(),
              ),
            ),
          ),
          SettingRow(
            title: 'Settle after placing',
            value: '${s.settleS} s',
            onTap: () async {
              final v = await showNumberDialog(
                context,
                title: 'Settle after placing',
                initial: s.settleS,
                min: 5,
                max: 300,
                step: 5,
                unit: 's',
              );
              if (v != null) n.setSettle(v);
            },
          ),
          SettingRow(
            title: 'Full updates to wait',
            subtitle:
                'After the Weishi reset · ≈ ${s.tLastSeconds.round()} s now',
            value: '${s.fullUpdatesN}',
            onTap: () async {
              final v = await showNumberDialog(
                context,
                title: 'Full updates to wait',
                initial: s.fullUpdatesN,
                min: 1,
                max: 10,
              );
              if (v != null) n.setFullUpdates(v);
            },
          ),
          SettingRow(
            title: 'Rest after winding',
            value: '${s.restMin} min',
            onTap: () async {
              final v = await showNumberDialog(
                context,
                title: 'Rest after winding',
                initial: s.restMin,
                min: 0,
                max: 120,
                step: 5,
                unit: 'min',
              );
              if (v != null) n.setRest(v);
            },
          ),
          const SectionLabel('Delay limits'),
          SettingRow(
            title: 'Rest overrun: flagged late after',
            subtitle: 'After the rest ends. Up to here only a warning is shown',
            value: '${s.restLimits.graceS ~/ 60} min',
            onTap: () async {
              final v = await showNumberDialog(
                context,
                title: 'Rest overrun: flagged late after',
                initial: s.restLimits.graceS ~/ 60,
                min: 0,
                max: 120,
                unit: 'min',
              );
              if (v != null) {
                n.setRestLimits(s.restLimits.copyWith(graceS: v * 60));
              }
            },
          ),
          SettingRow(
            title: 'Rest overrun: invalid after',
            subtitle: 'The session can be started over or kept as invalid',
            value: '${s.restLimits.expireS ~/ 60} min',
            onTap: () async {
              final v = await showNumberDialog(
                context,
                title: 'Rest overrun: invalid after',
                initial: s.restLimits.expireS ~/ 60,
                min: 0,
                max: 240,
                unit: 'min',
              );
              if (v != null) n.setRestLimits(_withExpire(s.restLimits, v * 60));
            },
          ),
          SettingRow(
            title: 'Placing a position: flagged late after',
            subtitle: 'From showing the position to pressing Placed',
            value: '${s.placementLimits.graceS} s',
            onTap: () async {
              final v = await showNumberDialog(
                context,
                title: 'Placing: flagged late after',
                initial: s.placementLimits.graceS,
                min: 0,
                max: 1800,
                step: 10,
                unit: 's',
              );
              if (v != null) {
                n.setPlacementLimits(s.placementLimits.copyWith(graceS: v));
              }
            },
          ),
          SettingRow(
            title: 'Placing a position: invalid after',
            subtitle: 'That position is marked invalid, the session goes on',
            value: '${s.placementLimits.expireS} s',
            onTap: () async {
              final v = await showNumberDialog(
                context,
                title: 'Placing: invalid after',
                initial: s.placementLimits.expireS,
                min: 0,
                max: 3600,
                step: 10,
                unit: 's',
              );
              if (v != null) {
                n.setPlacementLimits(_withExpire(s.placementLimits, v));
              }
            },
          ),
          SettingRow(
            title: '24 h reading: flagged late after',
            subtitle: 'After the 24 h are over; it is never discarded',
            value: '${s.recheckLateMin} min',
            onTap: () async {
              final v = await showNumberDialog(
                context,
                title: '24 h reading: flagged late after',
                initial: s.recheckLateMin,
                min: 0,
                max: 720,
                step: 15,
                unit: 'min',
              );
              if (v != null) n.setRecheckLateMin(v);
            },
          ),
          const SectionLabel('Rest reminder'),
          SwitchRow(
            title: 'Timer in the Clock app',
            subtitle: 'Shows the countdown in the status bar and rings at the '
                'end of the rest',
            value: s.clockTimer,
            onChanged: n.setClockTimer,
          ),
          SettingRow(
            title: 'Test the reminder',
            subtitle: 'Shows a notification in 10 s. Leave the app or lock the '
                'screen to check it',
            value: 'Test',
            onTap: () => _testReminder(context, ref),
          ),
          SettingRow(
            title: 'Test the 24 h reminder',
            subtitle: 'The notification of the reading after 24 h, in 10 s. '
                'Leave the app or lock the screen to check it',
            value: 'Test',
            onTap: () => _testRecheckReminder(context, ref),
          ),
          const SectionLabel('Cues'),
          SwitchRow(title: 'Beep', value: s.beep, onChanged: n.setBeep),
          SwitchRow(
            title: 'Vibration',
            value: s.vibration,
            onChanged: n.setVibration,
          ),
          const SectionLabel('Photos'),
          SwitchRow(
            title: 'Mounting photo',
            subtitle: 'Once per session, before winding',
            value: s.mountingPhoto,
            onChanged: n.setMountingPhoto,
          ),
          SwitchRow(
            title: 'Extra photo per position',
            subtitle: 'Optional second picture',
            value: s.extraPhoto,
            onChanged: n.setExtraPhoto,
          ),
          SwitchRow(
            title: 'Burn label into photos',
            subtitle: 'Position and time on the image',
            value: s.burnLabel,
            onChanged: n.setBurnLabel,
          ),
          const SectionLabel('Appearance'),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            // Wraps below the label when the screen or font is too narrow.
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              runSpacing: 12,
              children: [
                const Text('Theme', style: TextStyle(fontSize: 16)),
                SegmentedButton<ThemeMode>(
                  showSelectedIcon: false,
                  style: SegmentedButton.styleFrom(
                    foregroundColor: context.tg.ink,
                    selectedForegroundColor: context.tg.accent,
                    selectedBackgroundColor: context.tg.accentContainer,
                    side: BorderSide(color: context.tg.line),
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                  ),
                  segments: const [
                    ButtonSegment(
                      value: ThemeMode.system,
                      label: Text('System'),
                    ),
                    ButtonSegment(value: ThemeMode.light, label: Text('Light')),
                    ButtonSegment(value: ThemeMode.dark, label: Text('Dark')),
                  ],
                  selected: {s.themeMode},
                  onSelectionChanged: (v) => n.setThemeMode(v.first),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
