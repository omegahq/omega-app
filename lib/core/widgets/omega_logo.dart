import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/flutter_svg.dart';

const _logoSvg = '''
<svg viewBox="0 0 200 200" xmlns="http://www.w3.org/2000/svg">
  <defs>
    <linearGradient id="g" x1="0%" y1="0%" x2="100%" y2="100%">
      <stop offset="0%" stop-color="#0E9487"/><stop offset="55%" stop-color="#2EC4B6"/><stop offset="100%" stop-color="#3B82F6"/>
    </linearGradient>
    <linearGradient id="s" x1="0%" y1="0%" x2="0%" y2="100%">
      <stop offset="0%" stop-color="#2EC4B6"/><stop offset="100%" stop-color="#076B5F"/>
    </linearGradient>
  </defs>
  <path d="M 60 142 C 44 122 36 98 44 74 C 54 44 76 28 100 28 C 124 28 146 44 156 74 C 164 98 156 122 140 142" fill="none" stroke="url(#g)" stroke-width="22" stroke-linecap="round" stroke-linejoin="round"/>
  <path d="M 60 142 Q 52 150 42 152" fill="none" stroke="url(#g)" stroke-width="22" stroke-linecap="round"/>
  <path d="M 140 142 Q 148 150 158 152" fill="none" stroke="url(#g)" stroke-width="22" stroke-linecap="round"/>
  <path d="M 100 78 L 100 118" stroke="url(#s)" stroke-width="5" stroke-linecap="round"/>
  <path d="M 100 108 Q 84 104 76 86 Q 92 84 100 100 Z" fill="url(#s)"/>
  <path d="M 100 100 Q 116 96 124 78 Q 108 76 100 92 Z" fill="url(#s)"/>
</svg>
''';

/// The Omega mark with sprout (from signup.html `.logo-mini`).
class OmegaLogo extends StatelessWidget {
  const OmegaLogo({super.key, this.size = 62});
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(color: Color(0x330E9487), blurRadius: 14, spreadRadius: 1),
        ],
      ),
      child: SvgPicture.string(_logoSvg),
    );
  }
}
