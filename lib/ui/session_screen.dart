import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/session_controller.dart';
import '../data/settings.dart';
import '../domain/limits.dart';
import '../domain/timing_engine.dart';
import '../services/cue_service.dart';
import '../services/photo_service.dart';
import '../services/reminder_service.dart';
import '../theme/tg_colors.dart';
import 'camera_screen.dart';
import 'format.dart';
import 'photo_view.dart';
import 'pickers.dart';
import 'position_icon.dart';
import 'tick_builder.dart';
import 'summary_screen.dart';
import 'timing_widgets.dart';

/// The running session: shows the screen for the current stage.
class SessionScreen extends ConsumerStatefulWidget {
  const SessionScreen({super.key});

  @override
  ConsumerState<SessionScreen> createState() => _SessionScreenState();
}

class _SessionScreenState extends ConsumerState<SessionScreen> {
  late final CueService _cue;

  @override
  void initState() {
    super.initState();
    _cue = ref.read(cueServiceProvider);
    unawaited(_cue.keepAwake(true));
  }

  @override
  void dispose() {
    unawaited(_cue.keepAwake(false));
    super.dispose();
  }

  Future<void> _leave() async {
    final leave = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Leave the session?'),
        content: const Text(
          'Your progress is saved. You can resume it from the home screen.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Stay'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Leave'),
          ),
        ],
      ),
    );
    if (leave == true && mounted) {
      ref.read(sessionControllerProvider.notifier).close();
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final flow = ref.watch(sessionControllerProvider);
    if (flow == null) return const Scaffold();

    return PopScope(
      canPop: flow.stage == SessionStage.finished,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) unawaited(_leave());
      },
      child: switch (flow.stage) {
        SessionStage.mount => _MountView(flow: flow, onClose: _leave),
        SessionStage.wind => _WindView(flow: flow, onClose: _leave),
        SessionStage.place => _PlaceView(flow: flow, onClose: _leave),
        SessionStage.settle => _SettleView(flow: flow, onClose: _leave),
        SessionStage.reset || SessionStage.measure => _MeasureView(
          key: ValueKey('measure-${flow.id}-${flow.index}'),
          flow: flow,
          onClose: _leave,
        ),
        SessionStage.reading => _ReadingView(
          key: ValueKey('reading-${flow.id}-${flow.index}'),
          flow: flow,
          onClose: _leave,
        ),
        SessionStage.finished => _FinishedView(flow: flow),
      },
    );
  }
}

/// Title, "Since wind hh:mm:ss", a close button, the body and a bottom action.
class StageScaffold extends StatelessWidget {
  const StageScaffold({
    super.key,
    required this.title,
    required this.body,
    this.bottom,
    this.windAt,
    this.subtitle,
    this.onClose,
  });

  final String title;
  final Widget body;
  final Widget? bottom;
  final DateTime? windAt;
  final String? subtitle;
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) {
    final tg = context.tg;
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        toolbarHeight: 76,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              title,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
            ),
            if (windAt != null)
              TickBuilder(
                builder: (context, now) => Text(
                  'Since wind ${fmtHms(now.difference(windAt!))}',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w400,
                    color: tg.muted,
                  ),
                ),
              )
            else if (subtitle != null && subtitle!.isNotEmpty)
              Text(
                subtitle!,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w400,
                  color: tg.muted,
                ),
              ),
          ],
        ),
        actions: [
          if (onClose != null)
            IconButton(
              tooltip: 'Leave session',
              iconSize: 26,
              style: IconButton.styleFrom(minimumSize: const Size(48, 48)),
              icon: const Icon(Icons.close),
              onPressed: onClose,
            ),
          const SizedBox(width: 8),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: body,
      ),
      bottomNavigationBar: bottom == null
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                child: bottom,
              ),
            ),
    );
  }
}

// Wind

class _WindView extends ConsumerWidget {
  const _WindView({required this.flow, required this.onClose});

  final SessionFlow flow;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ctrl = ref.read(sessionControllerProvider.notifier);
    final tg = context.tg;
    final windAt = flow.windAt;
    final reminder = ref.watch(reminderStatusProvider);

