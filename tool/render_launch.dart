import 'dart:io';
import 'dart:ui' as ui;

import 'package:car_coop_app/core/theme/app_theme.dart';
import 'package:car_coop_app/presentation/widgets/paper_splash.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Run with flutter test tool/render_launch.dart after changing the illustration.
void main() {
  testWidgets('render Android launch resources and verify the icon mask', (tester) async {
    await (FontLoader(
      'Fraunces',
    )..addFont(rootBundle.load('assets/fonts/Fraunces-900.ttf'))).load();
    Future<ui.Image> render(Widget child, double ratio) async {
      final key = GlobalKey();
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          home: Center(
            child: RepaintBoundary(key: key, child: child),
          ),
        ),
      );
      await tester.runAsync(() async {
        for (final image in tester.widgetList<Image>(find.byType(Image))) {
          await precacheImage(image.image, key.currentContext!);
        }
      });
      await tester.pumpAndSettle();
      final boundary = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      return (await tester.runAsync(() => boundary.toImage(pixelRatio: ratio)))!;
    }

    Future<void> save(ui.Image image, String file) async {
      await tester.runAsync(() async {
        final data = await image.toByteData(format: ui.ImageByteFormat.png);
        File(file).writeAsBytesSync(data!.buffer.asUint8List());
      });
      image.dispose();
    }

    const res = 'android/app/src/main/res/drawable-xxxhdpi';
    for (final launch in LaunchArt.values) {
      final image = await render(
        SizedBox.square(
          dimension: 288,
          child: PaperSplash(launch: launch, progress: 0, transparent: true),
        ),
        4,
      );
      final pixels = (await tester.runAsync(() => image.toByteData()))!.buffer.asUint8List();
      var count = 0;
      var outside = 0;
      for (var i = 3; i < pixels.length; i += 4) {
        if (pixels[i] == 0) continue;
        count++;
        final x = (i ~/ 4) % image.width - image.width ~/ 2;
        final y = (i ~/ 4) ~/ image.width - image.height ~/ 2;
        if (x * x + y * y > 384 * 384) outside++;
      }
      expect(count, greaterThan(100000));
      if (launch == LaunchArt.postcard) expect(outside, 0);
      await save(
        image,
        '$res/${launch == LaunchArt.postcard ? "launch_postcard" : "launch_full"}.png',
      );
    }

    final preview = await render(
      SizedBox(
        width: 780,
        height: 470,
        child: Row(
          children: [
            for (final progress in [0.0, .5, 1.0])
              Expanded(
                child: PaperSplash(launch: LaunchArt.postcard, progress: progress),
              ),
          ],
        ),
      ),
      1.5,
    );
    await save(preview, 'docs/launch-transition.png');
  });
}
