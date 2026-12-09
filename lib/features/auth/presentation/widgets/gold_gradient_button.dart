import 'package:material_ui/material_ui.dart';
import 'package:trade_021/core/themes/app_colors.dart';
import 'package:trade_021/core/themes/app_typography.dart';

/// Full-width primary gold gradient call-to-action button.
class GoldGradientButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;
  final double height;

  const GoldGradientButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.height = 54,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            colors.buttonGradientStart,
            colors.buttonGradientMiddle,
            colors.buttonGradientEnd,
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: colors.accent.withValues(alpha: 0.24),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Material(
        color: AppColors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(14),
          child: SizedBox(
            width: double.infinity,
            height: height,
            child: Center(
              child: Text(
                label,
                style: context.textStyles.labelLarge,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
