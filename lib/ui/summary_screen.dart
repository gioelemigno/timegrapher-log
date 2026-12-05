import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/database.dart';
import '../domain/export_format.dart';
import '../data/session_controller.dart';
import '../data/settings.dart';
import '../domain/positions.dart';
import '../domain/recheck.dart';
import '../services/export_service.dart';
import '../theme/tg_colors.dart';
import 'common.dart';
import 'edit_blocks.dart';
import 'export_flow.dart';
import 'format.dart';
import 'photo_view.dart';
import 'position_detail_screen.dart';
import 'position_icon.dart';
import 'session_screen.dart';
import 'tick_builder.dart';

/// A session with everything recorded in it; reloads when the data changes.
final bundleProvider = StreamProvider.autoDispose.family<ExportBundle?, int>((
  ref,
  id,
) {
  final db = ref.watch(databaseProvider);
  // Any change to the tables triggers a new read.
  final trigger = db
      .customSelect(
        'SELECT 1',
        readsFrom: {db.sessions, db.positionRecords, db.extraPhotos},
      )
      .watch();
  return trigger.asyncMap((_) => loadBundle(db, id));
});

/// The result of a session: one table, and the ways to export it.
class SummaryScreen extends ConsumerWidget {
  const SummaryScreen({super.key, required this.sessionId});

  final int sessionId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tg = context.tg;
    final bundle = ref.watch(bundleProvider(sessionId));
    final b = bundle.value;
    final s = b?.session;
    final subtitle = s == null
        ? null
        : '${s.createdAt.toLocal().toString().substring(0, 16)}'
              ' · ${s.beatRateBph == null ? 'Auto' : '${s.beatRateBph} bph'}';