    if (windAt == null) {
      final beat = flow.setup.beatRateBph;
      final sub = [
        if (flow.setup.watchName.isNotEmpty) flow.setup.watchName,
        beat == null ? 'Auto' : '$beat bph',
      ].join(' · ');
      return StageScaffold(
        title: 'Wind the watch',
        subtitle: sub,
        onClose: onClose,
        body: Column(
          children: [
            const Spacer(),
            Text(
              'Fully wind it, then press Start. Every reading will show the '
              'time since this moment.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 15, color: tg.muted, height: 1.35),
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: 150,
              height: 150,
              child: FilledButton(
                style: FilledButton.styleFrom(
                  shape: const CircleBorder(),
                  minimumSize: Size.zero,
                  padding: EdgeInsets.zero,
                ),
                onPressed: ctrl.startWind,
                child: const Text(
                  'Start',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
                ),
              ),
            ),
            const Spacer(),
            _RestStepper(
              minutes: flow.setup.restMin,
              onChanged: ctrl.setRestMin,
            ),
            const SizedBox(height: 12),
          ],
        ),
        bottom: const OutlinedButton(
          onPressed: null,
          child: Text('Skip rest, go to first position'),
        ),
      );
    }

    return TickBuilder(
      builder: (context, now) {
        final remaining = flow.restEndsAt!.difference(now);
        final over = remaining <= Duration.zero;
        final shown = Duration(
          seconds: (remaining.inMilliseconds / 1000).ceil(),
        );
        final delayS = flow.restDelayAt(now) ?? 0;
        final status = flow.setup.restLimits.statusFor(delayS);
        final expired = status == DelayStatus.expired;
        final lateBy = Duration(seconds: delayS > 0 ? delayS.floor() : 0);

        final String label;
        if (expired) {
          label = 'The rest overran the limit';
        } else if (over) {
          label = 'Rest done';
        } else {
          label = 'Rest before the first position';
        }

        return StageScaffold(
          title: 'Wind the watch',
          windAt: windAt,
          onClose: onClose,
          body: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (expired)
                  Icon(Icons.error_outline, size: 72, color: tg.warning)
                else if (over)
                  Icon(Icons.check_circle_outline, size: 72, color: tg.accent)
                else
                  Text(
                    fmtMmSs(shown),
                    style: const TextStyle(
                      fontSize: 64,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                const SizedBox(height: 8),
                Text(
                  label,
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16, color: tg.muted),
                ),
                if (!over)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(8, 10, 8, 0),
                    child: Text(
                      reminder ?? '',
                      key: const ValueKey('reminder-status'),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13,
                        color: (reminder ?? '').contains('NOT')
                            ? tg.warning
                            : tg.muted,
                      ),
                    ),
                  ),
                if (over && delayS >= 1) ...[
                  const SizedBox(height: 12),
                  Text(
                    'Late by ${fmtMmSs(lateBy)}',
                    key: const ValueKey('rest-late'),
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: status == DelayStatus.ok ? tg.muted : tg.warning,
                    ),
                  ),
                ],
                if (status == DelayStatus.late)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      'This will be flagged as late.',
                      style: TextStyle(color: tg.warning),
                    ),
                  ),
                if (expired)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(8, 12, 8, 0),
                    child: Text(
                      'The watch ran too long since winding, so the readings '
                      'will not be comparable. Wind it again, or keep going '
                      'and the session is marked invalid.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: tg.muted, height: 1.35),
                    ),
                  ),
              ],
            ),
          ),
          bottom: expired
              ? Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    FilledButton(
                      onPressed: ctrl.restartWind,
                      child: const Text('Start over (wind again)'),
                    ),
                    const SizedBox(height: 10),
                    OutlinedButton(
                      onPressed: ctrl.goToFirstPosition,
                      child: const Text('Keep as invalid'),
                    ),
                  ],
                )
              : over
              ? FilledButton(
                  onPressed: ctrl.goToFirstPosition,
                  child: const Text('First position'),
                )
              : OutlinedButton(
                  onPressed: ctrl.goToFirstPosition,
                  child: const Text('Skip rest, go to first position'),
                ),
        );
      },
    );
  }
}

class _RestStepper extends StatelessWidget {
  const _RestStepper({required this.minutes, required this.onChanged});

