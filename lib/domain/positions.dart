import 'dart:convert';

/// Which group a position belongs to (kept for later use; the summary is a
/// plain table, so nothing computes with groups yet).
enum PositionGroup { horizontal, vertical, other }

class PositionDef {
  const PositionDef({
    required this.code,
    required this.name,
    required this.caption,
    required this.hint,
    required this.group,
  });

  final String code;
  final String name;

  /// Short caption shown on the Place screen.
  final String caption;

  /// Sub-title shown in the sequence editor.
  final String hint;
  final PositionGroup group;
}

/// Left and right are defined with the dial facing the user.
const Map<String, PositionDef> builtInPositions = {
  'DD': PositionDef(
    code: 'DD',
    name: 'Dial down',
    caption: 'face toward the table',
    hint: 'horizontal',
    group: PositionGroup.horizontal,
  ),
  'DU': PositionDef(
    code: 'DU',
    name: 'Dial up',
    caption: 'face up',
    hint: 'horizontal',
    group: PositionGroup.horizontal,
  ),
  'CD': PositionDef(
    code: 'CD',
    name: 'Crown down',
    caption: 'crown touches the table',
    hint: 'on the crown',
    group: PositionGroup.vertical,
  ),
  'CU': PositionDef(
    code: 'CU',
    name: 'Crown up',
    caption: 'crown at the top',
    hint: 'crown on top',
    group: PositionGroup.vertical,
  ),
  'CL': PositionDef(
    code: 'CL',
    name: 'Crown left',
    caption: 'crown to the left, 12 at the bottom',
    hint: 'dial view',
    group: PositionGroup.vertical,
  ),
  'CR': PositionDef(
    code: 'CR',
    name: 'Crown right',
    caption: 'crown to the right, 12 at the top',
    hint: 'dial view',
    group: PositionGroup.vertical,
  ),
};

/// Default order of the six standard positions.
const List<String> defaultOrder = ['DD', 'DU', 'CD', 'CU', 'CL', 'CR'];

/// One row of the position sequence: a built-in or custom position, on or off.
class SeqEntry {
  const SeqEntry({required this.code, this.enabled = true, this.customName});

  final String code;
  final bool enabled;

  /// Set only for user-added positions (e.g. "45° dial up"). They are shown
  /// as a badge with their code instead of a drawing.
  final String? customName;

  PositionDef? get _builtIn => isCustom ? null : builtInPositions[code];
  bool get isCustom => customName != null;
  String get name => isCustom ? customName! : (_builtIn?.name ?? code);
  String get caption => _builtIn?.caption ?? 'custom position';
  String get hint => _builtIn?.hint ?? 'custom';
  PositionGroup get group => _builtIn?.group ?? PositionGroup.other;

  SeqEntry copyWith({bool? enabled}) => SeqEntry(
    code: code,
    enabled: enabled ?? this.enabled,
    customName: customName,
  );

  Map<String, dynamic> toJson() => {
    'code': code,
    'enabled': enabled,
    if (customName != null) 'name': customName,
  };

  /// Unknown keys (such as the old "tilt") are ignored.
  factory SeqEntry.fromJson(Map<String, dynamic> j) => SeqEntry(
    code: j['code'] as String,
    enabled: (j['enabled'] as bool?) ?? true,
    customName: j['name'] as String?,
  );
}

const List<SeqEntry> defaultSequence = [
  SeqEntry(code: 'DD'),
  SeqEntry(code: 'DU'),
  SeqEntry(code: 'CD'),
  SeqEntry(code: 'CU'),
  SeqEntry(code: 'CL'),
  SeqEntry(code: 'CR'),
];

/// Presets. Their contents are data, to be confirmed by the owner.
enum SeqPreset { standard6, cosc5, three, custom }

const Map<SeqPreset, List<String>> _presetCodes = {
  SeqPreset.standard6: ['DD', 'DU', 'CD', 'CU', 'CL', 'CR'],
  SeqPreset.cosc5: ['DD', 'DU', 'CD', 'CU', 'CL'],
  SeqPreset.three: ['DD', 'DU', 'CD'],
};

String presetLabel(SeqPreset p) => switch (p) {
  SeqPreset.standard6 => 'Standard 6',
  SeqPreset.cosc5 => 'COSC 5',
  SeqPreset.three => '3 positions',
  SeqPreset.custom => 'Custom',
};

/// The six built-in positions in default order, on or off as the preset says.
List<SeqEntry> sequenceForPreset(SeqPreset p) {
  final on = _presetCodes[p] ?? defaultOrder;
  return [
    for (final c in defaultOrder) SeqEntry(code: c, enabled: on.contains(c)),
  ];
}

bool _sameList(List<String> a, List<String> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

/// Which preset the enabled positions (in order) match, else [SeqPreset.custom].
SeqPreset detectPreset(List<SeqEntry> seq) {
  final on = [
    for (final e in seq)
      if (e.enabled) e.code,
  ];
  for (final p in const [
    SeqPreset.standard6,
    SeqPreset.cosc5,
    SeqPreset.three,
  ]) {
    if (_sameList(on, _presetCodes[p]!)) return p;
  }
  return SeqPreset.custom;
}

String encodeSequence(List<SeqEntry> seq) =>
    jsonEncode([for (final e in seq) e.toJson()]);

List<SeqEntry> decodeSequence(String? raw) {
  if (raw == null) return defaultSequence;
  try {
    final list = jsonDecode(raw) as List<dynamic>;
    final seq = [
      for (final e in list) SeqEntry.fromJson(e as Map<String, dynamic>),
    ];
    return seq.isEmpty ? defaultSequence : seq;
  } catch (_) {
    return defaultSequence;
  }
}
