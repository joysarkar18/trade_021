import 'package:material_ui/material_ui.dart';
import 'package:trade_021/core/themes/app_colors.dart';
import 'package:trade_021/core/themes/app_typography.dart';
import 'package:trade_021/features/auth/presentation/widgets/gold_gradient_button.dart';

/// Empty state displayed when no trades have been executed yet.
class OrdersEmptyState extends StatelessWidget {
  final VoidCallback onExploreTap;

  const OrdersEmptyState({
    super.key,
    required this.onExploreTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 68,
              height: 68,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: colors.accent.withValues(alpha: 0.12),
                border: Border.all(
                  color: colors.accent.withValues(alpha: 0.45),
                ),
              ),
              child: Icon(
                Icons.receipt_long_rounded,
                size: 32,
                color: colors.accentText,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'No orders yet',
              style: context.textStyles.headlineMedium?.copyWith(fontSize: 18),
            ),
            const SizedBox(height: 6),
            Text(
              'Executed buy and sell orders will appear here.',
              textAlign: TextAlign.center,
              style: AppTypography.bodyMedium.copyWith(
                color: colors.textSecondary,
                fontSize: 13.5,
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: 190,
              child: GoldGradientButton(
                label: 'Explore stocks',
                height: 46,
                onPressed: onExploreTap,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
