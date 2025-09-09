import 'post.dart';

class VideoPost extends Post {
  final String? videoUrl; // URL de la vidéo en ligne
  final String? localVideoPath; // Chemin local de la vidéo
  final String? thumbnailUrl; // URL de la miniature
  final String? localThumbnailPath; // Chemin local de la miniature
  final Duration? duration;
  final bool isCached; // Si la vidéo est en cache local
  final bool isDownloaded; // Si la vidéo a été téléchargée explicitement
  final String? description;

  VideoPost({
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
    this.videoUrl,
    this.localVideoPath,
    this.thumbnailUrl,
    this.localThumbnailPath,
    this.duration,
    this.isCached = false,
    this.isDownloaded = false,
    this.description,
  }) : super(type: PostType.video);

  @override
  VideoPost copyWith({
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
    String? videoUrl,
    String? localVideoPath,
    String? thumbnailUrl,
    String? localThumbnailPath,
    Duration? duration,
    bool? isCached,
    bool? isDownloaded,
    String? description,
  }) {
    return VideoPost(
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
      videoUrl: videoUrl ?? this.videoUrl,
      localVideoPath: localVideoPath ?? this.localVideoPath,
      thumbnailUrl: thumbnailUrl ?? this.thumbnailUrl,
      localThumbnailPath: localThumbnailPath ?? this.localThumbnailPath,
      duration: duration ?? this.duration,
      isCached: isCached ?? this.isCached,
      isDownloaded: isDownloaded ?? this.isDownloaded,
      description: description ?? this.description,
    );
  }

  // Obtenir le chemin de la vidéo (local en priorité, puis URL)
  String? get videoSource {
    if (localVideoPath != null && localVideoPath!.isNotEmpty) {
      return localVideoPath;
    }
    return videoUrl;
  }

  // Obtenir le chemin de la miniature (local en priorité, puis URL)
  String? get thumbnailSource {
    if (localThumbnailPath != null && localThumbnailPath!.isNotEmpty) {
      return localThumbnailPath;
    }
    return thumbnailUrl;
  }

  @override
  Map<String, dynamic> toJson() {
    final json = super.toJson();
    json.addAll({
      'videoUrl': videoUrl,
      'localVideoPath': localVideoPath,
      'thumbnailUrl': thumbnailUrl,
      'localThumbnailPath': localThumbnailPath,
      'duration': duration?.inMilliseconds,
      'isCached': isCached,
      'isDownloaded': isDownloaded,
      'description': description,
    });
    return json;
  }

  factory VideoPost.fromJson(Map<String, dynamic> json) {
    return VideoPost(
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
      videoUrl: json['videoUrl'],
      localVideoPath: json['localVideoPath'],
      thumbnailUrl: json['thumbnailUrl'],
      localThumbnailPath: json['localThumbnailPath'],
      duration: json['duration'] != null 
          ? Duration(milliseconds: json['duration']) 
          : null,
      isCached: json['isCached'] ?? false,
      isDownloaded: json['isDownloaded'] ?? false,
      description: json['description'],
    );
  }
}