  final int minutes;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final tg = context.tg;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: tg.card,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(
            'Rest before first position',
            style: TextStyle(fontSize: 12, color: tg.muted),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                tooltip: 'Less rest',
                style: IconButton.styleFrom(minimumSize: const Size(48, 48)),
                onPressed: minutes > 0
                    ? () => onChanged((minutes - 5).clamp(0, 120))
                    : null,
                icon: const Icon(Icons.remove),
              ),
              SizedBox(
                width: 96,
                child: Text(
                  '$minutes min',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              IconButton(
                tooltip: 'More rest',
                style: IconButton.styleFrom(minimumSize: const Size(48, 48)),
                onPressed: minutes < 120
                    ? () => onChanged((minutes + 5).clamp(0, 120))
                    : null,
                icon: const Icon(Icons.add),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// Place

class _PlaceView extends ConsumerWidget {
  const _PlaceView({required this.flow, required this.onClose});

  final SessionFlow flow;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ctrl = ref.read(sessionControllerProvider.notifier);
    final tg = context.tg;
    final p = flow.position;
    return StageScaffold(
      title: 'Position ${flow.index + 1} of ${flow.total}',
      windAt: flow.windAt,
      onClose: onClose,
      body: Column(
        children: [
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(3),
            child: LinearProgressIndicator(
              value: flow.index / flow.total,
              minHeight: 5,
              backgroundColor: tg.line,
              color: tg.accent,
            ),
          ),
          const Spacer(),
          EntryIcon(entry: p, size: 220),
          const SizedBox(height: 16),
          Text(
            p.name,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 34, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Text(
            '${p.code} · ${p.caption}',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 16, color: tg.muted),
          ),
          const SizedBox(height: 16),
          _PlaceDelayBanner(flow: flow),
          const SizedBox(height: 8),
          TextButton.icon(
            onPressed: () => _remount(context, ref),
            icon: const Icon(Icons.photo_camera_outlined),
            label: const Text('Remounted? Take a new photo'),
          ),
          const Spacer(flex: 2),
        ],
      ),
      bottom: FilledButton(onPressed: ctrl.placed, child: const Text('Placed')),
    );
  }
}

/// A new mounting photo during the session, kept with the next position.
Future<void> _remount(BuildContext context, WidgetRef ref) async {
  final photo = await captureConfirmed(
    context,
    ref,
    const CameraRequest(
      title: 'Mounting photo',
      subtitle: 'Holder, movement, microphone',
    ),
  );
  if (photo?.jpeg == null || !context.mounted) return;
  await runWithSpinner(
    context,
    () => ref.read(sessionControllerProvider.notifier).addRemountPhoto(photo!),
  );
  if (!context.mounted) return;
  ScaffoldMessenger.of(context)
    ..clearSnackBars()
    ..showSnackBar(
      const SnackBar(
        persist: false,
        duration: Duration(seconds: 3),
        content: Text('New mounting photo saved.'),
      ),
    );
}

/// Opens the camera for the display of the current position and records the
/// photo. Closing the camera without a picture leaves the measurement running.
Future<void> takePositionPhoto(BuildContext context, WidgetRef ref) async {
  final flow = ref.read(sessionControllerProvider);
  if (flow == null) return;
  final photo = await openCamera(
    context,
    ref,
    CameraRequest(
      title: flow.position.name,
      subtitle: 'Position ${flow.index + 1} of ${flow.total}',
      flow: flow,
    ),
  );
  if (photo == null || !context.mounted) return;
  await runWithSpinner(
    context,
    () => ref.read(sessionControllerProvider.notifier).takePhoto(photo: photo),
  );
}

/// Appears once placing takes longer than the grace period.
class _PlaceDelayBanner extends StatelessWidget {
  const _PlaceDelayBanner({required this.flow});

  final SessionFlow flow;

  @override
  Widget build(BuildContext context) {
    final tg = context.tg;
    final shown = flow.placeShownAt;
    if (shown == null) return const SizedBox.shrink();
    return TickBuilder(
      builder: (context, now) {
        final delayS = now.difference(shown).inMicroseconds / 1e6;
        final status = flow.setup.placementLimits.statusFor(delayS);
        if (status == DelayStatus.ok) return const SizedBox.shrink();
        final waited = fmtMmSs(Duration(seconds: delayS.floor()));
        final text = status == DelayStatus.expired
            ? 'Waiting $waited: this position will be marked invalid.'
            : 'Waiting $waited: this position will be flagged as late.';
        return Container(
          key: const ValueKey('place-delay'),
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: tg.warning),
          ),
          child: Text(
            text,
            textAlign: TextAlign.center,
            style: TextStyle(color: tg.warning, fontSize: 14),
          ),
        );
      },
    );
  }
}

