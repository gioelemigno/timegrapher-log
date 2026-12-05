import 'dart:typed_data';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/database.dart';
import '../data/session_controller.dart';
import '../services/photo_service.dart';
import '../theme/tg_colors.dart';
import 'camera_screen.dart';
import 'common.dart';
import 'format.dart';
import 'photo_view.dart';
import 'pickers.dart';
import 'settings_screen.dart';
import 'watch_screen.dart';

/// What the library shows about a watch.
class WatchStats {
  const WatchStats({
    required this.sessions,
    required this.last,
    required this.recheckDue,
  });

  final int sessions;
  final DateTime? last;

  /// A finished session whose 24 h reading is not done yet.
  final bool recheckDue;
}

WatchStats watchStats(
  int watchId,
  List<Session> all,
  Map<int, Session> rechecks,
) {
  var count = 0;
  DateTime? last;
  var due = false;
  for (final s in all) {
    if (s.watchId != watchId || s.kind != 'initial') continue;
    count++;
    if (last == null || s.createdAt.isAfter(last)) last = s.createdAt;
    if (s.stage == SessionStage.finished.name &&
        s.windAt != null &&
        rechecks[s.id]?.stage != SessionStage.finished.name) {
      due = true;
    }
  }
  return WatchStats(sessions: count, last: last, recheckDue: due);
}

/// The main screen: the library of watches.
class WatchLibraryScreen extends ConsumerWidget {
  const WatchLibraryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tg = context.tg;
    final watches = ref.watch(watchesProvider);
    final sessions = ref.watch(sessionsProvider).value ?? const <Session>[];
    final rechecks = ref.watch(rechecksProvider);

    return Scaffold(
      appBar: TgAppBar(
        title: 'Watches',
        subtitle: 'Timegrapher Log',
        actions: [
          IconButton(
            tooltip: 'Settings',
            iconSize: 26,
            style: IconButton.styleFrom(minimumSize: const Size(48, 48)),
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const SettingsScreen()),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: watches.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Could not open the library: $e')),
        data: (list) {
          if (list.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.watch_outlined, size: 56, color: tg.muted),
                    const SizedBox(height: 16),
                    const Text(
                      'No watches yet',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Add the first watch to start a session.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: tg.muted),
                    ),
                  ],
                ),
              ),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
            itemCount: list.length,
            separatorBuilder: (_, _) => const SizedBox(height: 8),
            itemBuilder: (context, i) {
              final w = list[i];
              final st = watchStats(w.id, sessions, rechecks);
              return Material(
                color: tg.card,
                borderRadius: BorderRadius.circular(14),
                child: InkWell(
                  key: ValueKey('watch-${w.id}'),
                  borderRadius: BorderRadius.circular(14),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => WatchScreen(watchId: w.id),
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: [
                        WatchThumb(watch: w, size: 56),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                w.name,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              if (w.brand.isNotEmpty || w.serial.isNotEmpty)
                                Text(
                                  [
                                    if (w.brand.isNotEmpty) w.brand,
                                    if (w.serial.isNotEmpty) w.serial,
                                  ].join(' · '),
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    color: tg.muted,
                                  ),
                                ),
                              const SizedBox(height: 6),
                              Wrap(
                                spacing: 6,
                                runSpacing: 4,
                                children: [
                                  _Pill(
                                    st.sessions == 0
                                        ? 'no sessions'
                                        : st.sessions == 1
                                        ? '1 session'
                                        : '${st.sessions} sessions',
                                  ),
                                  if (st.last != null)
                                    _Pill('last ${shortDate(st.last!)}'),
                                  if (st.recheckDue)
                                    _Pill('24 h due', warn: true),
                                ],
                              ),
                            ],
                          ),
                        ),
                        Icon(Icons.chevron_right, color: tg.muted),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          child: FilledButton(
            key: const ValueKey('add-watch'),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const WatchEditScreen()),
            ),
            child: const Text('Add a watch'),
          ),
        ),
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill(this.text, {this.warn = false});

  final String text;
  final bool warn;

  @override
  Widget build(BuildContext context) {
    final tg = context.tg;
    final color = warn ? tg.warning : tg.accent;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: TextStyle(fontSize: 11.5, color: color, fontWeight: FontWeight.w600),
      ),
    );
  }
}

