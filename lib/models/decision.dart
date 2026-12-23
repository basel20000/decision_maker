import 'criterion.dart';
import 'decision_option.dart';

enum DecisionStatus { draft, active, completed }

class Decision {
  const Decision({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.options,
    required this.criteria,
    required this.ratings,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String title;
  final String description;
  final String category;
  final List<DecisionOption> options;
  final List<Criterion> criteria;
  final Map<String, Map<String, double>> ratings;
  final DecisionStatus status;
  final DateTime createdAt;
  final DateTime updatedAt;

  double ratingFor(String criterionId, String optionId) {
    return ratings[criterionId]?[optionId] ?? 0;
  }

  Decision copyWith({
    String? id,
    String? title,
    String? description,
    String? category,
    List<DecisionOption>? options,
    List<Criterion>? criteria,
    Map<String, Map<String, double>>? ratings,
    DecisionStatus? status,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Decision(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      options: options ?? this.options,
      criteria: criteria ?? this.criteria,
      ratings: ratings ?? this.ratings,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
