// import 'dart:io'; // Non utilisé pour l'instant
import 'package:image_picker/image_picker.dart';
import '../models/post.dart';
import '../models/text_only_post.dart';
import '../models/text_on_image_post.dart';
import '../models/video_post.dart';
import '../models/mix_post.dart';
import '../models/predefined_image.dart';
import 'storage_service.dart';

class AdminService {
  static AdminService? _instance;
  static AdminService get instance => _instance ??= AdminService._();
  AdminService._();

  final StorageService _storageService = StorageService.instance;
  final ImagePicker _imagePicker = ImagePicker();

  // Authentification administrateur
  Future<bool> authenticateAdmin(String pin) async {
    final correctPin = await _storageService.getAdminPin();
    return pin == correctPin;
  }

  Future<void> changeAdminPin(String newPin) async {
    await _storageService.setAdminPin(newPin);
  }

  // Gestion des posts
  Future<void> createPost(Post post) async {
    await _storageService.savePost(post);
  }

  Future<void> updatePost(Post post) async {
    await _storageService.savePost(post);
  }

  Future<void> deletePost(String postId) async {
    await _storageService.deletePost(postId);
  }

  Future<List<Post>> getAllPosts() async {
    return await _storageService.getAllPosts();
  }

  Future<Post?> getPostById(String id) async {
    return await _storageService.getPostById(id);
  }

  // Gestion des images prédéfinies
  Future<List<PredefinedImage>> getPredefinedImages() async {
    return await _storageService.getPredefinedImages();
  }

  Future<void> addPredefinedImage(PredefinedImage image) async {
    final images = await getPredefinedImages();
    images.add(image);
    await _storageService.savePredefinedImages(images);
  }

  Future<void> removePredefinedImage(String imageId) async {
    final images = await getPredefinedImages();
    images.removeWhere((img) => img.id == imageId);
    await _storageService.savePredefinedImages(images);
  }

  Future<void> setDefaultImage(String imageId) async {
    await _storageService.setDefaultImageId(imageId);
  }

  Future<String?> getDefaultImageId() async {
    return await _storageService.getDefaultImageId();
  }

  // Sélection d'images
  Future<XFile?> pickImageFromGallery() async {
    try {
      return await _imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1920,
        maxHeight: 1080,
        imageQuality: 85,
      );
    } catch (e) {
      print('Erreur lors de la sélection d\'image: $e');
      return null;
    }
  }

  Future<XFile?> pickImageFromCamera() async {
    try {
      return await _imagePicker.pickImage(
        source: ImageSource.camera,
        maxWidth: 1920,
        maxHeight: 1080,
        imageQuality: 85,
      );
    } catch (e) {
      print('Erreur lors de la prise de photo: $e');
      return null;
    }
  }

  // Statistiques
  Future<Map<String, dynamic>> getStatistics() async {
    final posts = await getAllPosts();
    
    int totalViews = 0;
    int totalShares = 0;
    int totalDownloads = 0;
    int textOnlyCount = 0;
    int textOnImageCount = 0;
    int videoCount = 0;
    int mixCount = 0;

    for (final post in posts) {
      totalViews += post.views;
      totalShares += post.shares;
      totalDownloads += post.downloads;

      switch (post.type) {
        case PostType.textOnly:
          textOnlyCount++;
          break;
        case PostType.textOnImage:
          textOnImageCount++;
          break;
        case PostType.video:
          videoCount++;
          break;
        case PostType.mix:
          mixCount++;
          break;
      }
    }

    return {
      'totalPosts': posts.length,
      'totalViews': totalViews,
      'totalShares': totalShares,
      'totalDownloads': totalDownloads,
      'textOnlyCount': textOnlyCount,
      'textOnImageCount': textOnImageCount,
      'videoCount': videoCount,
      'mixCount': mixCount,
      'publishedPosts': posts.where((p) => p.isPublished).length,
      'draftPosts': posts.where((p) => !p.isPublished).length,
    };
  }

  // Génération d'ID unique
  String generatePostId() {
    return DateTime.now().millisecondsSinceEpoch.toString();
  }

  // Validation des données
  bool validatePost(Post post) {
    if (post.title.trim().isEmpty) return false;
    if (post.content.trim().isEmpty) return false;
    if (post.id.isEmpty) return false;
    return true;
  }

  bool validateTextOnlyPost(TextOnlyPost post) {
    if (!validatePost(post)) return false;
    return true;
  }

  bool validateTextOnImagePost(TextOnImagePost post) {
    if (!validatePost(post)) return false;
    if (post.useDefaultImage && 
        post.predefinedImageId == null && 
        post.imagePath == null) {
      return false;
    }
    return true;
  }

  bool validateVideoPost(VideoPost post) {
    if (!validatePost(post)) return false;
    if (post.videoUrl == null && post.localVideoPath == null) {
      return false;
    }
    return true;
  }

  bool validateMixPost(MixPost post) {
    if (!validatePost(post)) return false;
    if (post.textPost == null && post.videoPost == null) {
      return false;
    }
    return true;
  }

  // Export/Import des données
  Future<Map<String, dynamic>> exportData() async {
    final posts = await getAllPosts();
    final images = await getPredefinedImages();
    final defaultImageId = await getDefaultImageId();

    return {
      'posts': posts.map((p) => p.toJson()).toList(),
      'predefinedImages': images.map((i) => i.toJson()).toList(),
      'defaultImageId': defaultImageId,
      'exportDate': DateTime.now().toIso8601String(),
    };
  }

  Future<void> importData(Map<String, dynamic> data) async {
    try {
      // Importer les posts
      if (data['posts'] != null) {
        final postsJson = data['posts'] as List;
        for (final postJson in postsJson) {
          final post = _postFromJson(postJson as Map<String, dynamic>);
          await _storageService.savePost(post);
        }
      }

      // Importer les images prédéfinies
      if (data['predefinedImages'] != null) {
        final imagesJson = data['predefinedImages'] as List;
        final images = imagesJson
            .map((imgJson) => PredefinedImage.fromJson(imgJson as Map<String, dynamic>))
            .toList();
        await _storageService.savePredefinedImages(images);
      }

      // Importer l'image par défaut
      if (data['defaultImageId'] != null) {
        await _storageService.setDefaultImageId(data['defaultImageId']);
      }
    } catch (e) {
      print('Erreur lors de l\'importation des données: $e');
      rethrow;
    }
  }

  // Méthode utilitaire pour créer un post à partir de JSON
  Post _postFromJson(Map<String, dynamic> json) {
    final type = PostType.values.firstWhere((e) => e.name == json['type']);
    
    switch (type) {
      case PostType.textOnly:
        return TextOnlyPost.fromJson(json);
      case PostType.textOnImage:
        return TextOnImagePost.fromJson(json);
      case PostType.video:
        return VideoPost.fromJson(json);
      case PostType.mix:
        return MixPost.fromJson(json);
    }
  }
}
