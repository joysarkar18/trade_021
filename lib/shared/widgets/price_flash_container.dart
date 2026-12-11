import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:trade_021/core/themes/app_colors.dart';

/// Wraps a live price readout and flashes a brief green (up) or red (down)
/// tint whenever [pricePaise] changes, without rebuilding sibling widgets.
class PriceFlashContainer extends StatefulWidget {
  final int pricePaise;
  final Widget child;
  final EdgeInsetsGeometry padding;

  const PriceFlashContainer({
    super.key,
    required this.pricePaise,
    required this.child,
    this.padding = const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
  });

  @override
  State<PriceFlashContainer> createState() => _PriceFlashContainerState();
}

class _PriceFlashContainerState extends State<PriceFlashContainer> {
  bool? _lastMovedUp;
  Timer? _clearTimer;

  @override
  void didUpdateWidget(covariant PriceFlashContainer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.pricePaise != oldWidget.pricePaise) {
      _lastMovedUp = widget.pricePaise > oldWidget.pricePaise;
      _clearTimer?.cancel();
      _clearTimer = Timer(const Duration(milliseconds: 220), () {
        if (mounted) {
          setState(() => _lastMovedUp = null);
        }
      });
    }
  }

  @override
  void dispose() {
    _clearTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final tint = switch (_lastMovedUp) {
      true => colors.positive.withValues(alpha: 0.16),
      false => colors.negative.withValues(alpha: 0.16),
      null => AppColors.transparent,
    };

    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOut,
      padding: widget.padding,
      decoration: BoxDecoration(
        color: tint,
        borderRadius: BorderRadius.circular(6),
      ),
      child: widget.child,
    );
  }
}