// Settle

class _SettleView extends ConsumerWidget {
  const _SettleView({required this.flow, required this.onClose});

  final SessionFlow flow;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ctrl = ref.read(sessionControllerProvider.notifier);
    final tg = context.tg;
    return TickBuilder(
      builder: (context, now) {
        final end = flow.settleEndAt!;
        final remaining = end.difference(now);
        if (remaining <= Duration.zero) {
          // Time is up: the measurement starts by itself (safe to repeat).
          WidgetsBinding.instance.addPostFrameCallback((_) => ctrl.endSettle());
        }
        final total = end.difference(flow.placedAt!);
        final seconds = (remaining.inMilliseconds / 1000).ceil().clamp(
          0,
          1 << 30,
        );
        final fraction = total.inMilliseconds <= 0
            ? 0.0
            : remaining.inMilliseconds / total.inMilliseconds;
        return StageScaffold(
          title: flow.position.name,
          windAt: flow.windAt,
          onClose: onClose,
          body: Column(
            children: [
              const Spacer(),
              EntryIcon(entry: flow.position, size: 110),
              const SizedBox(height: 12),
              CountdownRing(
                fraction: fraction,
                label: fmtMmSs(Duration(seconds: seconds)),
                sublabel: 'of ${fmtMmSs(total)}',
              ),
              const Spacer(),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: tg.card,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  'Let the balance settle after handling. Do not touch the '
                  'watch.\nWhen it reaches zero, press reset on the Weishi: '
                  'the measurement starts by itself.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 14, color: tg.muted, height: 1.35),
                ),
              ),
              const SizedBox(height: 12),
            ],
          ),
          bottom: Row(
            children: [
              Expanded(
                child: FilledButton(
                  style: tonalButtonStyle(context),
                  onPressed: ctrl.extendSettle,
                  child: const Text('+10 s'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton(
                  onPressed: ctrl.endSettle,
                  child: const Text('Skip'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// Reset and measure

class _MeasureView extends ConsumerStatefulWidget {
  const _MeasureView({super.key, required this.flow, required this.onClose});

  final SessionFlow flow;
  final VoidCallback onClose;

  @override
  ConsumerState<_MeasureView> createState() => _MeasureViewState();
}

class _MeasureViewState extends ConsumerState<_MeasureView> {
  /// The reset time the cue has already been given for.
  DateTime? _cuedFor;

  /// The "press reset now" cue is given once, when this screen opens right
  /// at the start of the measurement.
  bool _startChecked = false;

  /// Beep and vibrate when the measurement has just started: this is the
  /// moment to press reset on the Weishi.
  void _maybeStartCue(TimingSnapshot s) {
    if (_startChecked) return;
    _startChecked = true;
    if (s.elapsed > 2.0) return;
    final settings = ref.read(settingsProvider);
    if (settings.beep || settings.vibration) {
      unawaited(
        ref
            .read(cueServiceProvider)
            .cue(beep: settings.beep, vibrate: settings.vibration),
      );
    }
  }

  /// Beep and vibrate once when the cue time is reached.
  void _maybeCue(TimingSnapshot s, DateTime resetAt) {
    if (_cuedFor == resetAt || !s.cueReached) return;
    _cuedFor = resetAt;
    // Reopened long after the cue: no surprise beep.
    if (s.windowPassed || s.elapsed - s.cueTime > 2.0) return;
    final settings = ref.read(settingsProvider);
    if (settings.beep || settings.vibration) {
      unawaited(
        ref
            .read(cueServiceProvider)
            .cue(beep: settings.beep, vibrate: settings.vibration),
      );
    }
  }

  Future<void> _skipToPhoto() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Skip to photo?'),
        content: const Text(
          'The Weishi has not reached the photo window yet, so only warm-up '
          'or earlier values will be on screen. The reading will be flagged '
          'as outside the photo window.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Skip to photo'),
          ),
        ],
      ),
    );
    if (ok == true && mounted) {
      await takePositionPhoto(context, ref);
    }
  }

  Widget _status(BuildContext context, TimingSnapshot s, bool measuring) {
    final tg = context.tg;
    final p = widget.flow.setup.periodS;
    final n = widget.flow.setup.fullUpdatesN;
    const bold = TextStyle(fontWeight: FontWeight.w700);

    final Widget text;
    var emphasis = false;
    var warn = false;
    if (!measuring) {
      emphasis = true;
      text = const Text.rich(
        TextSpan(
          children: [
            TextSpan(text: 'Press reset on the Weishi,', style: bold),
            TextSpan(
              text: ' then tap "Reset done" at the same moment. '
                  '(The settle time ended while the app was away.)',
            ),
          ],
        ),
      );
    } else if (s.elapsed < 5) {
      emphasis = true;
      text = const Text.rich(
        TextSpan(
          children: [
            TextSpan(text: 'Press reset on the Weishi now.', style: bold),
            TextSpan(text: ' The count has already started.'),
          ],
        ),
      );
    } else {
      switch (s.stage) {
        case MeasureStage.warmUp:
          text = Text('Weishi shows warm-up averages (shorter than $p s).');
        case MeasureStage.firstFull:
          text = Text(
            'Weishi shows the first full $p s average '
            '(at ${s.firstFullTime.round()} s).',
          );
        case MeasureStage.nextFull:
          text = Text(
            'Weishi shows a full $p s average (update ${s.fullUpdatesPassed} '
            'of $n, at ${s.latestFullTime!.round()} s).',
          );
        case MeasureStage.lastFull:
          text = Text(
            'Weishi shows the full $p s average (update $n of $n). '
            'Photo cue at ${s.cueTime.round()} s.',
          );
        case MeasureStage.takePhoto:
          emphasis = true;
          text = Text.rich(
            TextSpan(
              children: [
                const TextSpan(text: 'Take the photo now.', style: bold),
                TextSpan(
                  text:
                      ' The display is valid until the next update at '
                      'about ${s.windowEnd.round()} s.',
                ),
              ],
            ),
          );
        case MeasureStage.windowPassed:
          warn = true;
          text = const Text.rich(
            TextSpan(
              children: [
                TextSpan(text: 'The photo window has passed.', style: bold),
                TextSpan(
                  text:
                      ' The display has updated. Reset the Weishi again and '
                      'tap Restart, or take the photo anyway.',
                ),
              ],
            ),
          );
      }
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: emphasis ? tg.accentContainer : tg.card,
        borderRadius: BorderRadius.circular(14),
        border: emphasis
            ? Border.all(color: tg.accent)
            : warn
            ? Border.all(color: tg.warning)
            : null,
      ),
      child: DefaultTextStyle(
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 14,
          height: 1.35,
          color: emphasis ? tg.ink : tg.muted,
        ),
        child: text,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final flow = widget.flow;
    final ctrl = ref.read(sessionControllerProvider.notifier);
    final tg = context.tg;
    final measuring =
        flow.stage == SessionStage.measure && flow.resetAt != null;

    return TickBuilder(
      builder: (context, now) {
        final elapsed = measuring
            ? TimingEngine.elapsedSeconds(flow.resetAt!, now)
            : 0.0;
        final snap = flow.engine.at(elapsed);
        if (measuring) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            _maybeStartCue(snap);
            _maybeCue(snap, flow.resetAt!);
          });
        }

        final Widget buttons;
        if (!measuring) {
          buttons = FilledButton(
            onPressed: ctrl.resetDone,
            child: const Text('Reset done'),
          );
        } else if (snap.cueReached) {
          buttons = Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              FilledButton(
                style: snap.windowPassed ? tonalButtonStyle(context) : null,
                onPressed: () => takePositionPhoto(context, ref),
                child: const Text('Take photo'),
              ),
              const SizedBox(height: 10),
              snap.windowPassed
                  ? FilledButton(
                      onPressed: ctrl.restart,
                      child: const Text('Restart'),
                    )
                  : OutlinedButton(
                      onPressed: ctrl.restart,
                      child: const Text('Restart'),
                    ),
            ],
          );
        } else {
          buttons = Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: ctrl.restart,
                  child: const Text('Restart'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  style: tonalButtonStyle(context),
                  onPressed: _skipToPhoto,
                  child: const Text('Skip to photo'),
                ),
              ),
            ],
          );
        }

        return StageScaffold(
          title: flow.position.name,
          windAt: flow.windAt,
          onClose: widget.onClose,
          body: SingleChildScrollView(
            child: Column(
              children: [
                const SizedBox(height: 8),
                _status(context, snap, measuring),
                const SizedBox(height: 22),
                Text(
                  fmtMmSs(Duration(seconds: elapsed.floor())),
                  style: TextStyle(
                    fontSize: 56,
                    fontWeight: FontWeight.w700,
                    color: measuring ? tg.ink : tg.muted,
                  ),
                ),
                Text(
                  'after the reset',
                  style: TextStyle(fontSize: 15, color: tg.muted),
                ),
                const SizedBox(height: 22),
                MeasureBar(snapshot: snap),
              ],
            ),
          ),
          bottom: buttons,
        );
      },
    );
  }
}

