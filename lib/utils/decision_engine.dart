import '../models/comparison_result.dart';
import '../models/decision.dart';

class DecisionEngine {
  const DecisionEngine._();

  static Map<String, double> calculateScores(Decision decision) {
    final totalWeight = decision.criteria.fold<double>(
      0,
      (sum, criterion) => sum + criterion.weight,
    );

    if (totalWeight <= 0) {
      return {for (final option in decision.options) option.id: 0};
    }

    final scores = <String, double>{};
    for (final option in decision.options) {
      double weightedSum = 0;
      for (final criterion in decision.criteria) {
        final rating =
            decision
                .ratingFor(criterion.id, option.id)
                .clamp(0.0, 10.0)
                .toDouble();
        weightedSum += rating * criterion.weight;
      }
      scores[option.id] = weightedSum / totalWeight;
    }
    return scores;
  }

  static ComparisonResult buildResult(Decision decision) {
    final scores = calculateScores(decision);
    final ranked = decision.options.map((option) => option.id).toList();

    ranked.sort((a, b) {
      final scoreCompare = (scores[b] ?? 0).compareTo(scores[a] ?? 0);
      if (scoreCompare != 0) return scoreCompare;
      final aName = decision.options.firstWhere((o) => o.id == a).name;
      final bName = decision.options.firstWhere((o) => o.id == b).name;
      return aName.compareTo(bName);
    });

    final topScore = ranked.isEmpty ? 0.0 : (scores[ranked.first] ?? 0.0);
    final winnerIds =
        ranked
            .where((id) => ((scores[id] ?? 0) - topScore).abs() < 0.000001)
            .toList();

    return ComparisonResult(
      scores: scores,
      rankedOptionIds: ranked,
      winnerIds: winnerIds,
      createdAt: DateTime.now(),
    );
  }
}
