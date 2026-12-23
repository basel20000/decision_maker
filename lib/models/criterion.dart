class Criterion {
  const Criterion({
    required this.id,
    required this.name,
    required this.weight,
    this.isCost = false,
  });

  final String id;
  final String name;
  final double weight;
  final bool isCost;

  Criterion copyWith({String? id, String? name, double? weight, bool? isCost}) {
    return Criterion(
      id: id ?? this.id,
      name: name ?? this.name,
      weight: weight ?? this.weight,
      isCost: isCost ?? this.isCost,
    );
  }
}