// Finished

class _FinishedView extends ConsumerWidget {
  const _FinishedView({required this.flow});

  final SessionFlow flow;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tg = context.tg;
    return StageScaffold(
      title: flow.isRecheck ? '24 h reading complete' : 'Session complete',
      windAt: flow.windAt,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.check_circle_outline, size: 72, color: tg.accent),
            const SizedBox(height: 16),
            Text(
              flow.total == 1
                  ? 'The position was timed.'
                  : 'All ${flow.total} positions were timed.',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
      bottom: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (!flow.isRecheck) ...[
            FilledButton(
              key: const ValueKey('view-summary'),
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => SummaryScreen(sessionId: flow.id),
                ),
              ),
              child: const Text('Summary and export'),
            ),
            const SizedBox(height: 8),
          ],
          TextButton(
            key: const ValueKey('back-home'),
            onPressed: () {
              ref.read(sessionControllerProvider.notifier).close();
              Navigator.of(context).pop();
            },
            child: Text(flow.isRecheck ? 'Back to summary' : 'Back to home'),
          ),
        ],
      ),
    );
  }
}


// Mounting photo

class _MountView extends ConsumerWidget {
  const _MountView({required this.flow, required this.onClose});

  final SessionFlow flow;
  final VoidCallback onClose;

