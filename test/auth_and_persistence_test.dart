import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:decision_maker/data/database_helper.dart';
import 'package:decision_maker/models/criterion.dart';
import 'package:decision_maker/models/decision.dart';
import 'package:decision_maker/models/decision_option.dart';
import 'package:decision_maker/state/app_state.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Password Security (Salted HMAC-SHA256)', () {
    test('generates unique salted hashes for the same password', () {
      final h1 = DatabaseHelper.hashPassword('secret123');
      final h2 = DatabaseHelper.hashPassword('secret123');

      expect(h1, isNot(equals(h2)));
      expect(h1.startsWith('v2\$'), isTrue);
      expect(DatabaseHelper.verifyPassword('secret123', h1), isTrue);
      expect(DatabaseHelper.verifyPassword('secret123', h2), isTrue);
      expect(DatabaseHelper.verifyPassword('wrongpass', h1), isFalse);
    });

    test('supports legacy v1 unsalted SHA-256 verification and flags rehash', () {
      final legacy = sha256.convert(utf8.encode('demo1234')).toString();

      expect(DatabaseHelper.needsRehash(legacy), isTrue);
      expect(DatabaseHelper.verifyPassword('demo1234', legacy), isTrue);
      expect(DatabaseHelper.verifyPassword('wrong', legacy), isFalse);
    });
  });

  group('User Isolation & Account Management', () {
    test('isolates decisions between separate user accounts', () async {
      final state = AppState();
      expect(state.decisions.length, 6);

      await state.signUp(
        'Sara Ali',
        'sara@example.com',
        'password123',
        recoveryKeyword: 'alexandria',
      );
      expect(state.decisions, isEmpty);

      final now = DateTime(2026, 5, 1);
      final custom = Decision(
        id: 'sara-1',
        title: 'Choose Internship',
        description: 'Compare two summer tracks',
        category: 'Career',
        options: const [
          DecisionOption(id: 'o1', name: 'Track A'),
          DecisionOption(id: 'o2', name: 'Track B'),
        ],
        criteria: const [
          Criterion(id: 'c1', name: 'Learning', weight: 60),
          Criterion(id: 'c2', name: 'Location', weight: 40),
        ],
        ratings: const {
          'c1': {'o1': 9, 'o2': 7},
          'c2': {'o1': 6, 'o2': 8},
        },
        status: DecisionStatus.active,
        createdAt: now,
        updatedAt: now,
      );

      final saved = await state.saveDecision(custom);
      expect(saved, isTrue);
      expect(state.decisions.length, 1);
      expect(state.decisions.first.title, 'Choose Internship');

      await state.signIn('ahmed@example.com', 'demo1234');
      expect(state.decisions.length, 6);
      expect(state.decisionById('sara-1'), isNull);
    });

    test('prevents duplicate email registration and email collisions on edit', () async {
      final state = AppState();
      await expectLater(
        () => state.signUp(
          'Duplicate User',
          'ahmed@example.com',
          'password123',
          recoveryKeyword: 'giza',
        ),
        throwsException,
      );

      await state.signUp(
        'Omar Hassan',
        'omar@example.com',
        'password123',
        recoveryKeyword: 'luxor',
      );
      final ok = await state.editUser('Omar', 'ahmed@example.com');
      expect(ok, isFalse);
      expect(state.errorMessage, contains('already uses'));
    });

    test('resets password locally only when recovery keyword matches', () async {
      final state = AppState();
      await expectLater(
        () => state.resetPassword('ahmed@example.com', 'wrongkey', 'newpass99'),
        throwsException,
      );

      await state.resetPassword('ahmed@example.com', 'cairo', 'newpass99');
      await expectLater(
        () => state.signIn('ahmed@example.com', 'demo1234'),
        throwsException,
      );
      await state.signIn('ahmed@example.com', 'newpass99');
      expect(state.user.email, 'ahmed@example.com');
    });
  });
}
