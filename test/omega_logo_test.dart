import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omega_app/core/widgets/omega_logo.dart';

void main() {
  testWidgets('mark and lockup SVG assets load and render', (tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: Column(children: [OmegaLogo(), OmegaLockup(size: 200)]),
    ));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.byType(SvgPicture), findsNWidgets(2));
    expect(tester.takeException(), isNull);
  });
}
