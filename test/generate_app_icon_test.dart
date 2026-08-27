// test/generate_app_icon_test.dart
//
// Utility that renders the KICOBA GeometricLogo into PNG files which are
// then used as the application launcher icon (via flutter_launcher_icons).
//
// Run it with:
//   flutter test test/generate_app_icon_test.dart --update-goldens
//
// It produces:
//   assets/icon/app_icon.png             -> full icon (white background)
//   assets/icon/app_icon_foreground.png  -> adaptive-icon foreground (transparent)
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:kicoba_mobile/widgets/geometric_logo.dart';

const Size _iconSize = Size(1024, 1024);

Future<void> _capture(
  WidgetTester tester, {
  required Color? background,
  required double logoScale,
  required String goldenPath,
}) async {
  tester.view.physicalSize = _iconSize;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  final Widget content = Center(
    child: FractionallySizedBox(
      widthFactor: logoScale,
      heightFactor: logoScale,
      child: const FittedBox(
        child: SizedBox(
          width: 32,
          height: 32,
          child: GeometricLogo(),
        ),
      ),
    ),
  );

  await tester.pumpWidget(
    background == null ? content : ColoredBox(color: background, child: content),
  );

  await expectLater(
    find.byType(background == null ? Center : ColoredBox),
    matchesGoldenFile(goldenPath),
  );
}

void main() {
  testWidgets('generates the full app icon (white background)',
      (WidgetTester tester) async {
    await _capture(
      tester,
      background: Colors.white,
      logoScale: 0.62,
      goldenPath: '../assets/icon/app_icon.png',
    );
  });

  testWidgets('generates the adaptive-icon foreground (transparent background)',
      (WidgetTester tester) async {
    await _capture(
      tester,
      background: null,
      logoScale: 0.55,
      goldenPath: '../assets/icon/app_icon_foreground.png',
    );
  });
}