    return Scaffold(
      appBar: TgAppBar(
        title: (s == null || s.watchName.isEmpty) ? 'Summary' : s.watchName,
        subtitle: subtitle,
      ),
      body: b == null
          ? const Center(child: CircularProgressIndicator())
          : _SummaryBody(bundle: b),
      bottomNavigationBar: b == null
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                child: Row(
                  children: [
                    Expanded(
                      child: FilledButton(
                        key: const ValueKey('share'),
                        onPressed: () => runExport(context, ref, b, share: true),
                        child: const Text('Share'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton(
                        key: const ValueKey('save-folder'),
                        onPressed: () => runExport(context, ref, b, share: false),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(0, 56),
                          foregroundColor: tg.accent,
                        ),
                        child: const Text('Save to folder'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}

class _SummaryBody extends ConsumerWidget {
  const _SummaryBody({required this.bundle});

  final ExportBundle bundle;

  static const _thumbW = 46.0;
  static const _thumbH = 36.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tg = context.tg;
    final db = ref.read(databaseProvider);
    final s = bundle.session;
    final seq = decodeSequence(s.positionsOrder);
    final re = bundle.recheck;

    Widget cell(String value, String unit, {int flex = 10}) => Expanded(
      flex: flex,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            value,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          Text(unit, style: TextStyle(fontSize: 10, color: tg.muted)),
        ],
      ),
    );

    /// One reading of a position: time since wind, the three values, photo.
    Widget line(Session owner, PositionRecord p) => InkWell(
      key: ValueKey('${owner.kind == 'recheck' ? 'row24' : 'row'}-${p.positionIndex}'),
      borderRadius: BorderRadius.circular(10),
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => PositionDetailScreen(
            sessionId: owner.id,
            positionIndex: p.positionIndex,
          ),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
        child: Column(
          children: [
            Row(
              children: [
                SizedBox(
                  width: 62,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          _time(minutesSinceWind(owner, p)),
                          key: ValueKey(
                            '${owner.kind == 'recheck' ? 'time24' : 'time'}-${p.positionIndex}',
                          ),
                          style: TextStyle(
                            fontSize: 10.5,
                            color: tg.muted,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                        if (p.note.isNotEmpty) ...[
                          const SizedBox(width: 3),
                          Icon(
                            Icons.chat_bubble_outline,
                            key: ValueKey(
                              '${owner.kind == 'recheck' ? 'has-comment24' : 'has-comment'}-${p.positionIndex}',
                            ),
                            size: 11,
                            color: tg.accent,
                            semanticLabel: 'Has a comment',
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                cell(_val(p.rateSd, signed: true), 's/day', flex: 11),
                cell(_val(p.amplitudeDeg), 'amp °'),
                cell(_val(p.beatErrorMs), 'BE ms'),
                const SizedBox(width: 8),
                SizedBox(
                  width: _thumbW,
                  height: _thumbH,
                  child: PhotoView(
                    sessionId: owner.id,
                    file: p.photoFile,
                    height: _thumbH,
                    compact: true,
                  ),
                ),
              ],
            ),
            if (p.delayStatus != 'ok')
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Placed ${p.delayStatus}',
                  style: TextStyle(fontSize: 11.5, color: tg.muted),
                ),
              ),
          ],
        ),
      ),
    );

    PositionRecord? lateOf(int index) {
      for (final r in bundle.recheckPositions) {
        if (r.positionIndex == index && r.photoAt != null) return r;
      }
      return null;
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
      children: [
        if (s.invalid)
          Container(
            key: const ValueKey('invalid-banner'),
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: tg.warning.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: tg.warning),
            ),
            child: Text(
              s.invalidReason.isEmpty
                  ? 'This session is marked invalid.'
                  : 'Marked invalid: ${s.invalidReason}',
              style: TextStyle(color: tg.warning, fontWeight: FontWeight.w600),
            ),
          ),
        _RecheckBanner(bundle: bundle),
        TextBlock(
          key: ValueKey('diagnosis-${s.id}'),
          label: 'Comment',
          menuTitle: 'Session comment',
          menuOption: 'Edit comment',
          value: s.diagnosis,
          empty: 'No comment yet. Hold here to write your diagnosis.',
          onSave: (t) => updateSessionDiagnosis(db, s.id, t),
        ),
        const SizedBox(height: 10),
        for (final p in bundle.positions)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Material(
              key: ValueKey('card-${p.positionIndex}'),
              color: tg.card,
              borderRadius: BorderRadius.circular(12),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(10, 6, 6, 6),
                child: Row(
                  children: [
                    SizedBox(
                      width: 48,
                      child: p.positionIndex < seq.length
                          ? EntryIcon(entry: seq[p.positionIndex], size: 44)
                          : Text(p.positionCode),
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Column(
                        children: [
                          line(s, p),
                          if (lateOf(p.positionIndex) != null) ...[
                            Divider(height: 1, color: tg.muted.withValues(alpha: 0.25)),
                            line(re!, lateOf(p.positionIndex)!),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        if (bundle.positions.isEmpty)
          Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              'No position was recorded.',
              textAlign: TextAlign.center,
              style: TextStyle(color: tg.muted),
            ),
          ),
        if (re != null)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              'Each position: the initial reading on top, the one after 24 h '
              'below. Times are counted from the wind.',
              style: TextStyle(fontSize: 12, color: tg.muted),
            ),
          ),
      ],
    );
  }

  /// Time from the wind to the photo, `00:18:30`.
  static String _time(double? minutes) => minutes == null
      ? '–:––:––'
      : fmtHms(Duration(milliseconds: (minutes * 60000).round()));

  static String _val(double? v, {bool signed = false}) {
    if (v == null) return '–';
    final t = fmtNum(v);
    return signed && v > 0 ? '+$t' : t;
  }
}

/// The reading after 24 h: when it is due, and the button to start it.
class _RecheckBanner extends ConsumerWidget {
  const _RecheckBanner({required this.bundle});

  final ExportBundle bundle;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tg = context.tg;
    final s = bundle.session;
    final re = bundle.recheck;
    if (s.kind != 'initial' ||
        s.stage != SessionStage.finished.name ||
        s.windAt == null) {
      return const SizedBox.shrink();
    }
    final due = recheckDue(s.windAt!);
    final lateMin = ref.watch(settingsProvider.select((x) => x.recheckLateMin));

    if (re?.stage == SessionStage.finished.name) {
      if (re!.restStatus != 'late') return const SizedBox.shrink();
      return Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Text(
          '24 h reading done ${fmtSpan(Duration(seconds: (re.restDelayS ?? 0).round()))} late.',
          key: const ValueKey('recheck-late-note'),
          style: TextStyle(fontSize: 12.5, color: tg.warning),
        ),
      );
    }

    Future<void> start(Duration toDue) async {
      if (toDue > Duration.zero && re == null) {
        final ok = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Start the 24 h reading now?'),
            content: Text(
              'It is ${fmtSpan(toDue)} early: the watch has been running '
              'less than 24 h since the wind.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Not yet'),
              ),
              TextButton(
                key: const ValueKey('start-early'),
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text('Start anyway'),
              ),
            ],
          ),
        );
        if (ok != true || !context.mounted) return;
      }
      await ref.read(sessionControllerProvider.notifier).startRecheck(s.id);
      if (!context.mounted) return;
      await Navigator.of(
        context,
      ).push(MaterialPageRoute<void>(builder: (_) => const SessionScreen()));
    }

    return TickBuilder(
      builder: (context, now) {
        final toDue = due.difference(now);
        final late = toDue.isNegative && -toDue.inMinutes > lateMin;
        final color = late ? tg.warning : tg.accent;
        final when = '${shortDate(due)} '
            '${due.toLocal().toString().substring(11, 16)}';
        final text = re != null
            ? 'In progress'
            : toDue.isNegative
            ? 'Due $when · ${fmtSpan(toDue)} ago'
            : 'Due $when · in ${fmtSpan(toDue)}';
        return Container(
          key: const ValueKey('recheck-banner'),
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: tg.card,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: color, width: 2),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '24 H READING',
                style: TextStyle(
                  color: color,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.8,
                ),
              ),
              const SizedBox(height: 4),
              Text(text, style: const TextStyle(fontSize: 15)),
              if (late)
                Text(
                  'It will be flagged as late, not discarded.',
                  style: TextStyle(fontSize: 12.5, color: tg.warning),
                ),
              const SizedBox(height: 10),
              FilledButton(
                key: const ValueKey('start-recheck'),
                onPressed: () => start(toDue),
                child: Text(
                  re != null
                      ? 'Resume the 24 h reading'
                      : 'Start the 24 h reading',
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// One photo, full screen, to pinch and zoom.
class PhotoPage extends ConsumerWidget {
  const PhotoPage({
    super.key,
    required this.sessionId,
    required this.file,
    required this.title,
  });

  final int sessionId;
  final String file;
  final String title;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    appBar: TgAppBar(title: title),
    body: InteractiveViewer(
      maxScale: 6,
      child: Center(
        child: PhotoView(
          sessionId: sessionId,
          file: file,
          height: MediaQuery.sizeOf(context).height,
          full: true,
        ),
      ),
    ),
  );
}
