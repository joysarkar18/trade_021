import 'package:material_ui/material_ui.dart';
import 'package:trade_021/generated/assets.dart';

/// App logo widget for 021 Trade auth screens.
class BrandLogo extends StatelessWidget {
  final double size;

  const BrandLogo({
    super.key,
    this.size = 76,
  });

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      Assets.imagesAppLogo,
      width: size,
      height: size,
      fit: BoxFit.contain,
    );
  }
}
