import 'dart:ui';

import 'package:material_ui/material_ui.dart';
import 'package:trade_021/core/themes/app_colors.dart';
import 'package:trade_021/core/themes/app_typography.dart';

enum _NavTabKind { home, watchlist, market, portfolio, orders }

class _FloatingNavItemData {
  final String label;
  final _NavTabKind kind;

  const _FloatingNavItemData({
    required this.label,
    required this.kind,
  });
}

/// Floating pill bottom navigation bar matching the 021 Trade design,
/// with exact vector icons, generous icon-to-label spacing, and animated
/// golden ambient glow centered behind the active tab.
class FloatingNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const FloatingNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  static const double _pillHeight = 70;
  static const double _innerHorizontalPadding = 10;

  static const List<_FloatingNavItemData> _items = [
    _FloatingNavItemData(label: 'Home', kind: _NavTabKind.home),
    _FloatingNavItemData(label: 'Watchlist', kind: _NavTabKind.watchlist),
    _FloatingNavItemData(label: 'Market', kind: _NavTabKind.market),
    _FloatingNavItemData(label: 'Portfolio', kind: _NavTabKind.portfolio),
    _FloatingNavItemData(label: 'Orders', kind: _NavTabKind.orders),
  ];

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final count = _items.length;
    final safeIndex = currentIndex.clamp(0, count - 1);
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return Stack(
      alignment: Alignment.bottomCenter,
      children: [
        // Subtle lower-edge blur tucked below the pill midline with soft
        // rounded top corners so top-left/right edges blend naturally.
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          height: (_pillHeight * 0.54) + bottomInset + 12,
          child: IgnorePointer(
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(44),
              ),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 4.5, sigmaY: 4.5),
                child: const SizedBox.expand(),
              ),
            ),
          ),
        ),
        // Smooth vertical gradient scrim fading scrolling content into the bottom edge.
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          height: _pillHeight + bottomInset + 20,
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    colors.background.withValues(alpha: 0.0),
                    colors.background.withValues(
                      alpha: isDark ? 0.45 : 0.52,
                    ),
                    colors.background.withValues(
                      alpha: isDark ? 0.90 : 0.92,
                    ),
                  ],
                  stops: const [0.0, 0.52, 1.0],
                ),
              ),
            ),
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: Container(
              height: _pillHeight,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(_pillHeight / 2),
                boxShadow: [
                  BoxShadow(
                    color: isDark
                        ? AppColors.black.withValues(alpha: 0.42)
                        : AppColors.black.withValues(alpha: 0.07),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(_pillHeight / 2),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: _innerHorizontalPadding,
                    ),
                    decoration: BoxDecoration(
                      color: colors.navBarBackground.withValues(
                        alpha: isDark ? 0.78 : 0.84,
                      ),
                      borderRadius: BorderRadius.circular(_pillHeight / 2),
                      border: Border.all(
                        color: colors.navBarBorder,
                        width: 1.1,
                      ),
                    ),
                    child: Row(
                      children: List.generate(count, (index) {
                        final item = _items[index];
                        final isSelected = index == safeIndex;
                        final itemColor = isSelected
                            ? colors.navBarActiveItem
                            : colors.navBarInactiveItem;

                        return Expanded(
                          child: Material(
                            color: AppColors.transparent,
                            child: InkWell(
                              onTap: () => onTap(index),
                              borderRadius: BorderRadius.circular(32),
                              splashColor: colors.navBarActiveItem
                                  .withValues(alpha: 0.10),
                              highlightColor: AppColors.transparent,
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  _NavTabIcon(
                                    kind: item.kind,
                                    isSelected: isSelected,
                                    color: itemColor,
                                    gradientTop: colors.buttonGradientStart,
                                    gradientBottom: colors.buttonGradientEnd,
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    item.label,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTypography.navLabel.copyWith(
                                      color: itemColor,
                                      fontWeight: isSelected
                                          ? AppTypography.semiBold
                                          : AppTypography.medium,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      }),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _NavTabIcon extends StatelessWidget {
  final _NavTabKind kind;
  final bool isSelected;
  final Color color;
  final Color gradientTop;
  final Color gradientBottom;

  const _NavTabIcon({
    required this.kind,
    required this.isSelected,
    required this.color,
    required this.gradientTop,
    required this.gradientBottom,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 22,
      height: 22,
      child: CustomPaint(
        painter: _NavTabIconPainter(
          kind: kind,
          isSelected: isSelected,
          color: color,
          gradientTop: gradientTop,
          gradientBottom: gradientBottom,
        ),
      ),
    );
  }
}

class _NavTabIconPainter extends CustomPainter {
  final _NavTabKind kind;
  final bool isSelected;
  final Color color;
  final Color gradientTop;
  final Color gradientBottom;

  _NavTabIconPainter({
    required this.kind,
    required this.isSelected,
    required this.color,
    required this.gradientTop,
    required this.gradientBottom,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final fillPaint = Paint()..style = PaintingStyle.fill;
    if (isSelected) {
      fillPaint.shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [gradientTop, color, gradientBottom],
      ).createShader(rect);
    } else {
      fillPaint.color = color;
    }

    final strokePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.9
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    if (isSelected) {
      strokePaint.shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [gradientTop, color, gradientBottom],
      ).createShader(rect);
    } else {
      strokePaint.color = color;
    }

    final glowPaint = Paint()
      ..color = color.withValues(alpha: 0.42)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7);

    switch (kind) {
      case _NavTabKind.home:
        _paintHome(canvas, size, fillPaint, strokePaint, glowPaint);
      case _NavTabKind.watchlist:
        _paintWatchlist(canvas, size, fillPaint, strokePaint, glowPaint);
      case _NavTabKind.market:
        _paintMarket(canvas, size, fillPaint, glowPaint);
      case _NavTabKind.portfolio:
        _paintPortfolio(canvas, size, fillPaint, strokePaint, glowPaint);
      case _NavTabKind.orders:
        _paintOrders(canvas, size, fillPaint, strokePaint, glowPaint);
    }
  }

  void _paintHome(
    Canvas canvas,
    Size size,
    Paint fillPaint,
    Paint strokePaint,
    Paint glowPaint,
  ) {
    final w = size.width;
    final h = size.height;

    final housePath = Path()
      ..moveTo(w * 0.50, h * 0.12)
      ..lineTo(w * 0.14, h * 0.43)
      ..lineTo(w * 0.21, h * 0.43)
      ..lineTo(w * 0.21, h * 0.84)
      ..quadraticBezierTo(w * 0.21, h * 0.88, w * 0.26, h * 0.88)
      ..lineTo(w * 0.74, h * 0.88)
      ..quadraticBezierTo(w * 0.79, h * 0.88, w * 0.79, h * 0.84)
      ..lineTo(w * 0.79, h * 0.43)
      ..lineTo(w * 0.86, h * 0.43)
      ..close();

    final doorPath = Path()
      ..moveTo(w * 0.41, h * 0.88)
      ..lineTo(w * 0.41, h * 0.62)
      ..quadraticBezierTo(w * 0.41, h * 0.55, w * 0.50, h * 0.55)
      ..quadraticBezierTo(w * 0.59, h * 0.55, w * 0.59, h * 0.62)
      ..lineTo(w * 0.59, h * 0.88)
      ..close();

    if (isSelected) {
      final combined =
          Path.combine(PathOperation.difference, housePath, doorPath);
      canvas.drawPath(combined, glowPaint);
      canvas.drawPath(combined, fillPaint);
    } else {
      final outline = Path()
        ..moveTo(w * 0.14, h * 0.45)
        ..lineTo(w * 0.50, h * 0.14)
        ..lineTo(w * 0.86, h * 0.45)
        ..moveTo(w * 0.23, h * 0.41)
        ..lineTo(w * 0.23, h * 0.84)
        ..quadraticBezierTo(w * 0.23, h * 0.88, w * 0.27, h * 0.88)
        ..lineTo(w * 0.73, h * 0.88)
        ..quadraticBezierTo(w * 0.77, h * 0.88, w * 0.77, h * 0.84)
        ..lineTo(w * 0.77, h * 0.41);
      canvas.drawPath(outline, strokePaint);
      canvas.drawPath(
        Path()
          ..moveTo(w * 0.41, h * 0.88)
          ..lineTo(w * 0.41, h * 0.63)
          ..quadraticBezierTo(w * 0.41, h * 0.57, w * 0.50, h * 0.57)
          ..quadraticBezierTo(w * 0.59, h * 0.57, w * 0.59, h * 0.63)
          ..lineTo(w * 0.59, h * 0.88),
        strokePaint,
      );
    }
  }

  void _paintWatchlist(
    Canvas canvas,
    Size size,
    Paint fillPaint,
    Paint strokePaint,
    Paint glowPaint,
  ) {
    final w = size.width;
    final h = size.height;

    final path = Path()
      ..moveTo(w * 0.25, h * 0.16)
      ..quadraticBezierTo(w * 0.25, h * 0.12, w * 0.30, h * 0.12)
      ..lineTo(w * 0.70, h * 0.12)
      ..quadraticBezierTo(w * 0.75, h * 0.12, w * 0.75, h * 0.16)
      ..lineTo(w * 0.75, h * 0.86)
      ..lineTo(w * 0.50, h * 0.68)
      ..lineTo(w * 0.25, h * 0.86)
      ..close();

    if (isSelected) {
      canvas.drawPath(path, glowPaint);
      canvas.drawPath(path, fillPaint);
    } else {
      canvas.drawPath(path, strokePaint);
    }
  }

  void _paintMarket(
    Canvas canvas,
    Size size,
    Paint fillPaint,
    Paint glowPaint,
  ) {
    const factors = [0.36, 0.66, 0.96];
    final barWidth = size.width * 0.11;
    final gap = size.width * 0.17;
    final totalWidth = barWidth * 3 + gap * 2;
    final startX = (size.width - totalWidth) / 2;
    final bottom = size.height * 0.86;
    final maxHeight = size.height * 0.72;

    for (var i = 0; i < factors.length; i++) {
      final barHeight = maxHeight * factors[i];
      final left = startX + i * (barWidth + gap);
      final top = bottom - barHeight;
      final rRect = RRect.fromRectAndRadius(
        Rect.fromLTWH(left, top, barWidth, barHeight),
        Radius.circular(barWidth / 2),
      );
      if (isSelected) {
        canvas.drawRRect(rRect, glowPaint);
      }
      canvas.drawRRect(rRect, fillPaint);
    }
  }

  void _paintPortfolio(
    Canvas canvas,
    Size size,
    Paint fillPaint,
    Paint strokePaint,
    Paint glowPaint,
  ) {
    final w = size.width;
    final h = size.height;

    final bodyRect = RRect.fromRectAndRadius(
      Rect.fromLTRB(w * 0.14, h * 0.29, w * 0.86, h * 0.84),
      Radius.circular(w * 0.10),
    );
    final handlePath = Path()
      ..moveTo(w * 0.36, h * 0.29)
      ..lineTo(w * 0.36, h * 0.21)
      ..quadraticBezierTo(w * 0.36, h * 0.16, w * 0.42, h * 0.16)
      ..lineTo(w * 0.58, h * 0.16)
      ..quadraticBezierTo(w * 0.64, h * 0.16, w * 0.64, h * 0.21)
      ..lineTo(w * 0.64, h * 0.29);

    final claspPath = Path()
      ..moveTo(w * 0.42, h * 0.50)
      ..quadraticBezierTo(w * 0.50, h * 0.60, w * 0.58, h * 0.50);

    if (isSelected) {
      final bodyPath = Path()..addRRect(bodyRect);
      final handleGlow = Paint()
        ..color = glowPaint.color
        ..maskFilter = glowPaint.maskFilter
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2
        ..strokeCap = StrokeCap.round;

      canvas.drawPath(handlePath, handleGlow);
      canvas.drawPath(bodyPath, glowPaint);
      canvas.drawPath(handlePath, strokePaint);

      canvas.saveLayer(Offset.zero & size, Paint());
      canvas.drawPath(bodyPath, fillPaint);
      canvas.drawPath(
        claspPath,
        Paint()
          ..blendMode = BlendMode.clear
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.0
          ..strokeCap = StrokeCap.round,
      );
      canvas.restore();
    } else {
      canvas.drawRRect(bodyRect, strokePaint);
      canvas.drawPath(handlePath, strokePaint);
      canvas.drawPath(claspPath, strokePaint);
    }
  }

  void _paintOrders(
    Canvas canvas,
    Size size,
    Paint fillPaint,
    Paint strokePaint,
    Paint glowPaint,
  ) {
    final w = size.width;
    final h = size.height;

    final docRect = RRect.fromRectAndRadius(
      Rect.fromLTRB(w * 0.20, h * 0.14, w * 0.80, h * 0.86),
      Radius.circular(w * 0.10),
    );

    final line1 = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.34, h * 0.33, w * 0.32, h * 0.08),
      Radius.circular(h * 0.04),
    );
    final line2 = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.34, h * 0.47, w * 0.32, h * 0.08),
      Radius.circular(h * 0.04),
    );
    final line3 = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.34, h * 0.61, w * 0.22, h * 0.08),
      Radius.circular(h * 0.04),
    );

    if (isSelected) {
      final docPath = Path()..addRRect(docRect);
      final linesPath = Path()
        ..addRRect(line1)
        ..addRRect(line2)
        ..addRRect(line3);
      final combined =
          Path.combine(PathOperation.difference, docPath, linesPath);
      canvas.drawPath(combined, glowPaint);
      canvas.drawPath(combined, fillPaint);
    } else {
      canvas.drawRRect(docRect, strokePaint);
      canvas.drawRRect(line1, fillPaint);
      canvas.drawRRect(line2, fillPaint);
      canvas.drawRRect(line3, fillPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _NavTabIconPainter oldDelegate) {
    return oldDelegate.kind != kind ||
        oldDelegate.isSelected != isSelected ||
        oldDelegate.color != color ||
        oldDelegate.gradientTop != gradientTop ||
        oldDelegate.gradientBottom != gradientBottom;
  }
}
