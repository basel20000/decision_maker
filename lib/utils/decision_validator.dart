import '../models/decision.dart';

class DecisionValidator {
  const DecisionValidator._();

  static String? validateStructure(Decision decision) {
    if (decision.title.trim().isEmpty) return 'Enter a decision title.';
    if (decision.options.length < 2) return 'Add at least two options.';
    if (decision.criteria.isEmpty) return 'Add at least one criterion.';
    if (decision.options.any((option) => option.name.trim().isEmpty)) {
      return 'Every option needs a name.';
    }
    if (decision.criteria.any((criterion) => criterion.name.trim().isEmpty)) {
      return 'Every criterion needs a name.';
    }
    final totalWeight = decision.criteria.fold<double>(
      0,
      (sum, criterion) => sum + criterion.weight,
    );
    if (totalWeight <= 0)
      return 'Total criterion weight must be greater than zero.';
    return null;
  }
}
