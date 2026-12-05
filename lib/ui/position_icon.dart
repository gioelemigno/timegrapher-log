import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../domain/positions.dart';
import '../theme/tg_colors.dart';

/// The icon of a sequence entry: the drawing for the six built-in positions,
/// a badge with the code for custom ones.
class EntryIcon extends StatelessWidget {
  const EntryIcon({super.key, required this.entry, this.size = 96});

  final SeqEntry entry;
  final double size;

  @override
  Widget build(BuildContext context) => entry.isCustom
      ? PositionBadge(code: entry.code, size: size)
      : PositionIcon(code: entry.code, size: size);
}

/// A rounded box with the position code, in the style of the label burned
/// into the photos.
class PositionBadge extends StatelessWidget {
  const PositionBadge({super.key, required this.code, this.size = 96});

  final String code;
  final double size;

  @override
  Widget build(BuildContext context) {
    final tg = context.tg;
    return Semantics(
      label: code,
      child: SizedBox(
        width: size,
        height: size,
        child: Center(
          child: Container(
            width: size * 0.82,
            height: size * 0.56,
            alignment: Alignment.center,
            padding: EdgeInsets.symmetric(horizontal: size * 0.06),
            decoration: BoxDecoration(
              color: tg.surface,
              border: Border.all(color: tg.ink, width: 2.5),
              borderRadius: BorderRadius.circular(size * 0.14),
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                code,
                style: TextStyle(
                  color: tg.ink,
                  fontSize: size * 0.3,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Position icon ported from `design/html/icons.js` (120 x 120 viewBox).
///
/// Colours come from the theme: ink for the case outline and hands, accent for
/// the crown, muted for the table line, card for the case fill.
class PositionIcon extends StatelessWidget {
  const PositionIcon({super.key, required this.code, this.size = 96});

  /// One of DD, DU, CD, CU, CL, CR.
  final String code;
  final double size;

  @override
  Widget build(BuildContext context) {
    final tg = context.tg;
    return Semantics(
      image: true,
      child: CustomPaint(
        size: Size.square(size),
        painter: PositionIconPainter(
          code: code,
          ink: tg.ink,
          accent: tg.accent,
          muted: tg.muted,
          card: tg.card,
        ),
      ),
    );
  }
}

class PositionIconPainter extends CustomPainter {
  PositionIconPainter({
    required this.code,
    required this.ink,
    required this.accent,
    required this.muted,
    required this.card,
  });

  final String code;
  final Color ink;
  final Color accent;
  final Color muted;
  final Color card;

  Paint _stroke(Color c, double w) => Paint()
    ..color = c
    ..style = PaintingStyle.stroke
    ..strokeWidth = w
    ..strokeCap = StrokeCap.round;

  Paint _fill(Color c) => Paint()
    ..color = c
    ..style = PaintingStyle.fill;

  void _line(Canvas c, double x1, double y1, double x2, double y2, Paint p) =>
      c.drawLine(Offset(x1, y1), Offset(x2, y2), p);

  void _rrect(
    Canvas c,
    double x,
    double y,
    double w,
    double h,
    double r, {
    Paint? fill,
    Paint? stroke,
  }) {
    final rr = RRect.fromRectAndRadius(
      Rect.fromLTWH(x, y, w, h),
      Radius.circular(r),
    );
    if (fill != null) c.drawRRect(rr, fill);
    if (stroke != null) c.drawRRect(rr, stroke);
  }

  void _ground(Canvas c, double y) =>
      _line(c, 10, y, 110, y, _stroke(muted, 2.5));

  /// Side profile lying flat: crown on the right, hands above (DU) or below (DD).
  void _horizontal(Canvas c, {required bool up}) {
    _ground(c, 106);
    c.save();
    final caseY = up ? 88.0 : 78.0;
    _rrect(
      c,
      28,
      caseY,
      60,
      18,
      4,
      fill: _fill(card),
      stroke: _stroke(ink, 2.5),
    );
    _rrect(c, 88, caseY + 6, 7, 8, 2, fill: _fill(accent));
    if (up) {
      _line(c, 58, 88, 58, 79, _stroke(ink, 2));
      _line(c, 64, 79, 44, 79, _stroke(ink, 3));
      _line(c, 54, 84, 84, 84, _stroke(ink, 2.2));
      c.drawCircle(const Offset(58, 79), 2.8, _fill(ink));
    } else {
      _line(c, 58, 96, 58, 103, _stroke(ink, 2));
      _line(c, 64, 103, 44, 103, _stroke(ink, 3));
      _line(c, 54, 99, 84, 99, _stroke(ink, 2.2));
      c.drawCircle(const Offset(58, 103), 2.8, _fill(ink));
    }
    c.restore();
  }

  /// Front view with a 12 marker; the dial is rotated per position.
  void _vertical(Canvas c) {
    const rotations = {'CR': 0, 'CD': 90, 'CL': 180, 'CU': 270};
    final rot = rotations[code] ?? 0;
    final cy = code == 'CD' ? 68.0 : 74.0;
    const cx = 60.0;
    const r = 32.0;
    _ground(c, 106);
    c.save();
    c.translate(cx, cy);
    c.rotate(rot * math.pi / 180);
    c.translate(-cx, -cy);
    c.drawCircle(Offset(cx, cy), r, _fill(card));
    c.drawCircle(Offset(cx, cy), r, _stroke(ink, 3));
    _rrect(c, cx + r, cy - 5, 8, 10, 2, fill: _fill(accent));
    final marker = Path()
      ..moveTo(cx, cy - r + 5)
      ..relativeLineTo(-4.5, 8)
      ..relativeLineTo(9, 0)
      ..close();
    c.drawPath(marker, _fill(ink));
    _line(c, cx, cy, cx - 12, cy - 13, _stroke(ink, 3));
    _line(c, cx, cy, cx + 6, cy - 18, _stroke(ink, 2.2));
    c.drawCircle(Offset(cx, cy), 2.5, _fill(ink));
    c.restore();
  }

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 120, size.height / 120);
    switch (code) {
      case 'DU':
        _horizontal(canvas, up: true);
      case 'DD':
        _horizontal(canvas, up: false);
      default:
        _vertical(canvas);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(PositionIconPainter old) =>
      old.code != code ||
      old.ink != ink ||
      old.accent != accent ||
      old.muted != muted ||
      old.card != card;
}
