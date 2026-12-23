import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void registerFonts() {
  setUpAll(() async {
    final fonts = FontLoader('DMRoboto');
    for (final name in ['Regular', 'Medium', 'Bold', 'Black']) {
      fonts.addFont(rootBundle.load('assets/fonts/Roboto-$name.ttf'));
    }
    await fonts.load();
    await (FontLoader('MaterialIcons')
      ..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'))).load();
  });
}