/// The photo of a watch, or a watch icon.
class WatchThumb extends StatelessWidget {
  const WatchThumb({super.key, required this.watch, this.size = 56});

  final Watch watch;
  final double size;

  @override
  Widget build(BuildContext context) {
    final tg = context.tg;
    return SizedBox(
      width: size,
      height: size,
      child: watch.photoFile == null
          ? DecoratedBox(
              decoration: BoxDecoration(
                color: tg.surface,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(Icons.watch_outlined, color: tg.muted, size: size * 0.5),
            )
          : PhotoView(
              sessionId: -watch.id,
              file: watch.photoFile,
              height: size,
              compact: true,
            ),
    );
  }
}

/// Add or edit a watch. Only the name is required.
class WatchEditScreen extends ConsumerStatefulWidget {
  const WatchEditScreen({super.key, this.watch});

  final Watch? watch;

  @override
  ConsumerState<WatchEditScreen> createState() => _WatchEditScreenState();
}

class _WatchEditScreenState extends ConsumerState<WatchEditScreen> {
  static const _beatRates = [18000, 21600, 28800, 36000];

  late final _name = TextEditingController(text: widget.watch?.name ?? '');
  late final _brand = TextEditingController(text: widget.watch?.brand ?? '');
  late final _serial = TextEditingController(text: widget.watch?.serial ?? '');
  late final _lift = TextEditingController(
    text: widget.watch?.liftAngleDeg == null
        ? ''
        : fmtNum(widget.watch!.liftAngleDeg!),
  );
  late final _notes = TextEditingController(text: widget.watch?.notes ?? '');
  late int? _beat = widget.watch?.beatRateBph;
  Uint8List? _newPhoto;
  bool _removePhoto = false;

