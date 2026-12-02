class AchievementDto {
  final String id;
  final String name;
  final String? description;
  final String? scope;
  final String? metric;
  final int? target;
  final bool active;

  const new({
    required this.id,
    required this.name,
    this.description,
    this.scope,
    this.metric,
    this.target,
    this.active = true,
  });

  factory AchievementDto.fromJson(Map<String, dynamic> json) {
    return AchievementDto(
      id: json['id'] as String,
      name: _optionalText(json['name']) ?? '',
      description: _optionalText(json['description']),
      scope: _optionalText(json['scope']),
      metric: _optionalText(json['metric']),
      target: json['target'] as int?,
      active: json['active'] as bool? ?? true,
    );
  }

  static String? _optionalText(Object? value) {
    if (value is! String || value.trim().isEmpty) return null;
    return value.trim();
  }
}
