import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/photo_service.dart';
import 'camera_screen.dart' show RotateChip;
import '../theme/tg_colors.dart';

/// A stored photo, loaded from the app storage.
class PhotoView extends ConsumerWidget {
  const PhotoView({
    super.key,
    required this.sessionId,
    required this.file,
    this.height = 260,
    this.compact = false,
    this.full = false,
  });

  final int sessionId;
  final String? file;
  final double height;

  /// A small thumbnail: no text, only an icon when there is no photo.
  final bool compact;

  /// Full size (no cropping of the decoded image).
  final bool full;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tg = context.tg;
    final name = file;
    final Widget child;
    if (name == null) {
      child = Center(
        child: compact
            ? Icon(Icons.no_photography_outlined, size: 22, color: tg.muted)
            : Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.no_photography_outlined, size: 40, color: tg.muted),
                  const SizedBox(height: 8),
                  Text('No photo', style: TextStyle(color: tg.muted)),
                ],
              ),
      );
    } else {
      child = FutureBuilder<File>(
        future: ref.read(photoStoreProvider).resolve(sessionId, name),
        builder: (context, snap) {
          final f = snap.data;
          if (f == null) {
            return const Center(child: CircularProgressIndicator());
          }
          return Image.file(
            f,
            key: ValueKey('photo-$name'),
            fit: compact ? BoxFit.cover : BoxFit.contain,
            cacheWidth: compact ? 200 : (full ? 2400 : 1400),
            errorBuilder: (_, _, _) => Center(
              child: compact
                  ? Icon(Icons.broken_image_outlined, size: 22, color: tg.muted)
                  : Text('Photo missing', style: TextStyle(color: tg.muted)),
            ),
          );
        },
      );
    }
    return Container(
      height: height,
      width: double.infinity,
      decoration: BoxDecoration(
        color: tg.card,
        borderRadius: BorderRadius.circular(compact ? 8 : 14),
      ),
      clipBehavior: Clip.antiAlias,
      child: child,
    );
  }
}

/// A photo that is still to be confirmed shows two Rotate buttons over it; a
/// final photo is shown as it is.
class RotatablePhoto extends ConsumerStatefulWidget {
  const RotatablePhoto({
    super.key,
    required this.sessionId,
    required this.file,
    required this.height,
    required this.onRotate,
  });

  final int sessionId;
  final String? file;
  final double height;

  /// Called with the quarter turns clockwise (1 right, 3 left).
  final Future<void> Function(int quarterTurns) onRotate;

  @override
  ConsumerState<RotatablePhoto> createState() => _RotatablePhotoState();
}

class _RotatablePhotoState extends ConsumerState<RotatablePhoto> {
  bool _busy = false;

  Future<void> _rotate(int turns) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await widget.onRotate(turns);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final pending = isPendingPhoto(widget.file);
    return Stack(
      children: [
        PhotoView(
          sessionId: widget.sessionId,
          file: widget.file,
          height: widget.height,
        ),
        if (pending) ...[
          Positioned(
            left: 8,
            bottom: 8,
            child: RotateChip(left: true, onTap: _busy ? null : () => _rotate(3)),
          ),
          Positioned(
            right: 8,
            bottom: 8,
            child: RotateChip(left: false, onTap: _busy ? null : () => _rotate(1)),
          ),
        ],
      ],
    );
  }
}
