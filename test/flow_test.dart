import 'load_fonts.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:decision_maker/main.dart';
import 'package:decision_maker/state/app_state.dart';
import 'package:decision_maker/models/decision.dart';

void main() {
  registerFonts();
  testWidgets('Tour, login, create, rate, complete and reopen history', (
    t,
  ) async {
    final s = AppState();
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(390, 844);
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    Future<void> tap(String label) async {
      final target = find.text(label).first;
      await t.ensureVisible(target);
      await t.pumpAndSettle();
      await t.tap(target);
      await t.pumpAndSettle();
    }

    await t.pumpWidget(
      AppStateScope(notifier: s, child: const DecisionMaker()),
    );
    await t.pump(const Duration(seconds: 2));
    await t.pumpAndSettle();
    await tap('Next');
    await tap('Next');
    await tap('Get started');
    await tap('Log in');
    await t.pump(const Duration(seconds: 1));
    await t.pumpAndSettle();
    await tap('New decision');
    await tap('Save & compare');
    expect(find.text('Enter a value'), findsWidgets);
    await t.enterText(find.byType(TextFormField).at(0), 'Travel plan');
    await t.enterText(find.byType(TextFormField).at(2), 'Train');
    await t.enterText(find.byType(TextFormField).at(3), 'Bus');
    await tap('Save & compare');
    expect(s.decisions.length, 7);
    await t.drag(find.byType(Slider).first, const Offset(70, 0));
    await t.pumpAndSettle();
    await tap('View results');
    expect(s.decisions.first.ratingFor('c1', 'o1'), greaterThan(5));
    await t.drag(find.byType(ListView).first, const Offset(0, -1000));
    await t.pumpAndSettle();
    await tap('Complete decision');
    expect(s.decisions.first.status, DecisionStatus.completed);
    await tap('History');
    expect(find.text('Travel plan'), findsOneWidget);
    await tap('Travel plan');
    expect(find.text('Comparison results'), findsOneWidget);
  });

  testWidgets('Validate local password reset flow end-to-end', (t) async {
    final s = AppState();
    await t.pumpWidget(
      AppStateScope(
        notifier: s,
        child: const DecisionMaker(start: '/reset'),
      ),
    );
    await t.tap(find.text('Reset password'));
    await t.pump();
    expect(find.text('Enter a valid email address'), findsOneWidget);

    await t.enterText(find.byType(TextFormField).at(0), 'ahmed@example.com');
    await t.enterText(find.byType(TextFormField).at(1), 'cairo');
    await t.enterText(find.byType(TextFormField).at(2), 'newpass123');
    await t.tap(find.text('Reset password'));
    await t.pumpAndSettle();

    expect(find.textContaining('Password updated locally'), findsOneWidget);
    await s.signIn('ahmed@example.com', 'newpass123');
    expect(s.user.email, 'ahmed@example.com');
  });

  test('Removing a decision also clears its favorite and notification', () async {
    final s = AppState();
    s.toggleStar('job');
    final ok = await s.deleteDecision('job');
    expect(ok, isTrue);
    expect(s.favorites.contains('job'), isFalse);
    expect(s.unread.contains('job'), isFalse);
    expect(s.decisionById('job'), isNull);
  });
}
