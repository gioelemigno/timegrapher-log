import 'dart:async';
import 'dart:typed_data';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/session_controller.dart';
import '../services/orientation_service.dart';
import '../services/photo_service.dart';
import '../theme/tg_colors.dart';
import 'format.dart';
import 'tick_builder.dart';

/// What the camera page is for.
class CameraRequest {
  const CameraRequest({required this.title, this.subtitle, this.flow});

  final String title;
  final String? subtitle;

  /// Set for the photo of a position: the page then shows whether the
  /// Weishi display is valid right now ("photo OK").
  final SessionFlow? flow;
}

typedef CameraPageBuilder = Widget Function(CameraRequest request);

/// The page that takes the picture. Tests replace it with a fake one.
final cameraPageBuilderProvider = Provider<CameraPageBuilder>(
  (ref) =>
      (request) => CameraScreen(request: request),
);

/// Opens the camera page. Returns the picture, or null when the user closed
/// the page without taking one.
Future<CapturedPhoto?> openCamera(
  BuildContext context,
  WidgetRef ref,
  CameraRequest request,
) {
  final builder = ref.read(cameraPageBuilderProvider);
  return Navigator.of(context).push<CapturedPhoto>(
    MaterialPageRoute<CapturedPhoto>(
      fullscreenDialog: true,
      builder: (_) => builder(request),
    ),
  );
}

/// Takes a picture and lets the person check it (rotate, retake) before it is
/// used. Returns the confirmed upright picture, or null if they gave up.
/// Used for the pictures that have no screen of their own to confirm in.
Future<CapturedPhoto?> captureConfirmed(
  BuildContext context,
  WidgetRef ref,
  CameraRequest request,
) async {
  while (true) {
    final shot = await openCamera(context, ref, request);
    if (shot?.jpeg == null || !context.mounted) return null;
    final result = await Navigator.of(context).push<Object>(
      MaterialPageRoute<Object>(
        fullscreenDialog: true,
        builder: (_) => PhotoConfirmPage(title: request.title, jpeg: shot!.jpeg!),
      ),
    );
    if (result is Uint8List) {
      return CapturedPhoto(shutterAt: shot!.shutterAt, jpeg: result);
    }
    if (result != 'retake' || !context.mounted) return null;
  }
}

/// The picture just taken, upright and without label, with Rotate buttons.
/// Pops the (possibly rotated) JPEG, or `'retake'`.
class PhotoConfirmPage extends StatefulWidget {
  const PhotoConfirmPage({super.key, required this.title, required this.jpeg});

  final String title;
  final Uint8List jpeg;

  @override
  State<PhotoConfirmPage> createState() => _PhotoConfirmPageState();
}

class _PhotoConfirmPageState extends State<PhotoConfirmPage> {
  late Uint8List _jpeg = widget.jpeg;
  bool _busy = false;