  Future<void> _take(BuildContext context, WidgetRef ref) async {
    final photo = await openCamera(
      context,
      ref,
      const CameraRequest(
        title: 'Mounting photo',
        subtitle: 'Holder, movement, microphone',
      ),
    );
    if (photo?.jpeg == null || !context.mounted) return;
    await runWithSpinner(
      context,
      () => ref.read(sessionControllerProvider.notifier).setMountPhoto(photo!),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ctrl = ref.read(sessionControllerProvider.notifier);
    final tg = context.tg;
    final taken = flow.mountPhotoFile != null;
    return StageScaffold(
      title: 'Mounting photo',
      subtitle: 'Before winding',
      onClose: onClose,
      body: Column(
        children: [
          const SizedBox(height: 8),
          Expanded(
            child: taken
                ? RotatablePhoto(
                    sessionId: flow.id,
                    file: flow.mountPhotoFile,
                    height: double.infinity,
                    onRotate: ctrl.rotateMountPhoto,
                  )
                : Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: tg.card,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(
                      Icons.photo_camera_outlined,
                      size: 72,
                      color: tg.muted,
                    ),
                  ),
          ),
          const SizedBox(height: 14),
          Text(
            taken
                ? 'Upright? The label is added when you continue.'
                : 'Show the holder, the movement and the microphone contact, '
                      'so the setup can be repeated.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 14, color: tg.muted, height: 1.35),
          ),
          const SizedBox(height: 12),
        ],
      ),
      bottom: taken
          ? Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                FilledButton(
                  onPressed: () => runWithSpinner(context, ctrl.finishMount),
                  child: const Text('Continue'),
                ),
                const SizedBox(height: 10),
                OutlinedButton(
                  onPressed: () => _take(context, ref),
                  child: const Text('Retake'),
                ),
              ],
            )
          : Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                FilledButton(
                  onPressed: () => _take(context, ref),
                  child: const Text('Take photo'),
                ),
                const SizedBox(height: 10),
                OutlinedButton(
                  onPressed: ctrl.finishMount,
                  child: const Text('Skip'),
                ),
              ],
            ),
    );
  }
}

// Photo and values

class _ReadingView extends ConsumerStatefulWidget {
  const _ReadingView({super.key, required this.flow, required this.onClose});

  final SessionFlow flow;
  final VoidCallback onClose;

  @override
  ConsumerState<_ReadingView> createState() => _ReadingViewState();
}