  @override
  void dispose() {
    _name.dispose();
    _brand.dispose();
    _serial.dispose();
    _lift.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _takePhoto() async {
    final photo = await captureConfirmed(
      context,
      ref,
      const CameraRequest(title: 'Watch photo'),
    );
    if (photo?.jpeg == null || !mounted) return;
    setState(() {
      _newPhoto = photo!.jpeg;
      _removePhoto = false;
    });
  }

  Future<void> _save() async {
    final name = _name.text.trim();
    if (name.isEmpty) return;
    final db = ref.read(databaseProvider);
    final store = ref.read(photoStoreProvider);
    final lift = parseNum(_lift.text);
    var id = widget.watch?.id;
    if (id == null) {
      id = await db
          .into(db.watches)
          .insert(
            WatchesCompanion.insert(
              name: name,
              brand: Value(_brand.text.trim()),
              serial: Value(_serial.text.trim()),
              beatRateBph: Value(_beat),
              liftAngleDeg: Value(lift),
              notes: Value(_notes.text.trim()),
              createdAt: ref.read(clockProvider).now(),
            ),
          );
    } else {
      await (db.update(db.watches)..where((t) => t.id.equals(id!))).write(
        WatchesCompanion(
          name: Value(name),
          brand: Value(_brand.text.trim()),
          serial: Value(_serial.text.trim()),
          beatRateBph: Value(_beat),
          liftAngleDeg: Value(lift),
          notes: Value(_notes.text.trim()),
        ),
      );
      // Past sessions keep the name of their watch up to date.
      await (db.update(db.sessions)..where((t) => t.watchId.equals(id!))).write(
        SessionsCompanion(watchName: Value(name)),
      );
    }
    final old = widget.watch?.photoFile;
    if (_newPhoto != null) {
      final saved = await store.save(
        jpeg: _newPhoto!,
        sessionId: -id,
        baseName: 'watch_${DateTime.now().millisecondsSinceEpoch}',
        tag: '',
        burn: false,
      );
      await (db.update(db.watches)..where((t) => t.id.equals(id!))).write(
        WatchesCompanion(photoFile: Value(saved.file)),
      );
      if (old != null) await store.delete(-id, old);
    } else if (_removePhoto && old != null) {
      await (db.update(db.watches)..where((t) => t.id.equals(id!))).write(
        const WatchesCompanion(photoFile: Value(null)),
      );
      await store.delete(-id, old);
    }
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _archiveOrDelete() async {
    final w = widget.watch!;
    final db = ref.read(databaseProvider);
    final count =
        await (db.select(db.sessions)..where((t) => t.watchId.equals(w.id)))
            .get();
    if (!mounted) return;
    final hasSessions = count.isNotEmpty;
    final sure = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(hasSessions ? 'Archive this watch?' : 'Delete this watch?'),
        content: Text(
          hasSessions
              ? '${w.name} disappears from the library. Its sessions are '
                    'kept.'
              : '${w.name} will be deleted.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(hasSessions ? 'Archive' : 'Delete'),
          ),
        ],
      ),
    );
    if (sure != true || !mounted) return;
    if (hasSessions) {
      await (db.update(db.watches)..where((t) => t.id.equals(w.id))).write(
        const WatchesCompanion(archived: Value(true)),
      );
    } else {
      await ref.read(photoStoreProvider).deleteSession(-w.id);
      await (db.delete(db.watches)..where((t) => t.id.equals(w.id))).go();
    }
    if (!mounted) return;
    // Back to the library (the watch page is no longer there).
    Navigator.of(context).popUntil((r) => r.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final tg = context.tg;
    final w = widget.watch;
    final hasPhoto =
        _newPhoto != null || (!_removePhoto && w?.photoFile != null);
    return Scaffold(
      appBar: TgAppBar(title: w == null ? 'New watch' : 'Edit watch'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
        children: [
          Center(
            child: InkWell(
              key: const ValueKey('watch-photo'),
              borderRadius: BorderRadius.circular(16),
              onTap: _takePhoto,
              child: Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  color: tg.card,
                  borderRadius: BorderRadius.circular(16),
                ),
                clipBehavior: Clip.antiAlias,
                child: _newPhoto != null
                    ? Image.memory(_newPhoto!, fit: BoxFit.cover)
                    : (!_removePhoto && w?.photoFile != null)
                    ? PhotoView(
                        sessionId: -w!.id,
                        file: w.photoFile,
                        height: 120,
                        compact: true,
                      )
                    : Icon(Icons.add_a_photo_outlined, color: tg.muted, size: 36),
              ),
            ),
          ),
          if (hasPhoto)
            Center(
              child: TextButton(
                onPressed: () => setState(() {
                  _newPhoto = null;
                  _removePhoto = true;
                }),
                child: const Text('Remove the photo'),
              ),
            ),
          const SizedBox(height: 12),
          TextField(
            key: const ValueKey('watch-name'),
            controller: _name,
            textCapitalization: TextCapitalization.sentences,
            onChanged: (_) => setState(() {}),
            decoration: tgInputDecoration(
              context,
              'Name',
              hint: 'e.g. Seiko 7S26',
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            key: const ValueKey('watch-brand'),
            controller: _brand,
            textCapitalization: TextCapitalization.sentences,
            decoration: tgInputDecoration(context, 'Brand / model'),
          ),
          const SizedBox(height: 10),
          TextField(
            key: const ValueKey('watch-serial'),
            controller: _serial,
            decoration: tgInputDecoration(context, 'Serial or nickname'),
          ),
          const SectionLabel('Beat rate (bph)'),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              for (final b in _beatRates)
                ChoiceChip(
                  label: Text('$b'),
                  selected: _beat == b,
                  onSelected: (on) => setState(() => _beat = on ? b : null),
                ),
            ],
          ),
          const SizedBox(height: 14),
          TextField(
            key: const ValueKey('watch-lift'),
            controller: _lift,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: tgInputDecoration(context, 'Lift angle', suffix: '°'),
          ),
          const SizedBox(height: 10),
          TextField(
            key: const ValueKey('watch-notes'),
            controller: _notes,
            minLines: 2,
            maxLines: 6,
            textCapitalization: TextCapitalization.sentences,
            decoration: tgInputDecoration(
              context,
              'Notes',
              hint: 'Movement, service history…',
            ),
          ),
          if (w != null) ...[
            const SizedBox(height: 18),
            TextButton(
              key: const ValueKey('archive-watch'),
              onPressed: _archiveOrDelete,
              child: Text(
                'Archive or delete this watch',
                style: TextStyle(color: tg.warning),
              ),
            ),
          ],
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          child: FilledButton(
            key: const ValueKey('save-watch'),
            onPressed: _name.text.trim().isEmpty ? null : _save,
            child: const Text('Save watch'),
          ),
        ),
      ),
    );
  }
}
