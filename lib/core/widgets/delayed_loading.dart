import 'dart:async';

import 'package:flutter/widgets.dart';

/// Shows [child] only after [delay] has passed (docs/05 L4): loads that finish
/// in under 300 ms never flash a loading indicator.
class DelayedLoading extends StatefulWidget {
  const new({
    required this.child,
    this.delay = const Duration(milliseconds: 300),
    super.key,
  });

  final Widget child;
  final Duration delay;

  @override
  State<DelayedLoading> createState() => _DelayedLoadingState();
}

class _DelayedLoadingState extends State<DelayedLoading> {
  Timer? _timer;
  bool _visible = false;

  @override
  void initState() {
    super.initState();
    _timer = Timer(widget.delay, () {
      if (mounted) setState(() => _visible = true);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      _visible ? widget.child : const SizedBox.shrink();
}
