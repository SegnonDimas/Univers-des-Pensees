import 'post.dart';
import 'text_only_post.dart';
import 'video_post.dart';

class MixPost extends Post {
  final TextOnlyPost? textPost;
  final VideoPost? videoPost;
  final String? description;

  MixPost({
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
    this.textPost,
    this.videoPost,
    this.description,
  }) : super(type: PostType.mix);

  @override
  MixPost copyWith({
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
    TextOnlyPost? textPost,
    VideoPost? videoPost,
    String? description,
  }) {
    return MixPost(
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
      textPost: textPost ?? this.textPost,
      videoPost: videoPost ?? this.videoPost,
      description: description ?? this.description,
    );
  }

  @override
  Map<String, dynamic> toJson() {
    final json = super.toJson();
    json.addAll({
      'textPost': textPost?.toJson(),
      'videoPost': videoPost?.toJson(),
      'description': description,
    });
    return json;
  }

  factory MixPost.fromJson(Map<String, dynamic> json) {
    return MixPost(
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
      textPost: json['textPost'] != null 
          ? TextOnlyPost.fromJson(json['textPost']) 
          : null,
      videoPost: json['videoPost'] != null 
          ? VideoPost.fromJson(json['videoPost']) 
          : null,
      description: json['description'],
    );
  }
}
