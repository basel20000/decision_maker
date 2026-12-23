import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'load_fonts.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:decision_maker/main.dart';
import 'package:decision_maker/state/app_state.dart';
import 'package:decision_maker/data/samples.dart';

const paths = [
  '/',
  '/organize',
  '/priorities',
  '/preview',
  '/signup',
  '/login',
  '/reset',
  '/home',
  '/create',
  '/rate',
  '/results',
  '/history',
  '/profile',
  '/decisions',
  '/compare',
  '/details',
  '/templates',
  '/favorites',
  '/statistics',
  '/edit',
  '/notifications',
  '/settings',
];
void main() {
  registerFonts();
  for (final width in [390, 320, 800]) {
    testWidgets('All 22 destinations at $width', (t) async {
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = Size(
        width.toDouble(),
        width == 390
            ? 844
            : width == 320
            ? 640
            : 1024,
      );
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);
      for (int i = 0; i < paths.length; i++) {
        final path = paths[i];
        final s = AppState()..dark = width == 320;
        final key = GlobalKey();
        final input =
            ['/rate', '/details', '/results'].contains(path)
                ? 'laptop'
                : path == '/create'
                ? samples().first
                : null;
        final push = ![0, 1, 5, 7].contains(i);
        await t.pumpWidget(
          RepaintBoundary(
            key: key,
            child: AppStateScope(
              notifier: s,
              child: DecisionMaker(start: push ? '/home' : path),
            ),
          ),
        );
        if (push) {
          t
              .state<NavigatorState>(find.byType(Navigator))
              .pushNamed(path, arguments: input);
        }
        await t.pump();
        await t.pump(const Duration(milliseconds: 900));
        if (i != 0) await t.pumpAndSettle();
        await t.runAsync(() async {
          await Future<void>.delayed(const Duration(milliseconds: 55));
        });
        await t.pump();
        expect(t.takeException(), isNull, reason: path);
        if (const bool.fromEnvironment('CAPTURE') &&
            (width == 390 || width == 320 && i == 7)) {
          final layer =
              key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
          await t.runAsync(() async {
            final image = await layer.toImage(pixelRatio: 2);
            final data = await image.toByteData(format: ui.ImageByteFormat.png);
            final name =
                width == 320 ? 'dark' : (i + 1).toString().padLeft(2, '0');
            await File(
              'docs/after/$name.png',
            ).writeAsBytes(data!.buffer.asUint8List());
            image.dispose();
          });
        }
        if (i != 0) {
          await t.drag(find.byType(ListView).first, const Offset(0, -1500));
          await t.pumpAndSettle();
        }
        await t.pumpWidget(const SizedBox.shrink());
        await t.pump(const Duration(seconds: 2));
        s.dispose();
      }
    });
  }
}
