import '../data/database.dart';
import 'export_format.dart';
import 'positions.dart';

/// A photo of the Markdown export: where it is stored and its name in `media/`.
class MediaEntry {
  const MediaEntry(this.sessionId, this.file, this.name);

  final int sessionId;
  final String file;
  final String name;
}

/// The Markdown version of a session: one `summary.md` and the photos that it
/// links, to be saved as `<folder>/summary.md` and `<folder>/media/<name>`.
class MarkdownExport {
  const MarkdownExport({
    required this.folder,
    required this.markdown,
    required this.media,
  });

  final String folder;
  final String markdown;
  final List<MediaEntry> media;
}

String _two(int n) => n.toString().padLeft(2, '0');

String _hms(Duration d) {
  final s = d.inSeconds < 0 ? 0 : d.inSeconds;
  return '${_two(s ~/ 3600)}:${_two((s % 3600) ~/ 60)}:${_two(s % 60)}';
}

String _num(double v) => v == v.roundToDouble() ? '${v.toInt()}' : '$v';

String _date(DateTime t) {
  const m = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];
  final l = t.toLocal();
  return '${l.day} ${m[l.month - 1]} ${l.year}';
}

String _clock(DateTime t) {
  final l = t.toLocal();
  return '${_two(l.hour)}:${_two(l.minute)}:${_two(l.second)}';
}

/// Text for a table cell: no pipe, no line break.
String _cell(String s) =>
    s.trim().replaceAll('|', r'\|').replaceAll(RegExp(r'\r?\n'), '<br>');

/// The anchor that Markdown viewers give to a heading.
String _slug(String heading) => heading
    .toLowerCase()
    .replaceAll(RegExp(r'[^a-z0-9 \-]'), '')
    .trim()
    .replaceAll(' ', '-');

/// `2026-11-14_1450_ST3600`: the folder of a session.
String markdownFolderName(Session s) {
  final slug = s.watchName
      .trim()
      .replaceAll(RegExp(r'[^A-Za-z0-9]+'), '_')
      .replaceAll(RegExp(r'^_+|_+$'), '');
  final t = s.createdAt.toLocal();
  return '${t.year}-${_two(t.month)}-${_two(t.day)}_${_two(t.hour)}${_two(t.minute)}'
      '_${slug.isEmpty ? 'session' : slug}';
}

const _shortComment = 60;

