import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/database.dart';
import '../data/session_controller.dart';
import '../domain/positions.dart';
import '../domain/recheck.dart';
import '../theme/tg_colors.dart';
import 'common.dart';
import 'format.dart';
import 'session_screen.dart';
import 'setup_screen.dart';
import 'summary_screen.dart';
import 'watch_library_screen.dart';

/// A watch: its details and its sessions (the home of that watch).
class WatchScreen extends ConsumerWidget {
  const WatchScreen({super.key, required this.watchId});

  final int watchId;

  Future<void> _resume(BuildContext context, WidgetRef ref, Session s) async {
    await ref.read(sessionControllerProvider.notifier).resume(s.id);
    if (!context.mounted) return;
    await Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => const SessionScreen()));
  }

  /// Hold a session: a menu with "Delete session", then a confirmation.
  Future<void> _showMenu(BuildContext context, WidgetRef ref, Session s) async {
    final stamp = s.createdAt.toLocal().toString().substring(0, 16);
    final action = await showModalBottomSheet<String>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 8),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Session $stamp',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            ListTile(
              minTileHeight: 56,
              leading: Icon(Icons.delete_outline, color: ctx.tg.warning),
              title: const Text('Delete session'),
              onTap: () => Navigator.pop(ctx, 'delete'),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
    if (action != 'delete' || !context.mounted) return;
    final sure = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete this session?'),
        content: Text(
          'The session of $stamp, with its 24 h reading and everything '
          'recorded in it, will be deleted.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (sure == true) {
      await ref.read(sessionControllerProvider.notifier).deleteSession(s.id);
    }
  }

  String _status(Session s, Session? re) {
    final tag = s.invalid ? ' · Invalid' : '';
    if (s.stage == SessionStage.finished.name) {
      if (re?.stage == SessionStage.finished.name) {
        return 'Done · 24 h reading done$tag';
      }
      if (re != null) return 'Done · 24 h reading in progress$tag';
      final due = s.windAt == null ? null : recheckDue(s.windAt!);
      return due == null
          ? 'Done$tag'
          : 'Done · 24 h reading due ${shortDate(due)} '
                '${due.toLocal().toString().substring(11, 16)}$tag';
    }
    final total = decodeSequence(s.positionsOrder).length;
    return switch (s.stage) {
      'mount' => 'In progress · mounting photo$tag',
      'wind' => 'In progress · winding$tag',
      _ => 'In progress · position ${s.currentIndex + 1} of $total$tag',
    };
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tg = context.tg;
    final watch = ref
        .watch(watchesAnyProvider)
        .value
        ?.where((w) => w.id == watchId)
        .firstOrNull;
    final all = ref.watch(sessionsProvider);
    final rechecks = ref.watch(rechecksProvider);
    if (watch == null) {
      return Scaffold(
        appBar: const TgAppBar(title: 'Watch'),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    final subtitle = [
      if (watch.brand.isNotEmpty) watch.brand,
      if (watch.serial.isNotEmpty) watch.serial,
    ].join(' · ');

    return Scaffold(
      appBar: TgAppBar(
        title: watch.name,
        subtitle: subtitle.isEmpty ? null : subtitle,
        actions: [
          IconButton(
            key: const ValueKey('edit-watch'),
            tooltip: 'Edit the watch',
            iconSize: 26,
            style: IconButton.styleFrom(minimumSize: const Size(48, 48)),
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => WatchEditScreen(watch: watch),
              ),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: all.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Could not open the log: $e')),
        data: (list) {
          final mine = [
            for (final s in list)
              if (s.watchId == watchId && s.kind == 'initial') s,
          ];
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
            children: [
              if (watch.beatRateBph != null ||
                  watch.liftAngleDeg != null ||
                  watch.notes.isNotEmpty)
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: tg.card,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (watch.beatRateBph != null ||
                          watch.liftAngleDeg != null)
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            if (watch.beatRateBph != null)
                              _Chip('Beat', '${watch.beatRateBph} bph'),
                            if (watch.liftAngleDeg != null)
                              _Chip('Lift', '${watch.liftAngleDeg}°'),
                          ],
                        ),
                      if (watch.notes.isNotEmpty)
                        Padding(
                          padding: EdgeInsets.only(
                            top: watch.beatRateBph != null ||
                                    watch.liftAngleDeg != null
                                ? 8
                                : 0,
                          ),
                          child: Text(
                            watch.notes,
                            style: const TextStyle(fontSize: 14, height: 1.35),
                          ),
                        ),
                    ],
                  ),
                ),
              const SectionLabel('Sessions'),
              if (mine.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 28),
                  child: Text(
                    'No sessions yet.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: tg.muted),
                  ),
                ),
              for (final s in mine) ...[
                _SessionRow(
                  session: s,
                  recheck: rechecks[s.id],
                  status: _status(s, rechecks[s.id]),
                  onTap: () {
                    if (s.stage != SessionStage.finished.name) {
                      _resume(context, ref, s);
                    } else {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => SummaryScreen(sessionId: s.id),
                        ),
                      );
                    }
                  },
                  onLongPress: () => _showMenu(context, ref, s),
                ),
                const SizedBox(height: 8),
              ],
            ],
          );
        },
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          child: FilledButton(
            key: const ValueKey('new-session'),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => SetupScreen(watch: watch),
              ),
            ),
            child: const Text('New session'),
          ),
        ),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final tg = context.tg;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: tg.accentContainer,
        borderRadius: BorderRadius.circular(9),
      ),
      child: Text.rich(
        TextSpan(
          children: [
            TextSpan(
              text: '$label ',
              style: TextStyle(color: tg.accent, fontWeight: FontWeight.w600),
            ),
            TextSpan(text: value),
          ],
        ),
        style: const TextStyle(fontSize: 12.5),
      ),
    );
  }
}

class _SessionRow extends StatelessWidget {
  const _SessionRow({
    required this.session,
    required this.recheck,
    required this.status,
    required this.onTap,
    required this.onLongPress,
  });

  final Session session;
  final Session? recheck;
  final String status;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  @override
  Widget build(BuildContext context) {
    final tg = context.tg;
    final inProgress = session.stage != SessionStage.finished.name;
    final done = recheck?.stage == SessionStage.finished.name;
    final String? badge = inProgress
        ? 'Resume'
        : done
        ? '24 h ✓'
        : (session.windAt != null ? '24 h due' : null);
    final badgeColor = inProgress || done ? tg.accent : tg.warning;
    return Material(
      color: tg.card,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        key: ValueKey('session-${session.id}'),
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        onLongPress: onLongPress,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      session.createdAt.toLocal().toString().substring(0, 16),
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      status,
                      style: TextStyle(fontSize: 12.5, color: tg.muted),
                    ),
                  ],
                ),
              ),
              if (badge != null)
                Container(
                  margin: const EdgeInsets.only(left: 8),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: badgeColor.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    badge,
                    style: TextStyle(
                      fontSize: 11.5,
                      color: badgeColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              Icon(Icons.chevron_right, color: tg.muted),
            ],
          ),
        ),
      ),
    );
  }
}
