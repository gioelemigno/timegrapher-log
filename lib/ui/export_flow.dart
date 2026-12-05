import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/export_format.dart';
import '../services/export_service.dart';
import '../theme/tg_colors.dart';

const _kinds = <(ExportKind, String, String)>[
  (ExportKind.markdown, 'Markdown', 'summary.md and the photos in media/'),
  (ExportKind.csv, 'Table (CSV)', 'Opens in any spreadsheet'),
  (ExportKind.json, 'Full record (JSON)', 'Every value and time'),
  (ExportKind.photos, 'Photos', 'One photo per position'),
  (ExportKind.all, 'Everything', 'Markdown, CSV, JSON and photos'),
];

enum _How { folder, zip }

Widget _header(BuildContext context, String? step, String title) {
  final tg = context.tg;
  return Padding(
    padding: const EdgeInsets.fromLTRB(24, 20, 24, 8),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (step != null)
          Text(
            step,
            style: TextStyle(
              color: tg.accent,
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.8,
            ),
          ),
        Text(
          title,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
        ),
      ],
    ),
  );
}

/// Export or share a session: what to export, then how to save it (a folder or
/// one ZIP), then where.
Future<void> runExport(
  BuildContext context,
  WidgetRef ref,
  ExportBundle b, {
  required bool share,
}) async {
  final kind = await showModalBottomSheet<ExportKind>(
    context: context,
    isScrollControlled: true,
    builder: (ctx) => SafeArea(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _header(
              ctx,
              share ? null : 'STEP 1 OF 2',
              share ? 'Share…' : 'What to export',
            ),
            for (final (k, title, sub) in _kinds)
              ListTile(
                key: ValueKey('export-${k.name}'),
                minTileHeight: 60,
                title: Text(title),
                subtitle: Text(sub),
                onTap: () => Navigator.pop(ctx, k),
              ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    ),
  );
  if (kind == null || !context.mounted) return;

  final kindTitle = _kinds.firstWhere((k) => k.$1 == kind).$2;
  final messenger = ScaffoldMessenger.of(context);
  final svc = ref.read(exportServiceProvider);
  final sink = ref.read(exportSinkProvider);
  final sessionId = b.session.id;
  void say(String text) => messenger
    ..clearSnackBars()
    ..showSnackBar(SnackBar(content: Text(text), persist: false));

  try {
    say('Preparing the export…');
    final plan = await svc.plan(b, kind);
    messenger.hideCurrentSnackBar();
    if (!context.mounted) return;

    if (share) {
      final file = plan.flat
          ? await svc.singleFile(plan, sessionId: sessionId)
          : await svc.zip(plan, sessionId: sessionId);
      await sink.share(file, subject: b.session.watchName);
      return;
    }

    final how = await showModalBottomSheet<_How>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => SafeArea(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _header(ctx, 'STEP 2 OF 2', '$kindTitle · how to save it?'),
              _HowOption(
                key: const ValueKey('how-folder'),
                title: 'Folder',
                subtitle: plan.flat
                    ? 'The file, ready to open'
                    : 'A real folder, ready to open',
                preview: plan.folderPreview(),
                onTap: () => Navigator.pop(ctx, _How.folder),
              ),
              _HowOption(
                key: const ValueKey('how-zip'),
                title: 'ZIP',
                subtitle: 'One file with the same content',
                preview: plan.zipName,
                onTap: () => Navigator.pop(ctx, _How.zip),
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
    if (how == null || !context.mounted) return;

    if (how == _How.zip) {
      final file = await svc.zip(plan, sessionId: sessionId);
      final ok = await sink.save(file);
      say(ok ? 'Saved ${file.name}' : 'Not saved');
      return;
    }

    final folder = await showModalBottomSheet<ExportFolder>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _FolderSheet(plan: plan, title: kindTitle),
    );
    if (folder == null) return;
    say('Saving…');
    final written = await sink.saveToFolder(plan, folder);
    say('Saved $written in ${folder.label}');
  } catch (e) {
    say('Export failed: $e');
  }
}

class _HowOption extends StatelessWidget {
  const _HowOption({
    super.key,
    required this.title,
    required this.subtitle,
    required this.preview,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final String preview;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tg = context.tg;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: tg.line),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
              Text(subtitle, style: TextStyle(color: tg.muted, fontSize: 13)),
              const SizedBox(height: 6),
              Text(
                preview,
                style: TextStyle(
                  color: tg.accent,
                  fontFamily: 'monospace',
                  fontSize: 12,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Where the folder goes: the last one used, or a new one from the system
/// folder picker.
class _FolderSheet extends ConsumerWidget {
  const _FolderSheet({required this.plan, required this.title});

  final ExportPlan plan;
  final String title;

  Future<void> _pick(WidgetRef ref) async {
    final f = await ref.read(exportSinkProvider).pickFolder();
    if (f != null) ref.read(exportFolderProvider.notifier).set(f);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tg = context.tg;
    final folder = ref.watch(exportFolderProvider);
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _header(context, 'FOLDER · WHERE?', title),
          Container(
            margin: const EdgeInsets.fromLTRB(24, 6, 24, 10),
            padding: const EdgeInsets.fromLTRB(14, 10, 6, 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: tg.line),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    folder?.label ?? 'No folder chosen yet',
                    key: const ValueKey('folder-label'),
                    style: TextStyle(
                      color: folder == null ? tg.muted : tg.accent,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                TextButton(
                  key: const ValueKey('folder-change'),
                  onPressed: () => _pick(ref),
                  child: Text(folder == null ? 'Choose' : 'Change'),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Text(
              plan.flat
                  ? 'Saves ${plan.entries.first.path}'
                  : 'Creates ${plan.name}/ with ${plan.topLevel.join(', ')}',
              style: TextStyle(color: tg.muted, fontSize: 12.5),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
            child: SizedBox(
              width: double.infinity,
              child: FilledButton(
                key: const ValueKey('folder-save'),
                onPressed: () async {
                  if (folder == null) {
                    await _pick(ref);
                  } else {
                    Navigator.pop(context, folder);
                  }
                },
                child: Text(folder == null ? 'Choose a folder' : 'Save here'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
