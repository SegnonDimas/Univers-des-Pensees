import 'package:flutter/material.dart';
import 'post.dart';

class TextOnlyPost extends Post {
  final String? fontFamily;
  final double? fontSize;
  final TextAlign textAlign;
  final Color? textColor;
  final Color? backgroundColor;

  TextOnlyPost({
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
    this.fontFamily,
    this.fontSize,
    this.textAlign = TextAlign.center,
    this.textColor,
    this.backgroundColor,
  }) : super(type: PostType.textOnly);

  @override
  TextOnlyPost copyWith({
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
    String? fontFamily,
    double? fontSize,
    TextAlign? textAlign,
    Color? textColor,
    Color? backgroundColor,
  }) {
    return TextOnlyPost(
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
      fontFamily: fontFamily ?? this.fontFamily,
      fontSize: fontSize ?? this.fontSize,
      textAlign: textAlign ?? this.textAlign,
      textColor: textColor ?? this.textColor,
      backgroundColor: backgroundColor ?? this.backgroundColor,
    );
  }

  @override
  Map<String, dynamic> toJson() {
    final json = super.toJson();
    json.addAll({
      'fontFamily': fontFamily,
      'fontSize': fontSize,
      'textAlign': textAlign.name,
      'textColor': textColor?.value,
      'backgroundColor': backgroundColor?.value,
    });
    return json;
  }

  factory TextOnlyPost.fromJson(Map<String, dynamic> json) {
    return TextOnlyPost(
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
      fontFamily: json['fontFamily'],
      fontSize: json['fontSize']?.toDouble(),
      textAlign: TextAlign.values.firstWhere(
        (e) => e.name == json['textAlign'],
        orElse: () => TextAlign.center,
      ),
      textColor: json['textColor'] != null ? Color(json['textColor']) : null,
      backgroundColor: json['backgroundColor'] != null ? Color(json['backgroundColor']) : null,
    );
  }
}
