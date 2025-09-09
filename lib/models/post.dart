// import 'package:flutter/material.dart'; // Non utilisé dans ce fichier

enum PostType { textOnly, textOnImage, video, mix }

class Post {
  final String id;
  final String title;
  final String content;
  final String? signature;
  final DateTime createdAt;
  final DateTime updatedAt;
  final PostType type;
  final bool isPublished;
  final int views;
  final int shares;
  final int downloads;
  final bool isFavorite;
  final double? rating;

  Post({
    required this.id,
    required this.title,
    required this.content,
    this.signature,
    required this.createdAt,
    required this.updatedAt,
    required this.type,
    this.isPublished = true,
    this.views = 0,
    this.shares = 0,
    this.downloads = 0,
    this.isFavorite = false,
    this.rating,
  });

  Post copyWith({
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
  }) {
    return Post(
      id: id ?? this.id,
      title: title ?? this.title,
      content: content ?? this.content,
      signature: signature ?? this.signature,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      type: type ?? this.type,
      isPublished: isPublished ?? this.isPublished,
      views: views ?? this.views,
      shares: shares ?? this.shares,
      downloads: downloads ?? this.downloads,
      isFavorite: isFavorite ?? this.isFavorite,
      rating: rating ?? this.rating,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'content': content,
      'signature': signature,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'type': type.name,
      'isPublished': isPublished,
      'views': views,
      'shares': shares,
      'downloads': downloads,
      'isFavorite': isFavorite,
      'rating': rating,
    };
  }

  factory Post.fromJson(Map<String, dynamic> json) {
    return Post(
      id: json['id'],
      title: json['title'],
      content: json['content'],
      signature: json['signature'],
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
      type: PostType.values.firstWhere((e) => e.name == json['type']),
      isPublished: json['isPublished'] ?? true,
      views: json['views'] ?? 0,
      shares: json['shares'] ?? 0,
      downloads: json['downloads'] ?? 0,
      isFavorite: json['isFavorite'] ?? false,
      rating: json['rating']?.toDouble(),
    );
  }
}
