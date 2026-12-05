import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/session_controller.dart';

/// Rebuilds a few times per second with the current time.
///
/// The timer only triggers a redraw. Every value on screen is worked out from
/// stored timestamps and the clock, so nothing is lost if ticks are late or
/// the app was in the background.
class TickBuilder extends ConsumerStatefulWidget {
  const TickBuilder({super.key, required this.builder});

  final Widget Function(BuildContext context, DateTime now) builder;

  @override
  ConsumerState<TickBuilder> createState() => _TickBuilderState();
}

class _TickBuilderState extends ConsumerState<TickBuilder> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(milliseconds: 200), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      widget.builder(context, ref.read(clockProvider).now());
}