class _ReadingViewState extends ConsumerState<_ReadingView> {
  late final TextEditingController _rate;
  late final TextEditingController _amp;
  late final TextEditingController _beat;
  late final TextEditingController _note;

  @override
  void initState() {
    super.initState();
    final r = widget.flow.reading;
    String text(double? v) => v == null ? '' : fmtNum(v);
    _rate = TextEditingController(text: text(r.rateSd));
    _amp = TextEditingController(text: text(r.amplitudeDeg));
    _beat = TextEditingController(text: text(r.beatErrorMs));
    _note = TextEditingController(text: r.note);
  }

  @override
  void dispose() {
    _rate.dispose();
    _amp.dispose();
    _beat.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _extra() async {
    final flow = ref.read(sessionControllerProvider);
    if (flow == null) return;
    final photo = await captureConfirmed(
      context,
      ref,
      CameraRequest(
        title: flow.position.name,
        subtitle: 'Extra photo',
      ),
    );
    if (photo?.jpeg == null || !mounted) return;
    await runWithSpinner(
      context,
      () => ref.read(sessionControllerProvider.notifier).addExtraPhoto(photo!),
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        const SnackBar(
          persist: false,
          duration: Duration(seconds: 3),
          content: Text('Extra photo saved.'),
        ),
      );
  }

  Future<void> _save() => ref
      .read(sessionControllerProvider.notifier)
      .saveValues(
        rateSd: parseNum(_rate.text),
        amplitudeDeg: parseNum(_amp.text),
        beatErrorMs: parseNum(_beat.text),
        note: _note.text,
      );

  @override
  Widget build(BuildContext context) {
    final flow = widget.flow;
    final tg = context.tg;
    final r = flow.reading;
    final extra = ref.watch(settingsProvider.select((s) => s.extraPhoto));
    final next = flow.nextPosition;
    final height = MediaQuery.sizeOf(context).height * 0.34;

    return StageScaffold(
      title: '${flow.position.name}: reading',
      windAt: flow.windAt,
      onClose: widget.onClose,
      body: ListView(
        padding: const EdgeInsets.only(bottom: 16),
        children: [
          const SizedBox(height: 4),
          RotatablePhoto(
            sessionId: flow.id,
            file: r.photoFile,
            height: height,
            onRotate: ref
                .read(sessionControllerProvider.notifier)
                .rotateReadingPhoto,
          ),
          if (isPendingPhoto(r.photoFile))
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                'Upright? The position code and time are added when you save.',
                style: TextStyle(fontSize: 12.5, color: tg.muted),
              ),
            ),
          if (r.photoInWindow == false)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                'Taken outside the photo window: flagged in the log.',
                key: const ValueKey('outside-window'),
                style: TextStyle(color: tg.warning, fontSize: 13),
              ),
            ),
          Wrap(
            spacing: 4,
            children: [
              TextButton.icon(
                onPressed: () => takePositionPhoto(context, ref),
                icon: const Icon(Icons.refresh),
                label: Text(r.photoFile == null ? 'Take photo' : 'Retake photo'),
              ),
              if (extra)
                TextButton.icon(
                  onPressed: _extra,
                  icon: const Icon(Icons.add_a_photo_outlined),
                  label: const Text('Extra photo'),
                ),
            ],
          ),
          Text(
            'Small row: rate samples about 8 s apart, kept in the photo only.',
            style: TextStyle(fontSize: 12.5, color: tg.muted),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextField(
                  key: const ValueKey('rate'),
                  controller: _rate,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                    signed: true,
                  ),
                  decoration: tgInputDecoration(context, 'Rate s/d'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  key: const ValueKey('amplitude'),
                  controller: _amp,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: tgInputDecoration(context, 'Amplitude °'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  key: const ValueKey('beat-error'),
                  controller: _beat,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: tgInputDecoration(context, 'Beat err ms'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          TextField(
            key: const ValueKey('note'),
            controller: _note,
            minLines: 1,
            maxLines: 3,
            textCapitalization: TextCapitalization.sentences,
            decoration: tgInputDecoration(
              context,
              'Note (optional)',
              hint: 'e.g. trace wavy',
            ),
          ),
        ],
      ),
      bottom: FilledButton(
        onPressed: () => runWithSpinner(context, _save),
        child: Text(next == null ? 'Save · finish' : 'Save · next: ${next.name}'),
      ),
    );
  }
}
