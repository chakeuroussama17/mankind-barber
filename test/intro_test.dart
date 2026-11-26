import 'package:barber_app/core/theme/app_theme.dart';
import 'package:barber_app/core/widgets/intro_curtain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  Future<List<bool>> pumpIntro(
    WidgetTester tester, {
    bool reduceMotion = false,
  }) async {
    final done = <bool>[];
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark(),
        home: MediaQuery(
          data: MediaQueryData(disableAnimations: reduceMotion),
          child: IntroCurtain(onDone: () => done.add(true)),
        ),
      ),
    );
    return done;
  }

  testWidgets('plays through and reports done', (tester) async {
    final done = await pumpIntro(tester);
    await tester.pump(const Duration(milliseconds: 1000));
    expect(done, isEmpty);
    await tester.pump(IntroCurtain.duration);
    await tester.pump(const Duration(seconds: 1)); // logo pre-load wait
    expect(done, [true]);
  });

  testWidgets('a tap skips straight to the curtain opening', (tester) async {
    final done = await pumpIntro(tester);
    await tester.pump(const Duration(milliseconds: 200));
    await tester.tap(find.byType(IntroCurtain));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1100));
    expect(done, [true]);
  });

  testWidgets('reduced motion skips it', (tester) async {
    final done = await pumpIntro(tester, reduceMotion: true);
    await tester.pump();
    expect(done, [true]);
  });
}
