class ComparisonResult {
  const ComparisonResult({
    required this.scores,
    required this.rankedOptionIds,
    required this.winnerIds,
    required this.createdAt,
  });

  final Map<String, double> scores;
  final List<String> rankedOptionIds;
  final List<String> winnerIds;
  final DateTime createdAt;
}
