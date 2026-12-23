import 'package:decision_maker/models/criterion.dart';
import 'package:decision_maker/models/decision.dart';
import 'package:decision_maker/models/decision_option.dart';
import 'package:decision_maker/utils/decision_engine.dart';
import 'package:decision_maker/utils/decision_validator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('DecisionEngine', () {
    test('calculates weighted scores correctly', () {
      final decision = _decision(
        criteria: const [
          Criterion(id: 'price', name: 'Price', weight: 30),
          Criterion(id: 'quality', name: 'Quality', weight: 70),
        ],
        ratings: const {
          'price': {'a': 10, 'b': 5},
          'quality': {'a': 6, 'b': 9},
        },
      );

      final scores = DecisionEngine.calculateScores(decision);

      expect(scores['a'], closeTo(7.2, 0.0001));
      expect(scores['b'], closeTo(7.8, 0.0001));
    });

    test('returns zero scores when total weight is zero', () {
      final decision = _decision(
        criteria: const [Criterion(id: 'price', name: 'Price', weight: 0)],
        ratings: const {
          'price': {'a': 10, 'b': 8},
        },
      );

      final scores = DecisionEngine.calculateScores(decision);

      expect(scores['a'], 0);
      expect(scores['b'], 0);
    });

    test('ranks the highest score first', () {
      final decision = _decision(
        criteria: const [Criterion(id: 'fit', name: 'Fit', weight: 1)],
        ratings: const {
          'fit': {'a': 6, 'b': 9},
        },
      );

      final result = DecisionEngine.buildResult(decision);

      expect(result.rankedOptionIds.first, 'b');
      expect(result.winnerIds, ['b']);
    });

    test('handles a tie deterministically', () {
      final decision = _decision(
        criteria: const [Criterion(id: 'fit', name: 'Fit', weight: 1)],
        ratings: const {
          'fit': {'a': 8, 'b': 8},
        },
      );

      final result = DecisionEngine.buildResult(decision);

      expect(result.winnerIds.toSet(), {'a', 'b'});
      expect(result.rankedOptionIds, ['a', 'b']);
    });
  });

  group('DecisionValidator', () {
    test('rejects zero total weight', () {
      final decision = _decision(
        criteria: const [Criterion(id: 'fit', name: 'Fit', weight: 0)],
        ratings: const {
          'fit': {'a': 8, 'b': 7},
        },
      );

      expect(
        DecisionValidator.validateStructure(decision),
        'Total criterion weight must be greater than zero.',
      );
    });

    test('accepts a valid decision', () {
      final decision = _decision(
        criteria: const [Criterion(id: 'fit', name: 'Fit', weight: 10)],
        ratings: const {
          'fit': {'a': 8, 'b': 7},
        },
      );

      expect(DecisionValidator.validateStructure(decision), isNull);
    });
  });
}

Decision _decision({
  required List<Criterion> criteria,
  required Map<String, Map<String, double>> ratings,
}) {
  final now = DateTime(2026, 1, 1);
  return Decision(
    id: 'test',
    title: 'Test Decision',
    description: '',
    category: 'Test',
    options: const [
      DecisionOption(id: 'a', name: 'Alpha'),
      DecisionOption(id: 'b', name: 'Beta'),
    ],
    criteria: criteria,
    ratings: ratings,
    status: DecisionStatus.active,
    createdAt: now,
    updatedAt: now,
  );
}
