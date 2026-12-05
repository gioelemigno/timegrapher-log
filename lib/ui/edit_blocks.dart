import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';

import '../theme/tg_colors.dart';
import 'format.dart';
import 'pickers.dart';

/// Hold a block: a bottom menu (like the one for the positions in Settings)
/// with one option. Returns true when the option was chosen.
Future<bool> showEditMenu(
  BuildContext context, {
  required String title,
  required String option,
}) async {
  unawaited(HapticFeedback.mediumImpact());
  final chosen = await showModalBottomSheet<bool>(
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
                title,
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
              ),
            ),
          ),
          ListTile(
            key: const ValueKey('edit-option'),
            minTileHeight: 56,
            leading: Icon(Icons.edit_outlined, color: ctx.tg.accent),
            title: Text(option),
            onTap: () => Navigator.pop(ctx, true),
          ),
          const SizedBox(height: 8),
        ],
      ),
    ),
  );
  return chosen == true;
}

/// The frame of a block: a small green label, the content, and the edit menu
/// on a long press. While editing, it is outlined and shows Cancel / Done.
class _Block extends StatelessWidget {
  const _Block({
    required this.label,
    required this.editing,
    required this.child,
    required this.onHold,
    required this.onCancel,
    required this.onDone,
    required this.holdLabel,
  });

  final String label;
  final bool editing;
  final Widget child;
  final VoidCallback onHold;
  final VoidCallback onCancel;
  final VoidCallback onDone;
  final String holdLabel;

  @override
  Widget build(BuildContext context) {
    final tg = context.tg;
    return Semantics(
      customSemanticsActions: {CustomSemanticsAction(label: holdLabel): onHold},
      child: Material(
        color: editing ? tg.accentContainer : tg.card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: editing
              ? BorderSide(color: tg.accent, width: 2)
              : BorderSide.none,
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onLongPress: editing ? null : onHold,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label.toUpperCase(),
                  style: TextStyle(
                    color: tg.accent,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.8,
                  ),
                ),
                const SizedBox(height: 6),
                child,
                if (editing)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton(
                          key: const ValueKey('edit-cancel'),
                          onPressed: onCancel,
                          child: const Text('Cancel'),
                        ),
                        const SizedBox(width: 6),
                        FilledButton(
                          key: const ValueKey('edit-done'),
                          onPressed: onDone,
                          style: FilledButton.styleFrom(
                            minimumSize: const Size(96, 44),
                          ),
                          child: const Text('Done'),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A block with free text (a comment): hold it, choose "Edit …", type, Done.
class TextBlock extends StatefulWidget {
  const TextBlock({
    super.key,
    required this.label,
    required this.menuTitle,
    required this.menuOption,
    required this.value,
    required this.empty,
    required this.onSave,
  });

  final String label;
  final String menuTitle;
  final String menuOption;
  final String value;

  /// Shown, muted, when there is no text.
  final String empty;
  final Future<void> Function(String text) onSave;

  @override
  State<TextBlock> createState() => _TextBlockState();
}

class _TextBlockState extends State<TextBlock> {
  bool _editing = false;
  final _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _hold() async {
    if (!await showEditMenu(
      context,
      title: widget.menuTitle,
      option: widget.menuOption,
    )) {
      return;
    }
    if (!mounted) return;
    setState(() {
      _text.text = widget.value;
      _editing = true;
    });
  }

  Future<void> _done() async {
    final text = _text.text;
    setState(() => _editing = false);
    await widget.onSave(text);
  }

  @override
  Widget build(BuildContext context) {
    final tg = context.tg;
    return _Block(
      label: widget.label,
      editing: _editing,
      holdLabel: widget.menuOption,
      onHold: _hold,
      onCancel: () => setState(() => _editing = false),
      onDone: _done,
      child: _editing
          ? TextField(
              key: const ValueKey('edit-text'),
              controller: _text,
              autofocus: true,
              minLines: 2,
              maxLines: 8,
              textCapitalization: TextCapitalization.sentences,
              decoration: tgInputDecoration(context, widget.label),
            )
          : Text(
              widget.value.isEmpty ? widget.empty : widget.value,
              style: TextStyle(
                fontSize: 15,
                height: 1.35,
                color: widget.value.isEmpty ? tg.muted : tg.ink,
              ),
            ),
    );
  }
}

/// The three values of a position: big numbers, editable like a comment.
class MeasurementsBlock extends StatefulWidget {
  const MeasurementsBlock({
    super.key,
    required this.rate,
    required this.amplitude,
    required this.beatError,
    required this.onSave,
  });

  final double? rate;
  final double? amplitude;
  final double? beatError;
  final Future<void> Function(double? rate, double? amp, double? beat) onSave;

  @override
  State<MeasurementsBlock> createState() => _MeasurementsBlockState();
}

class _MeasurementsBlockState extends State<MeasurementsBlock> {
  bool _editing = false;
  final _rate = TextEditingController();
  final _amp = TextEditingController();
  final _beat = TextEditingController();

  @override
  void dispose() {
    _rate.dispose();
    _amp.dispose();
    _beat.dispose();
    super.dispose();
  }

  static String _t(double? v) => v == null ? '' : fmtNum(v);

  Future<void> _hold() async {
    if (!await showEditMenu(
      context,
      title: 'Measurements',
      option: 'Edit measurements',
    )) {
      return;
    }
    if (!mounted) return;
    setState(() {
      _rate.text = _t(widget.rate);
      _amp.text = _t(widget.amplitude);
      _beat.text = _t(widget.beatError);
      _editing = true;
    });
  }

  Future<void> _done() async {
    final r = parseNum(_rate.text);
    final a = parseNum(_amp.text);
    final b = parseNum(_beat.text);
    setState(() => _editing = false);
    await widget.onSave(r, a, b);
  }

  Widget _big(BuildContext context, String value, String unit) => Expanded(
    child: Column(
      children: [
        Text(
          value,
          style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w600),
        ),
        Text(unit, style: TextStyle(fontSize: 12, color: context.tg.muted)),
      ],
    ),
  );

  Widget _field(
    Key key,
    TextEditingController c,
    String label, {
    bool signed = false,
  }) => Expanded(
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 3),
      child: TextField(
        key: key,
        controller: c,
        keyboardType: TextInputType.numberWithOptions(
          decimal: true,
          signed: signed,
        ),
        decoration: tgInputDecoration(context, label),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    String dash(double? v, {bool plus = false}) {
      if (v == null) return '–';
      final t = fmtNum(v);
      return plus && v > 0 ? '+$t' : t;
    }

    return _Block(
      label: 'Measurements',
      editing: _editing,
      holdLabel: 'Edit measurements',
      onHold: _hold,
      onCancel: () => setState(() => _editing = false),
      onDone: _done,
      child: _editing
          ? Row(
              children: [
                _field(const ValueKey('edit-rate'), _rate, 'Rate s/day', signed: true),
                _field(const ValueKey('edit-amp'), _amp, 'Amp °'),
                _field(const ValueKey('edit-beat'), _beat, 'Beat err ms'),
              ],
            )
          : Row(
              children: [
                _big(context, dash(widget.rate, plus: true), 's/day'),
                _big(context, dash(widget.amplitude), 'amp °'),
                _big(context, dash(widget.beatError), 'BE ms'),
              ],
            ),
    );
  }
}
