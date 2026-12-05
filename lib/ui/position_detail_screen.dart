import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/database.dart';
import '../domain/export_format.dart';
import '../domain/positions.dart';
import '../theme/tg_colors.dart';
import 'common.dart';
import 'edit_blocks.dart';
import 'format.dart';
import 'photo_view.dart';
import 'summary_screen.dart';

/// One position of a finished session: measurements, comment, photo. The
/// measurements and the comment can be edited afterwards.
class PositionDetailScreen extends ConsumerWidget {
  const PositionDetailScreen({
    super.key,
    required this.sessionId,
    required this.positionIndex,
  });

  final int sessionId;
  final int positionIndex;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tg = context.tg;
    final bundle = ref.watch(bundleProvider(sessionId)).value;
    PositionRecord? p;
    if (bundle != null) {
      for (final r in bundle.positions) {
        if (r.positionIndex == positionIndex) p = r;
      }
    }
    if (bundle == null || p == null) {
      return Scaffold(
        appBar: const TgAppBar(title: 'Position'),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    final s = bundle.session;
    final rec = p;
    final seq = decodeSequence(s.positionsOrder);
    final name = positionIndex < seq.length
        ? seq[positionIndex].name
        : rec.positionCode;
    final m = minutesSinceWind(s, rec);
    final since = m == null
        ? ''
        : ' · ${fmtHms(Duration(milliseconds: (m * 60000).round()))} since wind';
    final db = ref.read(databaseProvider);

    return Scaffold(
      appBar: TgAppBar(title: name, subtitle: '${s.kind == 'recheck' ? '24 h reading · ' : ''}${rec.positionCode}$since'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        children: [
          MeasurementsBlock(
            key: ValueKey('meas-$sessionId-$positionIndex'),
            rate: rec.rateSd,
            amplitude: rec.amplitudeDeg,
            beatError: rec.beatErrorMs,
            onSave: (r, a, b) => updatePositionValues(
              db,
              sessionId,
              positionIndex,
              rateSd: r,
              amplitudeDeg: a,
              beatErrorMs: b,
            ),
          ),
          const SizedBox(height: 8),
          TextBlock(
            key: ValueKey('comment-$sessionId-$positionIndex'),
            label: 'Comment',
            menuTitle: 'Comment',
            menuOption: 'Edit comment',
            value: rec.note,
            empty: 'No comment',
            onSave: (t) => updatePositionNote(db, sessionId, positionIndex, t),
          ),
          const SizedBox(height: 8),
          if (rec.delayStatus != 'ok')
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                'Placed ${rec.delayStatus}'
                '${rec.placeDelayS == null ? '' : ' (${rec.placeDelayS!.round()} s)'}',
                style: TextStyle(color: tg.warning, fontSize: 13),
              ),
            ),
          InkWell(
            key: const ValueKey('detail-photo'),
            borderRadius: BorderRadius.circular(14),
            onTap: rec.photoFile == null
                ? null
                : () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => PhotoPage(
                        sessionId: sessionId,
                        file: rec.photoFile!,
                        title: '${positionIndex + 1} · ${rec.positionCode}',
                      ),
                    ),
                  ),
            child: PhotoView(
              sessionId: sessionId,
              file: rec.photoFile,
              height: MediaQuery.sizeOf(context).height * 0.34,
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              'Press and hold the measurements or the comment to edit · '
              'tap the photo to zoom',
              style: TextStyle(fontSize: 12, color: tg.muted),
            ),
          ),
        ],
      ),
    );
  }
}
