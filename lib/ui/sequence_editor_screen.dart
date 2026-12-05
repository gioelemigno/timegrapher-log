import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/settings.dart';
import '../domain/positions.dart';
import '../theme/tg_colors.dart';
import 'common.dart';
import 'position_icon.dart';

/// Drag to reorder, a switch per position, presets, add a custom position.
/// Changes are kept in a draft until "Save sequence".
class SequenceEditorScreen extends ConsumerStatefulWidget {
  const SequenceEditorScreen({super.key});

  @override
  ConsumerState<SequenceEditorScreen> createState() =>
      _SequenceEditorScreenState();
}

class _SequenceEditorScreenState extends ConsumerState<SequenceEditorScreen> {
  late List<SeqEntry> _draft;
  late ScaffoldMessengerState _messenger;

  @override
  void initState() {
    super.initState();
    _draft = [...ref.read(settingsProvider).sequence];
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _messenger = ScaffoldMessenger.of(context);
  }

  @override
  void dispose() {
    // The messenger lives above all screens: without this, the "deleted /
    // Undo" message would follow the user to the next screen.
    final messenger = _messenger;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Skipped if the whole app is going away.
      if (messenger.mounted) messenger.clearSnackBars();
    });
    super.dispose();
  }

  void _save() {
    ref.read(settingsProvider.notifier).setSequence(_draft);
    Navigator.of(context).pop();
  }

  Future<void> _add() async {
    final entry = await showDialog<SeqEntry>(
      context: context,
      builder: (_) => _AddPositionDialog(
        existing: {for (final e in _draft) e.code.toUpperCase()},
      ),
    );
    if (entry != null) setState(() => _draft = [..._draft, entry]);
  }

  /// Hold a row: a menu with "Delete position".
  Future<void> _showMenu(int index) async {
    unawaited(HapticFeedback.mediumImpact());
    final e = _draft[index];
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
                  '${e.name} (${e.code})',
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
              title: const Text('Delete position'),
              onTap: () => Navigator.pop(ctx, 'delete'),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
    if (action == 'delete' && mounted) _delete(index);
  }

  /// Removes a row from the draft; the snackbar offers Undo (same place).
  void _delete(int index) {
    final removed = _draft[index];
    setState(() {
      _draft = [
        for (var i = 0; i < _draft.length; i++)
          if (i != index) _draft[i],
      ];
    });
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('${removed.name} deleted'),
          // A snack bar with an action stays until dismissed unless told not to.
          persist: false,
          duration: const Duration(seconds: 4),
          behavior: SnackBarBehavior.floating,
          // Float above the Reset / Save buttons.
          margin: const EdgeInsets.fromLTRB(20, 0, 20, 100),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () {
              if (!mounted) return;
              setState(() {
                final list = [..._draft];
                list.insert(index > list.length ? list.length : index, removed);
                _draft = list;
              });
            },
          ),
        ),
      );
  }

  Widget _row(int index, int? number) {
    final tg = context.tg;
    final e = _draft[index];
    Widget row = Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.fromLTRB(2, 6, 10, 6),
      decoration: BoxDecoration(
        color: tg.card,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          ReorderableDragStartListener(
            index: index,
            child: SizedBox(
              width: 44,
              height: 56,
              child: Icon(Icons.drag_indicator, color: tg.muted),
            ),
          ),
          Container(
            width: 24,
            height: 24,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: number == null ? tg.line : tg.accent,
            ),
            child: Text(
              number == null ? '–' : '$number',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: number == null ? tg.muted : tg.onAccent,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Opacity(
            opacity: e.enabled ? 1 : 0.45,
            child: EntryIcon(entry: e, size: 56),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Opacity(
              opacity: e.enabled ? 1 : 0.55,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    e.name,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    '${e.code} · ${e.hint}',
                    style: TextStyle(fontSize: 12, color: tg.muted),
                  ),
                ],
              ),
            ),
          ),
          Switch(
            value: e.enabled,
            onChanged: (v) => setState(
              () => _draft = [
                for (var i = 0; i < _draft.length; i++)
                  i == index ? _draft[i].copyWith(enabled: v) : _draft[i],
              ],
            ),
          ),
        ],
      ),
    );

    return KeyedSubtree(
      key: ValueKey('row-${e.code}'),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onLongPress: () => _showMenu(index),
        child: row,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tg = context.tg;
    final preset = detectPreset(_draft);
    final anyEnabled = _draft.any((e) => e.enabled);

    var counter = 0;
    final numbers = [for (final e in _draft) e.enabled ? ++counter : null];

    return Scaffold(
      appBar: const TgAppBar(
        title: 'Position sequence',
        subtitle: 'Drag to reorder · switch off to skip',
      ),
      body: Column(
        children: [
          Expanded(
            child: ReorderableListView(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
              buildDefaultDragHandles: false,
              proxyDecorator: (child, index, animation) => Material(
                color: Colors.transparent,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: tg.accent, width: 1.5),
                  ),
                  child: child,
                ),
              ),
              onReorderItem: (oldIndex, newIndex) => setState(() {
                final list = [..._draft];
                final moved = list.removeAt(oldIndex);
                list.insert(newIndex, moved);
                _draft = list;
              }),
              header: Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    for (final p in SeqPreset.values)
                      ChoiceChip(
                        label: Text(
                          presetLabel(p),
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: preset == p
                                ? FontWeight.w600
                                : FontWeight.w400,
                            color: preset == p ? tg.accent : tg.ink,
                          ),
                        ),
                        selected: preset == p,
                        onSelected: (_) {
                          if (p != SeqPreset.custom) {
                            setState(() => _draft = sequenceForPreset(p));
                          }
                        },
                      ),
                  ],
                ),
              ),
              footer: Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Column(
                  children: [
                    InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: _add,
                      child: Container(
                        height: 52,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: tg.line, width: 1.5),
                        ),
                        child: Text(
                          '+ Add position (e.g. 45° dial up)',
                          style: TextStyle(
                            color: tg.accent,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Hold a position to delete it. '
                      'Saved as the default for all watches.',
                      style: TextStyle(fontSize: 12.5, color: tg.muted),
                    ),
                  ],
                ),
              ),
              children: [
                for (var i = 0; i < _draft.length; i++) _row(i, numbers[i]),
              ],
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (!anyEnabled)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Text(
                        'Turn on at least one position.',
                        style: TextStyle(color: tg.warning, fontSize: 13),
                      ),
                    ),
                  Row(
                    children: [
                      SizedBox(
                        width: 120,
                        child: OutlinedButton(
                          onPressed: () => setState(
                            () =>
                                _draft = sequenceForPreset(SeqPreset.standard6),
                          ),
                          child: const Text('Reset'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: FilledButton(
                          onPressed: anyEnabled ? _save : null,
                          child: const Text('Save sequence'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AddPositionDialog extends StatefulWidget {
  const _AddPositionDialog({required this.existing});

  final Set<String> existing;

  @override
  State<_AddPositionDialog> createState() => _AddPositionDialogState();
}

class _AddPositionDialogState extends State<_AddPositionDialog> {
  final _name = TextEditingController();
  final _code = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _code.dispose();
    super.dispose();
  }

  void _submit() {
    final name = _name.text.trim();
    final code = _code.text.trim().toUpperCase();
    if (name.isEmpty || code.isEmpty) {
      setState(() => _error = 'Enter a name and a short code.');
    } else if (widget.existing.contains(code)) {
      setState(() => _error = 'The code $code is already used.');
    } else {
      Navigator.pop(context, SeqEntry(code: code, customName: name));
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add position'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _name,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Name',
                hintText: '45° dial up',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _code,
              maxLength: 4,
              textCapitalization: TextCapitalization.characters,
              decoration: const InputDecoration(
                labelText: 'Short code',
                hintText: '45U',
              ),
            ),
            if (_error != null)
              Text(
                _error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        TextButton(onPressed: _submit, child: const Text('Add')),
      ],
    );
  }
}
