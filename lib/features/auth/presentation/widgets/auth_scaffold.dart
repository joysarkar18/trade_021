import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trade_021/core/themes/app_colors.dart';
import 'golden_wave_background.dart';

/// Shared scaffold for auth screens that keeps the bottom golden waves fixed
/// to the viewport bottom while allowing form content to scroll above the keyboard.
class AuthScaffold extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;

  const AuthScaffold({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.symmetric(horizontal: 24),
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: colors.background,
        // Keep the background stack full-height so waves stay anchored at the bottom.
        resizeToAvoidBottomInset: false,
        body: Stack(
          children: [
            const Positioned.fill(
              child: GoldenWaveBackground(),
            ),
            SafeArea(
              child: Padding(
                padding: EdgeInsets.only(bottom: bottomInset),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    return SingleChildScrollView(
                      keyboardDismissBehavior:
                          ScrollViewKeyboardDismissBehavior.onDrag,
                      padding: padding,
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight: constraints.maxHeight,
                        ),
                        child: IntrinsicHeight(
                          child: child,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
