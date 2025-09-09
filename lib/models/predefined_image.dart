class PredefinedImage {
  final String id;
  final String name;
  final String assetPath;
  final String? description;
  final bool isDefault;

  PredefinedImage({
    required this.id,
    required this.name,
    required this.assetPath,
    this.description,
    this.isDefault = false,
  });

  PredefinedImage copyWith({
    String? id,
    String? name,
    String? assetPath,
    String? description,
    bool? isDefault,
  }) {
    return PredefinedImage(
      id: id ?? this.id,
      name: name ?? this.name,
      assetPath: assetPath ?? this.assetPath,
      description: description ?? this.description,
      isDefault: isDefault ?? this.isDefault,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'assetPath': assetPath,
      'description': description,
      'isDefault': isDefault,
    };
  }

  factory PredefinedImage.fromJson(Map<String, dynamic> json) {
    return PredefinedImage(
      id: json['id'],
      name: json['name'],
      assetPath: json['assetPath'],
      description: json['description'],
      isDefault: json['isDefault'] ?? false,
    );
  }
}