  Future<void> _rotate(int turns) async {
    setState(() => _busy = true);
    try {
      final r = await rotateJpeg(_jpeg, turns);
      if (mounted) setState(() => _jpeg = r);
    } catch (_) {
      // Leave the picture as it was.
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tg = context.tg;
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: Column(
        children: [
          Expanded(
            child: Stack(
              children: [
                Positioned.fill(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Image.memory(
                      _jpeg,
                      key: ValueKey(_jpeg.hashCode),
                      fit: BoxFit.contain,
                      gaplessPlayback: true,
                    ),
                  ),
                ),
                Positioned(
                  left: 24,
                  bottom: 12,
                  child: RotateChip(
                    left: true,
                    onTap: _busy ? null : () => _rotate(3),
                  ),
                ),
                Positioned(
                  right: 24,
                  bottom: 12,
                  child: RotateChip(
                    left: false,
                    onTap: _busy ? null : () => _rotate(1),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
            child: Text(
              'Upright? The position code and time are added when you use it.',
              style: TextStyle(fontSize: 12.5, color: tg.muted),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(context).pop('retake'),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 56),
                      ),
                      child: const Text('Retake'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton(
                      key: const ValueKey('use-photo'),
                      onPressed: _busy
                          ? null
                          : () => Navigator.of(context).pop(_jpeg),
                      child: const Text('Use photo'),
                    ),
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

/// "Rotate" button drawn over a photo: turns it a quarter turn.
class RotateChip extends StatelessWidget {
  const RotateChip({super.key, required this.left, required this.onTap});

  final bool left;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: left ? 'Rotate left' : 'Rotate right',
    child: Material(
      color: Colors.black.withValues(alpha: 0.62),
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        key: ValueKey(left ? 'rotate-left' : 'rotate-right'),
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (left)
                const Icon(Icons.rotate_left, color: Colors.white, size: 20),
              if (left) const SizedBox(width: 6),
              const Text(
                'Rotate',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (!left) const SizedBox(width: 6),
              if (!left)
                const Icon(Icons.rotate_right, color: Colors.white, size: 20),
            ],
          ),
        ),
      ),
    ),
  );
}

/// Shows a spinner over the screen while [job] runs (saving a photo with its
/// label takes a moment), so nothing else can be tapped meanwhile.
Future<void> runWithSpinner(
  BuildContext context,
  Future<void> Function() job,
) async {
  final nav = Navigator.of(context, rootNavigator: true);
  unawaited(
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      useRootNavigator: true,
      builder: (_) => const PopScope(
        canPop: false,
        child: Center(child: CircularProgressIndicator()),
      ),
    ),
  );
  try {
    await job();
  } finally {
    nav.pop();
  }
}

class CameraScreen extends ConsumerStatefulWidget {
  const CameraScreen({super.key, required this.request});

  final CameraRequest request;

  @override
  ConsumerState<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends ConsumerState<CameraScreen>
    with WidgetsBindingObserver {
  final _orientation = OrientationTracker();
  CameraController? _controller;
  String? _error;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _orientation.start();
    unawaited(_start());
  }

  @override
  void dispose() {
    _orientation.stop();
    WidgetsBinding.instance.removeObserver(this);
    unawaited(_controller?.dispose());
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused) {
      final c = _controller;
      _controller = null;
      if (c != null) unawaited(c.dispose());
      if (mounted) setState(() {});
    } else if (state == AppLifecycleState.resumed &&
        _controller == null &&
        _error == null) {
      unawaited(_start());
    }
  }

  Future<void> _start() async {
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        if (mounted) setState(() => _error = 'This phone has no camera.');
        return;
      }
      final cam = cameras.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.back,
        orElse: () => cameras.first,
      );
      final c = CameraController(
        cam,
        ResolutionPreset.ultraHigh,
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup.jpeg,
      );
      await c.initialize();
      try {
        await c.setFlashMode(FlashMode.off);
      } catch (_) {}
      if (!mounted) {
        await c.dispose();
        return;
      }
      setState(() {
        _controller = c;
        _error = null;
      });
    } on CameraException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.code.contains('AccessDenied')
            ? 'The camera is not allowed. Turn it on for this app in the '
                  'phone settings.'
            : 'The camera could not be opened (${e.description ?? e.code}).';
      });
    } catch (e) {
      if (mounted) setState(() => _error = 'The camera could not be opened.');
    }
  }

  Future<void> _shoot() async {
    final c = _controller;
    if (c == null || _busy || !c.value.isInitialized) return;
    setState(() => _busy = true);
    // The moment of the shutter is the time of the photo.
    final at = ref.read(clockProvider).now();
    // How the phone is held at this very moment.
    final turns = _orientation.quarterTurns;
    try {
      final file = await c.takePicture();
      var bytes = await file.readAsBytes();
      try {
        bytes = await uprightPhoto(bytes, displayTurns: turns);
      } catch (_) {
        // Keep the camera file as it is rather than losing the picture; the
        // Rotate buttons can still fix it.
      }
      if (!mounted) return;
      Navigator.of(context).pop(CapturedPhoto(shutterAt: at, jpeg: bytes));
    } catch (e) {
      if (!mounted) return;
      setState(() => _busy = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          persist: false,
          content: Text('The photo could not be taken. Try again.'),
        ),
      );
    }
  }

  void _focus(TapDownDetails d, BoxConstraints box) {
    final c = _controller;
    if (c == null || !c.value.isInitialized) return;
    final p = Offset(
      d.localPosition.dx / box.maxWidth,
      d.localPosition.dy / box.maxHeight,
    );
    unawaited(c.setFocusPoint(p).catchError((_) {}));
    unawaited(c.setExposurePoint(p).catchError((_) {}));
  }

  Widget _timing(BuildContext context, SessionFlow flow) {
    final tg = context.tg;
    return TickBuilder(
      builder: (context, now) {
        final reset = flow.resetAt;
        if (reset == null) return const SizedBox.shrink();
        final snap = flow.engine.atTime(reset, now);
        final String text;
        final Color color;
        if (snap.inWindow) {
          text = 'Photo OK · valid for ${snap.secondsToWindowEnd.ceil()} s';
          color = tg.accent;
        } else if (snap.windowPassed) {
          text = 'The display has updated. Retake after a reset.';
          color = tg.warning;
        } else {
          text =
              'Not yet: valid in '
              '${(snap.windowStart - snap.elapsed).ceil()} s';
          color = tg.warning;
        }
        return Container(
          key: const ValueKey('camera-timing'),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.65),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: color),
          ),
          child: Text(
            '${fmtMmSs(Duration(seconds: snap.elapsed.floor()))} · $text',
            style: TextStyle(
              color: color,
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = _controller;
    final flow = widget.request.flow;
    final tg = context.tg;
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Stack(
          children: [
            Positioned.fill(
              child: c != null && c.value.isInitialized
                  ? LayoutBuilder(
                      builder: (context, box) => GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTapDown: (d) => _focus(d, box),
                        child: Center(child: CameraPreview(c)),
                      ),
                    )
                  : Center(
                      child: _error == null
                          ? const CircularProgressIndicator()
                          : Padding(
                              padding: const EdgeInsets.all(32),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.no_photography_outlined,
                                    size: 56,
                                    color: Colors.white70,
                                  ),
                                  const SizedBox(height: 16),
                                  Text(
                                    _error!,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 16,
                                    ),
                                  ),
                                  if (flow != null) ...[
                                    const SizedBox(height: 24),
                                    FilledButton(
                                      onPressed: () => Navigator.of(context).pop(
                                        CapturedPhoto(
                                          shutterAt: ref
                                              .read(clockProvider)
                                              .now(),
                                        ),
                                      ),
                                      child: const Text(
                                        'Continue without a photo',
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                    ),
            ),
            Positioned(
              top: 8,
              left: 12,
              right: 12,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  IconButton(
                    tooltip: 'Close the camera',
                    iconSize: 28,
                    style: IconButton.styleFrom(
                      minimumSize: const Size(48, 48),
                      backgroundColor: Colors.black54,
                      foregroundColor: Colors.white,
                    ),
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.black54,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            widget.request.subtitle == null
                                ? widget.request.title
                                : '${widget.request.title} · '
                                      '${widget.request.subtitle}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        if (flow != null) ...[
                          const SizedBox(height: 8),
                          _timing(context, flow),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              bottom: 24,
              left: 0,
              right: 0,
              child: Center(
                child: Semantics(
                  button: true,
                  label: 'Take the photo',
                  child: GestureDetector(
                    key: const ValueKey('shutter'),
                    onTap: _shoot,
                    child: Container(
                      width: 84,
                      height: 84,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 5),
                      ),
                      padding: const EdgeInsets.all(6),
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: _busy || c == null ? Colors.white38 : tg.accent,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
