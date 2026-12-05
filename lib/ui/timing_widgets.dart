import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../domain/timing_engine.dart';
import '../theme/tg_colors.dart';

/// Settle countdown: a ring that empties clockwise, time in the middle.
class CountdownRing extends StatelessWidget {
  const CountdownRing({
    super.key,
    required this.fraction,
    required this.label,
    required this.sublabel,
    this.size = 190,
  });

  /// 1 = full ring, 0 = empty.
  final double fraction;
  final String label;
  final String sublabel;
  final double size;

  @override
  Widget build(BuildContext context) {
    final tg = context.tg;
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _RingPainter(fraction.clamp(0.0, 1.0), tg.line, tg.accent),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 40,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(sublabel, style: TextStyle(fontSize: 14, color: tg.muted)),
            ],
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter(this.fraction, this.track, this.progress);

  final double fraction;
  final Color track;
  final Color progress;

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 16.0;
    final rect = (Offset.zero & size).deflate(stroke / 2);
    canvas.drawArc(
      rect,
      0,
      2 * math.pi,
      false,
      Paint()
        ..color = track
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke,
    );
    if (fraction > 0) {
      canvas.drawArc(
        rect,
        -math.pi / 2,
        2 * math.pi * fraction,
        false,
        Paint()
          ..color = progress
          ..style = PaintingStyle.stroke
          ..strokeWidth = stroke
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.fraction != fraction ||
      old.track != track ||
      old.progress != progress;
}

/// The measurement bar (screen 6): the Weishi display refreshes as markers,
/// the photo-OK band, the cue flag and the time so far.
///
/// Warm-up markers are grey, full-update markers green; passed ones are
/// filled, future ones outlined; the refresh that ends the window is dashed.
class MeasureBar extends StatelessWidget {
  const MeasureBar({super.key, required this.snapshot});

  final TimingSnapshot snapshot;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Measurement progress',
      child: CustomPaint(
        size: const Size(double.infinity, 96),
        painter: MeasureBarPainter(snapshot, context.tg),
      ),
    );
  }
}

class MeasureBarPainter extends CustomPainter {
  MeasureBarPainter(this.snap, this.tg);

  final TimingSnapshot snap;
  final TgColors tg;

  static const double _pad = 14;
  static const double _y = 44;
  static const double _r = 7;

  double _x(double t, double width) =>
      _pad + (t / snap.barScale).clamp(0.0, 1.0) * (width - 2 * _pad);

  void _label(
    Canvas canvas,
    String text,
    Offset center,
    Color color, {
    FontWeight weight = FontWeight.w400,
  }) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(color: color, fontSize: 11.5, fontWeight: weight),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, center - Offset(tp.width / 2, tp.height / 2));
  }

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;

    // Photo OK band.
    final x0 = _x(snap.windowStart, w);
    final x1 = _x(snap.windowEnd, w);
    canvas.drawRRect(
      RRect.fromLTRBR(x0, _y - 17, x1, _y + 17, const Radius.circular(10)),
      Paint()..color = tg.accent.withValues(alpha: 0.18),
    );
    _label(canvas, 'photo OK', Offset((x0 + x1) / 2, _y - 31), tg.accent);

    // Track and the time so far.
    final line = Paint()
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(_x(0, w), _y),
      Offset(_x(snap.barScale, w), _y),
      line..color = tg.line,
    );
    if (snap.elapsed > 0) {
      canvas.drawLine(
        Offset(_x(0, w), _y),
        Offset(_x(snap.elapsed, w), _y),
        line..color = tg.accent,
      );
    }

    // Cue flag.
    final cx = _x(snap.cueTime, w);
    canvas.drawLine(
      Offset(cx, _y - 21),
      Offset(cx, _y + 19),
      Paint()
        ..color = tg.warning
        ..strokeWidth = 2,
    );

    // Refresh markers.
    for (final m in snap.markers) {
      final c = Offset(_x(m.time, w), _y);
      final color = m.full ? tg.accent : tg.muted;
      if (m.isNextAfterLast) {
        final dash = Paint()
          ..color = tg.accent
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2;
        for (var i = 0; i < 8; i++) {
          canvas.drawArc(
            Rect.fromCircle(center: c, radius: _r),
            i * math.pi / 4,
            math.pi / 6,
            false,
            dash,
          );
        }
      } else if (m.passed) {
        canvas.drawCircle(c, _r, Paint()..color = color);
      } else {
        canvas.drawCircle(c, _r, Paint()..color = tg.surface);
        canvas.drawCircle(
          c,
          _r,
          Paint()
            ..color = color
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2,
        );
      }
      if (m.full) {
        _label(canvas, '${m.time.round()}', Offset(c.dx, _y + 22), tg.muted);
      }
    }

    // Cue label, on its own row below the time labels.
    _label(
      canvas,
      'cue ${snap.cueTime.round()} s',
      Offset(cx, _y + 40),
      tg.warning,
    );
  }

  @override
  bool shouldRepaint(MeasureBarPainter old) => true;
}
