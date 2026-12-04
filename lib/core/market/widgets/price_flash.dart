import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../utils/money.dart';

/// Briefly tints its background green (price up) or red (price down)
/// whenever [price] changes, then fades out.
///
/// Only this widget's own subtree repaints during the animation.
class PriceFlash extends StatefulWidget {
  final Money price;
  final Widget child;
  final BorderRadius borderRadius;
  final EdgeInsetsGeometry padding;

  const PriceFlash({
    super.key,
    required this.price,
    required this.child,
    this.borderRadius = const BorderRadius.all(Radius.circular(6)),
    this.padding = const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
  });

  @override
  State<PriceFlash> createState() => _PriceFlashState();
}

class _PriceFlashState extends State<PriceFlash> with SingleTickerProviderStateMixin {
  static const Duration _duration = Duration(milliseconds: 600);
  static const double _peakAlpha = 0.30;

  late final AnimationController _controller;
  Color _flashColor = Colors.transparent;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: _duration, value: 1);
  }

  @override
  void didUpdateWidget(covariant PriceFlash oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.price != oldWidget.price) {
      _flashColor = widget.price > oldWidget.price ? AppColors.positive : AppColors.negative;
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      child: widget.child,
      builder: (context, child) {
        final double alpha = (1 - _controller.value) * _peakAlpha;
        return DecoratedBox(
          decoration: BoxDecoration(
            color: _flashColor.withValues(alpha: alpha),
            borderRadius: widget.borderRadius,
          ),
          child: Padding(padding: widget.padding, child: child),
        );
      },
    );
  }
}
