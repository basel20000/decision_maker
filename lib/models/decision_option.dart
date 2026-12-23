class DecisionOption {
  const DecisionOption({
    required this.id,
    required this.name,
    this.subtitle = '',
  });

  final String id;
  final String name;
  final String subtitle;

  DecisionOption copyWith({String? id, String? name, String? subtitle}) {
    return DecisionOption(
      id: id ?? this.id,
      name: name ?? this.name,
      subtitle: subtitle ?? this.subtitle,
    );
  }
}
