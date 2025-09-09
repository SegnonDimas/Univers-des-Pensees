import 'package:flutter/material.dart';
import 'post.dart';

class TextOnImagePost extends Post {
  final String? imagePath; // Chemin vers l'image personnalisée
  final String? predefinedImageId; // ID de l'image prédéfinie
  final bool useDefaultImage; // Utiliser l'image par défaut
  final Color textColor;
  final double fontSize;
  final TextAlign textAlign;
  final double overlayOpacity;
  final bool showSignature;
  final Offset textPosition; // Position du texte sur l'image

  TextOnImagePost({
    required super.id,
    required super.title,
    required super.content,
    super.signature,
    required super.createdAt,
    required super.updatedAt,
    super.isPublished,
    super.views,
    super.shares,
    super.downloads,
    super.isFavorite,
    super.rating,
    this.imagePath,
    this.predefinedImageId,
    this.useDefaultImage = true,
    this.textColor = Colors.white,
    this.fontSize = 24.0,
    this.textAlign = TextAlign.center,
    this.overlayOpacity = 0.3,
    this.showSignature = true,
    this.textPosition = const Offset(0.5, 0.5), // Centre par défaut
  }) : super(type: PostType.textOnImage);

  @override
  TextOnImagePost copyWith({
    String? id,
    String? title,
    String? content,
    String? signature,
    DateTime? createdAt,
    DateTime? updatedAt,
    PostType? type,
    bool? isPublished,
    int? views,
    int? shares,
    int? downloads,
    bool? isFavorite,
    double? rating,
    String? imagePath,
    String? predefinedImageId,
    bool? useDefaultImage,
    Color? textColor,
    double? fontSize,
    TextAlign? textAlign,
    double? overlayOpacity,
    bool? showSignature,
    Offset? textPosition,
  }) {
    return TextOnImagePost(
      id: id ?? super.id,
      title: title ?? super.title,
      content: content ?? super.content,
      signature: signature ?? super.signature,
      createdAt: createdAt ?? super.createdAt,
      updatedAt: updatedAt ?? super.updatedAt,
      isPublished: isPublished ?? super.isPublished,
      views: views ?? super.views,
      shares: shares ?? super.shares,
      downloads: downloads ?? super.downloads,
      isFavorite: isFavorite ?? super.isFavorite,
      rating: rating ?? super.rating,
      imagePath: imagePath ?? this.imagePath,
      predefinedImageId: predefinedImageId ?? this.predefinedImageId,
      useDefaultImage: useDefaultImage ?? this.useDefaultImage,
      textColor: textColor ?? this.textColor,
      fontSize: fontSize ?? this.fontSize,
      textAlign: textAlign ?? this.textAlign,
      overlayOpacity: overlayOpacity ?? this.overlayOpacity,
      showSignature: showSignature ?? this.showSignature,
      textPosition: textPosition ?? this.textPosition,
    );
  }

  @override
  Map<String, dynamic> toJson() {
    final json = super.toJson();
    json.addAll({
      'imagePath': imagePath,
      'predefinedImageId': predefinedImageId,
      'useDefaultImage': useDefaultImage,
      'textColor': textColor.value,
      'fontSize': fontSize,
      'textAlign': textAlign.name,
      'overlayOpacity': overlayOpacity,
      'showSignature': showSignature,
      'textPosition': {
        'dx': textPosition.dx,
        'dy': textPosition.dy,
      },
    });
    return json;
  }

  factory TextOnImagePost.fromJson(Map<String, dynamic> json) {
    return TextOnImagePost(
      id: json['id'],
      title: json['title'],
      content: json['content'],
      signature: json['signature'],
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
      isPublished: json['isPublished'] ?? true,
      views: json['views'] ?? 0,
      shares: json['shares'] ?? 0,
      downloads: json['downloads'] ?? 0,
      isFavorite: json['isFavorite'] ?? false,
      rating: json['rating']?.toDouble(),
      imagePath: json['imagePath'],
      predefinedImageId: json['predefinedImageId'],
      useDefaultImage: json['useDefaultImage'] ?? true,
      textColor: Color(json['textColor'] ?? Colors.white.value),
      fontSize: (json['fontSize'] ?? 24.0).toDouble(),
      textAlign: TextAlign.values.firstWhere(
        (e) => e.name == json['textAlign'],
        orElse: () => TextAlign.center,
      ),
      overlayOpacity: (json['overlayOpacity'] ?? 0.3).toDouble(),
      showSignature: json['showSignature'] ?? true,
      textPosition: json['textPosition'] != null
          ? Offset(
              (json['textPosition']['dx'] ?? 0.5).toDouble(),
              (json['textPosition']['dy'] ?? 0.5).toDouble(),
            )
          : const Offset(0.5, 0.5),
    );
  }
}
