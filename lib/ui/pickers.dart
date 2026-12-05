import 'package:flutter/material.dart';

import '../domain/refresh_table.dart';
import '../theme/tg_colors.dart';
import 'format.dart';

/// A tappable card with a small label and a value (setup screen).
class TgField extends StatelessWidget {
  const TgField({
    super.key,
    required this.label,
    required this.value,
    required this.onTap,
  });

  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tg = context.tg;
    return Material(
      color: tg.card,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 60),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(label, style: TextStyle(fontSize: 12, color: tg.muted)),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A bottom sheet to choose the Weishi test period. Returns the period or null.
Future<int?> showPeriodSheet(BuildContext context, int current) {
  return showModalBottomSheet<int>(
    context: context,
    builder: (ctx) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(24, 20, 24, 8),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Weishi test period',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
              ),
            ),
          ),
          for (final p in weishiPeriods)
            ListTile(
              minTileHeight: 52,
              title: Text('$p s'),
              trailing: p == current
                  ? Icon(Icons.check, color: ctx.tg.accent)
                  : null,
              onTap: () => Navigator.pop(ctx, p),
            ),
          const SizedBox(height: 8),
        ],
      ),
    ),
  );
}

/// The style of a quieter filled button (green on a dark green card).
ButtonStyle tonalButtonStyle(BuildContext context) {
  final tg = context.tg;
  return FilledButton.styleFrom(
    backgroundColor: tg.accentContainer,
    foregroundColor: tg.accent,
  );
}

/// The look of a text field on the session screens.
InputDecoration tgInputDecoration(
  BuildContext context,
  String label, {
  String? hint,
  String? suffix,
}) {
  final tg = context.tg;
  OutlineInputBorder border() => OutlineInputBorder(
    borderRadius: BorderRadius.circular(12),
    borderSide: BorderSide.none,
  );
  return InputDecoration(
    labelText: label,
    hintText: hint,
    suffixText: suffix,
    filled: true,
    fillColor: tg.card,
    border: border(),
    enabledBorder: border(),
  );
}

/// The answer of [showBeatRateSheet]: [bph] is null for Auto.
class BeatRateChoice {
  const BeatRateChoice(this.bph);
  final int? bph;
}

/// Beat rates offered as shortcuts.
const beatRateShortcuts = [18000, 21600, 28800, 36000];

/// Parses a beat rate typed by the user: whole bph between 3600 and 72000.
int? parseBeatRate(String text) {
  final v = int.tryParse(text.trim());
  return v != null && v >= 3600 && v <= 72000 ? v : null;
}

/// A sheet to choose the Weishi beat rate: Auto or a number.
Future<BeatRateChoice?> showBeatRateSheet(BuildContext context, int? current) {
  return showModalBottomSheet<BeatRateChoice>(
    context: context,
    isScrollControlled: true,
    builder: (ctx) => _BeatRateSheet(current: current),
  );
}

class _BeatRateSheet extends StatefulWidget {
  const _BeatRateSheet({required this.current});

  final int? current;

  @override
  State<_BeatRateSheet> createState() => _BeatRateSheetState();
}

class _BeatRateSheetState extends State<_BeatRateSheet> {
  late bool _auto = widget.current == null;
  late final _text = TextEditingController(
    text: widget.current?.toString() ?? '',
  );

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tg = context.tg;
    final valid = _auto || parseBeatRate(_text.text) != null;
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          24,
          20,
          24,
          16 + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Weishi beat rate',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              children: [
                ChoiceChip(
                  key: const ValueKey('beat-auto'),
                  label: const Text('Auto'),
                  selected: _auto,
                  onSelected: (_) => setState(() => _auto = true),
                ),
                ChoiceChip(
                  key: const ValueKey('beat-number'),
                  label: const Text('Number'),
                  selected: !_auto,
                  onSelected: (_) => setState(() => _auto = false),
                ),
              ],
            ),
            if (!_auto) ...[
              const SizedBox(height: 12),
              TextField(
                key: const ValueKey('beat-text'),
                controller: _text,
                autofocus: true,
                keyboardType: TextInputType.number,
                onChanged: (_) => setState(() {}),
                decoration: tgInputDecoration(context, 'Beat rate', suffix: 'bph'),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  for (final b in beatRateShortcuts)
                    ActionChip(
                      label: Text('$b'),
                      onPressed: () => setState(() => _text.text = '$b'),
                    ),
                ],
              ),
            ],
            const SizedBox(height: 8),
            Text(
              'Each new session starts with this value.',
              style: TextStyle(fontSize: 12.5, color: tg.muted),
            ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                key: const ValueKey('beat-save'),
                onPressed: valid
                    ? () => Navigator.pop(
                        context,
                        BeatRateChoice(_auto ? null : parseBeatRate(_text.text)),
                      )
                    : null,
                child: const Text('Save'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A dialog to type the lift angle in degrees (10 to 90).
Future<double?> showLiftAngleDialog(BuildContext context, double current) {
  final c = TextEditingController(text: fmtNum(current));
  return showDialog<double>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setState) {
        final v = parseNum(c.text);
        final ok = v != null && v >= 10 && v <= 90;
        return AlertDialog(
          title: const Text('Weishi lift angle'),
          content: TextField(
            key: const ValueKey('lift-text'),
            controller: c,
            autofocus: true,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            onChanged: (_) => setState(() {}),
            decoration: tgInputDecoration(ctx, 'Lift angle', suffix: '°'),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            TextButton(
              key: const ValueKey('lift-save'),
              onPressed: ok ? () => Navigator.pop(ctx, v) : null,
              child: const Text('Save'),
            ),
          ],
        );
      },
    ),
  );
}
