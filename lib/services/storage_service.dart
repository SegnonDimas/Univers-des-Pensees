import 'dart:convert';
import 'dart:io';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:path_provider/path_provider.dart';
import 'package:http/http.dart' as http;
import '../models/post.dart';
import '../models/text_only_post.dart';
import '../models/text_on_image_post.dart';
import '../models/video_post.dart';
import '../models/mix_post.dart';
import '../models/predefined_image.dart';

class StorageService {
  static const String _postsKey = 'posts';
  static const String _favoritesKey = 'favorites';
  static const String _predefinedImagesKey = 'predefined_images';
  static const String _defaultImageKey = 'default_image';
  static const String _adminPinKey = 'admin_pin';
  static const String _appRatingKey = 'app_rating';

  static StorageService? _instance;
  static StorageService get instance => _instance ??= StorageService._();
  StorageService._();

  // Gestion des posts
  Future<List<Post>> getAllPosts() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final postsJson = prefs.getStringList(_postsKey) ?? [];
      
      return postsJson.map((jsonString) {
        final json = jsonDecode(jsonString) as Map<String, dynamic>;
        return _postFromJson(json);
      }).toList();
    } catch (e) {
      print('Erreur lors du chargement des posts: $e');
      return [];
    }
  }

  Future<void> savePost(Post post) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final posts = await getAllPosts();
      
      // Supprimer l'ancien post s'il existe
      posts.removeWhere((p) => p.id == post.id);
      
      // Ajouter le nouveau post
      posts.add(post);
      
      // Sauvegarder
      final postsJson = posts.map((p) => jsonEncode(p.toJson())).toList();
      await prefs.setStringList(_postsKey, postsJson);
    } catch (e) {
      print('Erreur lors de la sauvegarde du post: $e');
    }
  }

  Future<void> deletePost(String postId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final posts = await getAllPosts();
      
      posts.removeWhere((p) => p.id == postId);
      
      final postsJson = posts.map((p) => jsonEncode(p.toJson())).toList();
      await prefs.setStringList(_postsKey, postsJson);
    } catch (e) {
      print('Erreur lors de la suppression du post: $e');
    }
  }

  Future<Post?> getPostById(String id) async {
    final posts = await getAllPosts();
    try {
      return posts.firstWhere((p) => p.id == id);
    } catch (e) {
      return null;
    }
  }

  // Gestion des favoris
  Future<List<String>> getFavoritePostIds() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_favoritesKey) ?? [];
  }

  Future<void> toggleFavorite(String postId) async {
    final prefs = await SharedPreferences.getInstance();
    final favorites = await getFavoritePostIds();
    
    if (favorites.contains(postId)) {
      favorites.remove(postId);
    } else {
      favorites.add(postId);
    }
    
    await prefs.setStringList(_favoritesKey, favorites);
  }

  Future<bool> isFavorite(String postId) async {
    final favorites = await getFavoritePostIds();
    return favorites.contains(postId);
  }

  // Gestion des images prédéfinies
  Future<List<PredefinedImage>> getPredefinedImages() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final imagesJson = prefs.getStringList(_predefinedImagesKey) ?? [];
      
      if (imagesJson.isEmpty) {
        // Créer des images par défaut
        final defaultImages = _createDefaultPredefinedImages();
        await savePredefinedImages(defaultImages);
        return defaultImages;
      }
      
      return imagesJson.map((jsonString) {
        final json = jsonDecode(jsonString) as Map<String, dynamic>;
        return PredefinedImage.fromJson(json);
      }).toList();
    } catch (e) {
      print('Erreur lors du chargement des images prédéfinies: $e');
      return _createDefaultPredefinedImages();
    }
  }

  Future<void> savePredefinedImages(List<PredefinedImage> images) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final imagesJson = images.map((img) => jsonEncode(img.toJson())).toList();
      await prefs.setStringList(_predefinedImagesKey, imagesJson);
    } catch (e) {
      print('Erreur lors de la sauvegarde des images prédéfinies: $e');
    }
  }

  Future<String?> getDefaultImageId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_defaultImageKey);
  }

  Future<void> setDefaultImageId(String imageId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_defaultImageKey, imageId);
  }

  // Gestion du PIN administrateur
  Future<String> getAdminPin() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_adminPinKey) ?? '1234'; // PIN par défaut
  }

  Future<void> setAdminPin(String pin) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_adminPinKey, pin);
  }

  // Gestion de la notation de l'app
  Future<double?> getAppRating() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getDouble(_appRatingKey);
  }

  Future<void> setAppRating(double rating) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_appRatingKey, rating);
  }

  // Gestion des fichiers vidéo
  Future<String> getVideoCacheDirectory() async {
    final directory = await getApplicationDocumentsDirectory();
    final videoDir = Directory('${directory.path}/video_cache');
    if (!await videoDir.exists()) {
      await videoDir.create(recursive: true);
    }
    return videoDir.path;
  }

  Future<String?> getCachedVideoPath(String videoId) async {
    final cacheDir = await getVideoCacheDirectory();
    final videoFile = File('$cacheDir/$videoId.mp4');
    if (await videoFile.exists()) {
      return videoFile.path;
    }
    return null;
  }

  Future<void> cacheVideo(String videoId, String videoUrl) async {
    try {
      final cacheDir = await getVideoCacheDirectory();
      final videoFile = File('$cacheDir/$videoId.mp4');
      
      // Télécharger et sauvegarder la vidéo
      final response = await http.get(Uri.parse(videoUrl));
      
      if (response.statusCode == 200) {
        await videoFile.writeAsBytes(response.bodyBytes);
      }
    } catch (e) {
      print('Erreur lors de la mise en cache de la vidéo: $e');
    }
  }

  Future<void> deleteCachedVideo(String videoId) async {
    try {
      final cacheDir = await getVideoCacheDirectory();
      final videoFile = File('$cacheDir/$videoId.mp4');
      if (await videoFile.exists()) {
        await videoFile.delete();
      }
    } catch (e) {
      print('Erreur lors de la suppression de la vidéo en cache: $e');
    }
  }

  // Méthodes utilitaires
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

  List<PredefinedImage> _createDefaultPredefinedImages() {
    return [
      PredefinedImage(
        id: 'default_1',
        name: 'Fond Nature',
        assetPath: 'assets/images/background_1.jpg',
        description: 'Fond naturel avec des couleurs apaisantes',
        isDefault: true,
      ),
      PredefinedImage(
        id: 'default_2',
        name: 'Fond Ciel',
        assetPath: 'assets/images/background_2.jpg',
        description: 'Ciel bleu avec nuages',
      ),
      PredefinedImage(
        id: 'default_3',
        name: 'Fond Montagne',
        assetPath: 'assets/images/background_3.jpg',
        description: 'Paysage de montagne',
      ),
      PredefinedImage(
        id: 'default_4',
        name: 'Fond Océan',
        assetPath: 'assets/images/background_4.jpg',
        description: 'Vue sur l\'océan',
      ),
      PredefinedImage(
        id: 'default_5',
        name: 'Fond Forêt',
        assetPath: 'assets/images/background_5.jpg',
        description: 'Forêt verdoyante',
      ),
    ];
  }

  Future<void> clearAllData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_postsKey);
      await prefs.remove(_favoritesKey);
      await prefs.remove(_predefinedImagesKey);
      await prefs.remove(_defaultImageKey);
      print('Toutes les données ont été supprimées');
    } catch (e) {
      print('Erreur lors de la suppression des données: $e');
    }
  }
}
