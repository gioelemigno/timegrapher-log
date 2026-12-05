import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/database.dart';
import '../data/session_controller.dart';
import '../data/settings.dart';
import '../domain/positions.dart';
import '../domain/refresh_table.dart';
import '../theme/tg_colors.dart';
import 'common.dart';
import 'format.dart';
import 'pickers.dart';
import 'session_screen.dart';

/// Step 1: the watch and the procedure. Defaults come from Settings and can be
/// changed for this session only.
class SetupScreen extends ConsumerStatefulWidget {
  const SetupScreen({super.key, required this.watch});

  /// The watch of the library this session is for.
  final Watch watch;

  @override
  ConsumerState<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends ConsumerState<SetupScreen> {
  final _lift = TextEditingController();
  final _beatText = TextEditingController();
  final _temp = TextEditingController();
  final _notes = TextEditingController();

  bool _beatAuto = true;
  bool _demagnetized = false;
  late int _period;
  late int _settle;
  late int _updates;
  late int _rest;

  /// The sequence of the Settings; each entry can be left out of this session.
  late List<SeqEntry> _sequence;
  final Set<int> _skipped = {};

  @override
  void initState() {
    super.initState();
    final s = ref.read(settingsProvider);
    _period = s.periodS;
    _settle = s.settleS;
    _updates = s.fullUpdatesN;
    _rest = s.restMin;
    _sequence = [
      for (final e in s.sequence)
        if (e.enabled) e,
    ];
    _beatAuto = s.beatRateBph == null;
    if (s.beatRateBph != null) _beatText.text = '${s.beatRateBph}';
    _lift.text = fmtNum(s.liftAngleDeg);
  }

  @override
  void dispose() {
    _lift.dispose();
    _beatText.dispose();
    _temp.dispose();
    _notes.dispose();
    super.dispose();
  }

  List<SeqEntry> get _chosen => [
    for (var i = 0; i < _sequence.length; i++)
      if (!_skipped.contains(i)) _sequence[i],
  ];

  /// The beat rate typed, or null for Auto. Not valid: see [_beatValid].
  int? get _beat => _beatAuto ? null : parseBeatRate(_beatText.text);
  bool get _beatValid => _beatAuto || parseBeatRate(_beatText.text) != null;

  /// The lift angle of the watch when it differs from the one typed.
  double? get _liftMismatch {
    final w = widget.watch.liftAngleDeg;
    final v = parseNum(_lift.text);
    if (w == null || v == null || (w - v).abs() < 0.05) return null;
    return w;
  }

  Future<void> _pickNumber({
    required String title,
    required int value,
    required int min,
    required int max,
    int step = 1,
    String unit = '',
    required ValueChanged<int> onPicked,
  }) async {
    final v = await showNumberDialog(
      context,
      title: title,
      initial: value,
      min: min,
      max: max,
      step: step,
      unit: unit,
    );
    if (v != null) setState(() => onPicked(v));
  }

  Future<void> _continue() async {
    final settings = ref.read(settingsProvider);
    final data = SetupData(
      watchName: widget.watch.name,
      watchId: widget.watch.id,
      beatRateBph: _beat,
      liftAngleDeg: parseNum(_lift.text),
      temperatureC: parseNum(_temp.text),
      demagnetized: _demagnetized,
      notes: _notes.text.trim(),
      periodS: _period,
      settleS: _settle,
      fullUpdatesN: _updates,
      restMin: _rest,
      positions: _chosen,
      table: settings.refreshTable,
      restLimits: settings.restLimits,
      placementLimits: settings.placementLimits,
      mountPhoto: settings.mountingPhoto,
    );
    await ref.read(sessionControllerProvider.notifier).start(data);
    if (!mounted) return;
    await Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => const SessionScreen()),
    );
  }

  Widget _positionChip(int i, TgColors tg) {
    final on = !_skipped.contains(i);
    final number = 1 + [for (var k = 0; k < i; k++) k].where((k) => !_skipped.contains(k)).length;
    return InkWell(
      key: ValueKey('pos-$i'),
      borderRadius: BorderRadius.circular(12),
      onTap: () => setState(() {
        if (on) {
          _skipped.add(i);
        } else {
          _skipped.remove(i);
        }
      }),
      child: Semantics(
        selected: on,
        label: '${_sequence[i].code}, ${on ? 'used' : 'skipped'}',
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: on ? tg.accentContainer : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: on ? tg.accent : tg.line,
              width: 2,
            ),
          ),
          child: Text(
            on ? '$number ${_sequence[i].code}' : _sequence[i].code,
            style: TextStyle(
              color: on ? tg.accent : tg.muted,
              fontWeight: on ? FontWeight.w600 : FontWeight.w400,
              fontSize: 14,
              decoration: on ? null : TextDecoration.lineThrough,
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _decoration(
    BuildContext context,
    String label, {
    String? hint,
    String? suffix,
  }) {
    final tg = context.tg;
    return InputDecoration(
      labelText: label,
      hintText: hint,
      suffixText: suffix,
      filled: true,
      fillColor: tg.card,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tg = context.tg;
    final settings = ref.watch(settingsProvider);
    final tLast = RefreshTable(overrides: settings.refreshOverrides)
        .profileFor(_period)
        .tLast(_updates);

    return Scaffold(
      appBar: const TgAppBar(
        title: 'New session',
        subtitle: 'After service check',
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: tg.accentContainer,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: tg.accent, width: 2),
            ),
            child: Row(
              children: [
                Icon(Icons.watch_outlined, color: tg.accent),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.watch.name,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (widget.watch.brand.isNotEmpty ||
                          widget.watch.serial.isNotEmpty)
                        Text(
                          [
                            if (widget.watch.brand.isNotEmpty) widget.watch.brand,
                            if (widget.watch.serial.isNotEmpty) widget.watch.serial,
                          ].join(' · '),
                          style: TextStyle(fontSize: 12.5, color: tg.muted),
                        ),
                    ],
                  ),
                ),
                if (widget.watch.liftAngleDeg != null)
                  Text(
                    'lift ${fmtNum(widget.watch.liftAngleDeg!)}°',
                    style: TextStyle(fontSize: 13, color: tg.muted),
                  ),
              ],
            ),
          ),
          const SectionLabel('This session'),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _temp,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                    signed: true,
                  ),
                  decoration: _decoration(context, 'Temperature', suffix: '°C'),
                ),
              ),
            ],
          ),
          SwitchRow(
            title: 'Demagnetized',
            value: _demagnetized,
            onChanged: (v) => setState(() => _demagnetized = v),
          ),
          const SectionLabel('Positions · tap to use or skip'),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (var i = 0; i < _sequence.length; i++) _positionChip(i, tg),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '${_chosen.length} of ${_sequence.length} positions in this '
            'session. The list comes from Settings; the change applies only '
            'here.',
            style: TextStyle(fontSize: 12, color: tg.muted),
          ),
          const SectionLabel('Weishi settings'),
          Text('Beat rate', style: TextStyle(color: tg.muted)),
          const SizedBox(height: 8),
          Row(
            children: [
              ChoiceChip(
                key: const ValueKey('beat-auto'),
                label: Text(
                  'Auto',
                  style: TextStyle(
                    color: _beatAuto ? tg.accent : tg.ink,
                    fontWeight: _beatAuto ? FontWeight.w600 : FontWeight.w400,
                  ),
                ),
                selected: _beatAuto,
                onSelected: (_) => setState(() {
                  _beatAuto = true;
                  _beatText.clear();
                }),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  key: const ValueKey('beat-text'),
                  controller: _beatText,
                  keyboardType: TextInputType.number,
                  onChanged: (t) =>
                      setState(() => _beatAuto = t.trim().isEmpty),
                  decoration: _decoration(
                    context,
                    'Enter a number',
                    suffix: 'bph',
                  ).copyWith(
                    errorText: _beatValid ? null : '3600 to 72000',
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          TextField(
            key: const ValueKey('lift-field'),
            controller: _lift,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            onChanged: (_) => setState(() {}),
            decoration: _decoration(context, 'Lift angle', suffix: '°'),
          ),
          if (_liftMismatch case final w?)
            Container(
              key: const ValueKey('lift-warning'),
              margin: const EdgeInsets.only(top: 10),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: tg.warning.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: tg.warning, width: 2),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Lift angle differs from the watch.',
                    style: TextStyle(
                      color: tg.warning,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${widget.watch.name} is set to ${fmtNum(w)}°, the Weishi '
                    'is at ${_lift.text.trim()}°. Amplitude readings will be '
                    'off unless the Weishi is set to ${fmtNum(w)}°.',
                    style: TextStyle(color: tg.warning, fontSize: 13.5),
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton(
                    key: const ValueKey('use-watch-lift'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: tg.warning,
                      side: BorderSide(color: tg.warning),
                    ),
                    onPressed: () => setState(() => _lift.text = fmtNum(w)),
                    child: Text('Use ${fmtNum(w)}° for this session'),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: TgField(
                  label: 'Test period',
                  value: '$_period s',
                  onTap: () async {
                    final p = await showPeriodSheet(context, _period);
                    if (p != null) {
                      setState(() {
                        _period = p;
                        _updates = RefreshTable.defaultFullUpdates(p);
                      });
                    }
                  },
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TgField(
                  label: 'Updates to wait',
                  value: '$_updates · ≈ ${tLast.round()} s',
                  onTap: () => _pickNumber(
                    title: 'Full updates to wait',
                    value: _updates,
                    min: 1,
                    max: 10,
                    onPicked: (v) => _updates = v,
                  ),
                ),
              ),
            ],
          ),
          const SectionLabel('Timing'),
          Row(
            children: [
              Expanded(
                child: TgField(
                  label: 'Settle',
                  value: '$_settle s',
                  onTap: () => _pickNumber(
                    title: 'Settle after placing',
                    value: _settle,
                    min: 5,
                    max: 300,
                    step: 5,
                    unit: 's',
                    onPicked: (v) => _settle = v,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TgField(
                  label: 'Rest after wind',
                  value: '$_rest min',
                  onTap: () => _pickNumber(
                    title: 'Rest after winding',
                    value: _rest,
                    min: 0,
                    max: 120,
                    step: 5,
                    unit: 'min',
                    onPicked: (v) => _rest = v,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _notes,
            minLines: 1,
            maxLines: 3,
            textCapitalization: TextCapitalization.sentences,
            decoration: _decoration(
              context,
              'Notes',
              hint: 'e.g. new mainspring',
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (_chosen.isEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    'Keep at least one position.',
                    style: TextStyle(color: tg.warning, fontSize: 13),
                  ),
                ),
              FilledButton(
                key: const ValueKey('setup-continue'),
                onPressed: _chosen.isEmpty || !_beatValid || parseNum(_lift.text) == null
                    ? null
                    : _continue,
                child: const Text('Continue'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
