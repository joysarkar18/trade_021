import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trade_021/core/themes/app_colors.dart';
import 'package:trade_021/core/themes/app_theme.dart';
import 'package:trade_021/shared/widgets/price_flash_container.dart';

void main() {
  testWidgets(
    'PriceFlashContainer flashes green on price up, red on price down, then clears',
    (tester) async {
      Widget buildAtPrice(int pricePaise) {
        return MaterialApp(
          theme: AppTheme.darkTheme,
          home: Scaffold(
            body: PriceFlashContainer(
              pricePaise: pricePaise,
              child: Text('$pricePaise'),
            ),
          ),
        );
      }

      await tester.pumpWidget(buildAtPrice(10000));
      BoxDecoration currentDecoration() {
        final container = tester.widget<AnimatedContainer>(
          find.byType(AnimatedContainer),
        );
        return container.decoration! as BoxDecoration;
      }

      expect(currentDecoration().color, AppColors.transparent);

      // Price moves UP -> flashes positive green.
      await tester.pumpWidget(buildAtPrice(10500));
      await tester.pump();
      expect(
        currentDecoration().color,
        AppColors.dark.positive.withValues(alpha: 0.16),
      );

      // After 250ms, flash clears back to transparent.
      await tester.pump(const Duration(milliseconds: 250));
      await tester.pump(const Duration(milliseconds: 200));
      expect(currentDecoration().color, AppColors.transparent);

      // Price moves DOWN -> flashes negative red.
      await tester.pumpWidget(buildAtPrice(9800));
      await tester.pump();
      expect(
        currentDecoration().color,
        AppColors.dark.negative.withValues(alpha: 0.16),
      );

      // Clears cleanly after flash duration.
      await tester.pump(const Duration(milliseconds: 250));
      await tester.pump(const Duration(milliseconds: 200));
      expect(currentDecoration().color, AppColors.transparent);
    },
  );
}
