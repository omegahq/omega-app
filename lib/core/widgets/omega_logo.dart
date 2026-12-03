import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

const omegaMarkAsset = 'assets/brand/logo_mark_color.svg';
const omegaLockupAsset = 'assets/brand/logo_v_color.svg';

/// The Omega mark (brain in two hands). `size` is the height.
class OmegaLogo extends StatelessWidget {
  const OmegaLogo({super.key, this.size = 72});
  final double size;

  @override
  Widget build(BuildContext context) => SvgPicture.asset(
        omegaMarkAsset,
        height: size,
        semanticsLabel: 'Omega',
      );
}

/// The vertical lockup: mark, OMEGA wordmark and tagline. Use it where there
/// is room for the tagline (the tagline text is part of the artwork, in
/// English). `size` is the height.
class OmegaLockup extends StatelessWidget {
  const OmegaLockup({super.key, this.size = 220});
  final double size;

  @override
  Widget build(BuildContext context) => SvgPicture.asset(
        omegaLockupAsset,
        height: size,
        semanticsLabel: 'Omega',
      );
}
