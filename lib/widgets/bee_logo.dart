import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

/// The Busy Bee logo (green disc with the bee).
class BeeLogo extends StatelessWidget {
  const BeeLogo({super.key, this.size = 40});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SvgPicture.asset(
      'assets/logo/bee.svg',
      width: size,
      height: size,
      semanticsLabel: 'Busy Bee',
    );
  }
}