MarkdownExport buildMarkdown(ExportBundle b) {
  final s = b.session;
  final w = b.watch;
  final media = <MediaEntry>[];
  final seq = decodeSequence(s.positionsOrder);

  /// Registers a photo and returns its path for the Markdown.
  String add(int sessionId, String file, String name) {
    media.add(MediaEntry(sessionId, file, name));
    return 'media/$name';
  }

  String codeAt(int i) =>
      i < seq.length ? seq[i].code : _fallbackCode(b, i);
  String nameAt(int i) {
    final prefix = _two(i + 1);
    return '${prefix}_${codeAt(i).replaceAll(RegExp(r'[^A-Za-z0-9]+'), '_')}';
  }

  String title(int i) => '${i + 1} ${codeAt(i)}';

  final out = StringBuffer();
  void table(List<(String, String)> rows) {
    final shown = [
      for (final r in rows)
        if (r.$2.trim().isNotEmpty) r,
    ];
    if (shown.isEmpty) return;
    out
      ..writeln('| | |')
      ..writeln('|---|---|');
    for (final r in shown) {
      out.writeln('| ${r.$1} | ${_cell(r.$2)} |');
    }
    out.writeln();
  }

  final watchName = (w?.name ?? s.watchName).trim();
  out
    ..writeln('# ${watchName.isEmpty ? 'Session' : watchName} · ${_date(s.createdAt)}')
    ..writeln();
  if (s.invalid) {
    out
      ..writeln(
        '> Marked invalid${s.invalidReason.isEmpty ? '' : ': ${s.invalidReason}'}',
      )
      ..writeln();
  }

  out
    ..writeln('## Watch')
    ..writeln();
  table([
    ('Name', watchName),
    ('Brand', w?.brand ?? ''),
    ('Serial', w?.serial ?? ''),
    ('Beat rate', w?.beatRateBph == null ? '' : '${w!.beatRateBph} bph'),
    ('Lift angle', w?.liftAngleDeg == null ? '' : '${_num(w!.liftAngleDeg!)}°'),
    ('Notes', w?.notes ?? ''),
  ]);
  if (w?.photoFile != null) {
    out
      ..writeln('![Watch](${add(-w!.id, w.photoFile!, 'watch.jpg')})')
      ..writeln();
  }

  out
    ..writeln('## Weishi settings')
    ..writeln();
  table([
    ('Test period', '${s.periodS} s'),
    ('Beat rate', s.beatRateBph == null ? 'Auto' : '${s.beatRateBph} bph'),
    (
      'Lift angle',
      s.liftAngleDeg == null ? '' : '${_num(s.liftAngleDeg!)}°',
    ),
    ('Full updates to wait', '${s.fullUpdatesN}'),
  ]);

  String restNote() => switch (s.restStatus) {
    'late' => ' (flagged late)',
    'invalid' => ' (too late)',
    _ => '',
  };

  out
    ..writeln('## Session')
    ..writeln();
  table([
    ('Date', '${_date(s.createdAt)}, ${_clock(s.createdAt).substring(0, 5)}'),
    ('Wound at', s.windAt == null ? '' : _clock(s.windAt!)),
    ('Rest after winding', '${s.restMin} min${restNote()}'),
    ('Settle after placing', '${s.settleS} s'),
    (
      'Temperature',
      s.temperatureC == null ? '' : '${_num(s.temperatureC!)} °C',
    ),
    ('Demagnetized', s.demagnetized ? 'Yes' : 'No'),
    ('Notes', s.notes),
  ]);
  if (s.diagnosis.trim().isNotEmpty) {
    out
      ..writeln('**Comment:** ${s.diagnosis.trim().replaceAll(RegExp(r'\r?\n'), '  \n')}')
      ..writeln();
  }
  if (s.mountPhotoFile != null) {
    out
      ..writeln('![Mounting](${add(s.id, s.mountPhotoFile!, '00_mounting.jpg')})')
      ..writeln();
  }

  String flags(Session owner, PositionRecord p) {
    final parts = <String>[
      if (p.delayStatus != 'ok') 'Placed ${p.delayStatus}',
      if (p.photoAt != null && p.photoInWindow == false)
        'Photo outside the window',
      if (p.note.trim().isNotEmpty)
        p.note.trim().length > _shortComment || p.note.contains('\n')
            ? '${p.note.trim().split('\n').first.substring(0, _min(p.note.trim().split('\n').first.length, _shortComment))}… (full text below)'
            : p.note.trim(),
    ];
    return parts.join('; ');
  }

  String readings(Session owner, List<PositionRecord> ps) {
    final t = StringBuffer()
      ..writeln(
        '| Position | Time since wind | Rate (s/day) | Amplitude (°) | '
        'Beat error (ms) | Comment |',
      )
      ..writeln('|---|---|---|---|---|---|');
    for (final p in ps) {
      final m = minutesSinceWind(owner, p);
      final time = m == null
          ? '–'
          : _hms(Duration(milliseconds: (m * 60000).round()));
      String v(double? x, {bool signed = false}) => x == null
          ? '–'
          : (signed && x > 0 ? '+${_num(x)}' : _num(x)).replaceFirst('-', '−');
      t.writeln(
        '| [${_cell(p.positionCode)}](#${_slug(title(p.positionIndex))}) | $time | '
        '${v(p.rateSd, signed: true)} | ${v(p.amplitudeDeg)} | '
        '${v(p.beatErrorMs)} | ${_cell(flags(owner, p))} |',
      );
    }
    return t.toString();
  }

  out
    ..writeln('## Readings')
    ..writeln()
    ..writeln('Times are counted from the winding.')
    ..writeln();
  if (b.positions.isEmpty) {
    out
      ..writeln('No position was recorded.')
      ..writeln();
  } else {
    out
      ..write(readings(s, b.positions))
      ..writeln();
  }

  final re = b.recheck;
  if (re != null && b.recheckPositions.isNotEmpty) {
    out
      ..writeln('### 24 h reading')
      ..writeln();
    final late = re.restStatus == 'late'
        ? ' It was flagged as late.'
        : '';
    if (s.windAt != null) {
      final since = re.createdAt.difference(s.windAt!);
      final h = since.inMinutes ~/ 60;
      out
        ..writeln('Started $h h ${_two(since.inMinutes % 60)} min after the wind.$late')
        ..writeln();
    }
    out
      ..write(readings(re, b.recheckPositions))
      ..writeln();
  }

  // Photos, position by position.
  final photoLines = StringBuffer();
  final indexes = <int>{
    for (final p in b.positions)
      if (p.photoFile != null) p.positionIndex,
    for (final p in b.recheckPositions)
      if (p.photoFile != null) p.positionIndex,
    for (final e in [...b.extras, ...b.recheckExtras])
      if (e.positionIndex != null) e.positionIndex!,
    for (final p in [...b.positions, ...b.recheckPositions])
      if (p.note.trim().length > _shortComment || p.note.contains('\n'))
        p.positionIndex,
  }.toList()..sort();

  PositionRecord? at(List<PositionRecord> ps, int i) {
    for (final p in ps) {
      if (p.positionIndex == i) return p;
    }
    return null;
  }

  for (final i in indexes) {
    photoLines
      ..writeln('### ${title(i)}')
      ..writeln();
    void reading(String label, Session owner, List<PositionRecord> ps,
        List<ExtraPhoto> extras, String suffix) {
      final p = at(ps, i);
      final m = p == null ? null : minutesSinceWind(owner, p);
      final time = m == null
          ? ''
          : ' · ${_hms(Duration(milliseconds: (m * 60000).round()))}';
      final mine = [
        for (final e in extras)
          if (e.positionIndex == i) e,
      ];
      final hasText = p != null &&
          (p.note.trim().length > _shortComment || p.note.contains('\n'));
      if ((p?.photoFile == null) && mine.isEmpty && !hasText) return;
      photoLines
        ..writeln('$label$time')
        ..writeln();
      if (hasText) {
        photoLines
          ..writeln('Comment: ${p.note.trim().replaceAll(RegExp(r'\r?\n'), '  \n')}')
          ..writeln();
      }
      if (p?.photoFile != null) {
        photoLines
          ..writeln(
            '![${codeAt(i)} $label](${add(owner.id, p!.photoFile!, '${nameAt(i)}$suffix.jpg')})',
          )
          ..writeln();
      }
      var remount = 0, extra = 0;
      for (final e in mine) {
        final isRemount = e.kind == 'remount';
        final n = isRemount ? ++remount : ++extra;
        final kind = isRemount ? 'remount' : 'extra';
        final name = '${nameAt(i)}$suffix'
            '_$kind${(isRemount ? remount : extra) > 1 || mine.where((x) => x.kind == e.kind).length > 1 ? '$n' : ''}.jpg';
        final tt = owner.windAt == null
            ? ''
            : ' · ${_hms(e.takenAt.difference(owner.windAt!))}';
        photoLines
          ..writeln('${isRemount ? 'Remounted' : 'Extra photo'}$tt')
          ..writeln()
          ..writeln('![${codeAt(i)} $kind](${add(owner.id, e.file, name)})')
          ..writeln();
      }
    }

    reading('Initial', s, b.positions, b.extras, '');
    if (re != null) {
      reading('24 h', re, b.recheckPositions, b.recheckExtras, '_24h');
    }
  }
  if (photoLines.isNotEmpty) {
    out
      ..writeln('## Photos')
      ..writeln()
      ..write(photoLines);
  }

  return MarkdownExport(
    folder: markdownFolderName(s),
    markdown: '${out.toString().trimRight()}\n',
    media: media,
  );
}

int _min(int a, int b) => a < b ? a : b;

String _fallbackCode(ExportBundle b, int i) {
  for (final p in [...b.positions, ...b.recheckPositions]) {
    if (p.positionIndex == i) return p.positionCode;
  }
  return '${i + 1}';
}
