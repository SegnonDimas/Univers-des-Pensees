import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:http/http.dart' as http;
import '../models/video_post.dart';
import 'storage_service.dart';

class CacheService {
  static CacheService? _instance;
  static CacheService get instance => _instance ??= CacheService._();
  CacheService._();

  final StorageService _storageService = StorageService.instance;

  // Cache des vidéos
  Future<void> cacheVideo(VideoPost videoPost) async {
    if (videoPost.videoUrl == null || videoPost.isCached) return;

    try {
      final cacheDir = await _getCacheDirectory();
      final videoFile = File('${cacheDir.path}/${videoPost.id}.mp4');
      
      // Vérifier si la vidéo est déjà en cache
      if (await videoFile.exists()) {
        await _updateVideoPostCacheStatus(videoPost.id, true, videoFile.path);
        return;
      }

      // Télécharger la vidéo
      final response = await http.get(Uri.parse(videoPost.videoUrl!));
      
      if (response.statusCode == 200) {
        await videoFile.writeAsBytes(response.bodyBytes);
        await _updateVideoPostCacheStatus(videoPost.id, true, videoFile.path);
        print('Vidéo mise en cache: ${videoPost.id}');
      }
    } catch (e) {
      print('Erreur lors de la mise en cache de la vidéo ${videoPost.id}: $e');
    }
  }

  Future<String?> getCachedVideoPath(String videoId) async {
    try {
      final cacheDir = await _getCacheDirectory();
      final videoFile = File('${cacheDir.path}/$videoId.mp4');
      
      if (await videoFile.exists()) {
        return videoFile.path;
      }
    } catch (e) {
      print('Erreur lors de la récupération de la vidéo en cache: $e');
    }
    return null;
  }

  Future<bool> isVideoCached(String videoId) async {
    try {
      final cacheDir = await _getCacheDirectory();
      final videoFile = File('${cacheDir.path}/$videoId.mp4');
      return await videoFile.exists();
    } catch (e) {
      return false;
    }
  }

  Future<void> removeCachedVideo(String videoId) async {
    try {
      final cacheDir = await _getCacheDirectory();
      final videoFile = File('${cacheDir.path}/$videoId.mp4');
      
      if (await videoFile.exists()) {
        await videoFile.delete();
        await _updateVideoPostCacheStatus(videoId, false, null);
        print('Vidéo supprimée du cache: $videoId');
      }
    } catch (e) {
      print('Erreur lors de la suppression de la vidéo du cache: $e');
    }
  }

  Future<void> clearAllCache() async {
    try {
      final cacheDir = await _getCacheDirectory();
      if (await cacheDir.exists()) {
        await cacheDir.delete(recursive: true);
        await cacheDir.create(recursive: true);
        print('Cache vidéo vidé');
      }
    } catch (e) {
      print('Erreur lors du vidage du cache: $e');
    }
  }

  Future<int> getCacheSize() async {
    try {
      final cacheDir = await _getCacheDirectory();
      if (!await cacheDir.exists()) return 0;

      int totalSize = 0;
      await for (final entity in cacheDir.list(recursive: true)) {
        if (entity is File) {
          totalSize += await entity.length();
        }
      }
      return totalSize;
    } catch (e) {
      print('Erreur lors du calcul de la taille du cache: $e');
      return 0;
    }
  }

  Future<String> getCacheSizeFormatted() async {
    final sizeInBytes = await getCacheSize();
    
    if (sizeInBytes < 1024) {
      return '$sizeInBytes B';
    } else if (sizeInBytes < 1024 * 1024) {
      return '${(sizeInBytes / 1024).toStringAsFixed(1)} KB';
    } else if (sizeInBytes < 1024 * 1024 * 1024) {
      return '${(sizeInBytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    } else {
      return '${(sizeInBytes / (1024 * 1024 * 1024)).toStringAsFixed(1)} GB';
    }
  }

  // Cache des miniatures
  Future<void> cacheThumbnail(String videoId, String thumbnailUrl) async {
    try {
      final cacheDir = await _getCacheDirectory();
      final thumbnailFile = File('${cacheDir.path}/${videoId}_thumb.jpg');
      
      if (await thumbnailFile.exists()) return;

      final response = await http.get(Uri.parse(thumbnailUrl));
      
      if (response.statusCode == 200) {
        await thumbnailFile.writeAsBytes(response.bodyBytes);
        print('Miniature mise en cache: $videoId');
      }
    } catch (e) {
      print('Erreur lors de la mise en cache de la miniature: $e');
    }
  }

  Future<String?> getCachedThumbnailPath(String videoId) async {
    try {
      final cacheDir = await _getCacheDirectory();
      final thumbnailFile = File('${cacheDir.path}/${videoId}_thumb.jpg');
      
      if (await thumbnailFile.exists()) {
        return thumbnailFile.path;
      }
    } catch (e) {
      print('Erreur lors de la récupération de la miniature en cache: $e');
    }
    return null;
  }

  // Méthodes privées
  Future<Directory> _getCacheDirectory() async {
    final appDir = await getApplicationDocumentsDirectory();
    final cacheDir = Directory('${appDir.path}/video_cache');
    
    if (!await cacheDir.exists()) {
      await cacheDir.create(recursive: true);
    }
    
    return cacheDir;
  }

  Future<void> _updateVideoPostCacheStatus(String videoId, bool isCached, String? localPath) async {
    try {
      final post = await _storageService.getPostById(videoId);
      if (post != null && post is VideoPost) {
        final updatedPost = post.copyWith(
          isCached: isCached,
          localVideoPath: localPath,
        );
        await _storageService.savePost(updatedPost);
      }
    } catch (e) {
      print('Erreur lors de la mise à jour du statut de cache: $e');
    }
  }
}
