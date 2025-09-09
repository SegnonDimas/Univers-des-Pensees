import 'package:flutter/material.dart';
// import '../models/post.dart'; // Non utilisé directement
import '../models/text_only_post.dart';
import '../models/text_on_image_post.dart';
import '../models/video_post.dart';
import '../models/mix_post.dart';
import '../models/predefined_image.dart';
import 'storage_service.dart';

class DemoDataService {
  static DemoDataService? _instance;
  static DemoDataService get instance => _instance ??= DemoDataService._();
  DemoDataService._();

  final StorageService _storageService = StorageService.instance;

  Future<void> initializeDemoData() async {
    // Vérifier si les données de démo sont déjà initialisées
    final existingPosts = await _storageService.getAllPosts();
    if (existingPosts.isNotEmpty) return;

    // Créer les images prédéfinies
    await _createPredefinedImages();
    
    // Créer les posts de démonstration
    await _createTextOnlyPosts();
    await _createTextOnImagePosts();
    await _createVideoPosts();
    await _createMixPosts();
  }

  Future<void> generateDemoData() async {
    // Cette méthode force la régénération des données de démo
    // Créer les images prédéfinies
    await _createPredefinedImages();
    
    // Créer les posts de démonstration
    await _createTextOnlyPosts();
    await _createTextOnImagePosts();
    await _createVideoPosts();
    await _createMixPosts();
  }

  Future<void> _createPredefinedImages() async {
    final images = [
      PredefinedImage(
        id: 'demo_1',
        name: 'Fond Nature',
        assetPath: 'assets/images/background_1.svg',
        description: 'Fond naturel avec des couleurs apaisantes',
        isDefault: true,
      ),
      PredefinedImage(
        id: 'demo_2',
        name: 'Fond Ciel',
        assetPath: 'assets/images/background_2.svg',
        description: 'Ciel bleu avec nuages',
      ),
      PredefinedImage(
        id: 'demo_3',
        name: 'Fond Montagne',
        assetPath: 'assets/images/background_3.svg',
        description: 'Paysage de montagne',
      ),
      PredefinedImage(
        id: 'demo_4',
        name: 'Fond Océan',
        assetPath: 'assets/images/background_4.svg',
        description: 'Vue sur l\'océan',
      ),
      PredefinedImage(
        id: 'demo_5',
        name: 'Fond Forêt',
        assetPath: 'assets/images/background_5.svg',
        description: 'Forêt verdoyante',
      ),
      PredefinedImage(
        id: 'demo_6',
        name: 'Fond Coucher de Soleil',
        assetPath: 'assets/images/background_6.svg',
        description: 'Magnifique coucher de soleil',
      ),
      PredefinedImage(
        id: 'demo_7',
        name: 'Fond Champ',
        assetPath: 'assets/images/background_7.svg',
        description: 'Champ de blé doré',
      ),
      PredefinedImage(
        id: 'demo_8',
        name: 'Fond Lac',
        assetPath: 'assets/images/background_8.svg',
        description: 'Lac paisible',
      ),
    ];

    await _storageService.savePredefinedImages(images);
    await _storageService.setDefaultImageId('demo_1');
  }

  Future<void> _createTextOnlyPosts() async {
    final textPosts = [
      TextOnlyPost(
        id: 'text_1',
        title: 'La Force Intérieure',
        content: 'La force ne vient pas des capacités physiques. Elle vient d\'une volonté indomptable.',
        signature: 'Mahatma Gandhi',
        createdAt: DateTime.now().subtract(const Duration(days: 5)),
        updatedAt: DateTime.now().subtract(const Duration(days: 5)),
        views: 156,
        shares: 23,
        fontFamily: 'serif',
        fontSize: 18.0,
        textAlign: TextAlign.center,
      ),
      TextOnlyPost(
        id: 'text_2',
        title: 'L\'Optimisme',
        content: 'L\'optimisme est une stratégie pour construire un avenir meilleur. Sauf si vous pensez que l\'avenir sera meilleur, il est difficile de donner une raison pour laquelle vous devriez vous sacrifier au présent.',
        signature: 'Noam Chomsky',
        createdAt: DateTime.now().subtract(const Duration(days: 4)),
        updatedAt: DateTime.now().subtract(const Duration(days: 4)),
        views: 89,
        shares: 12,
        fontFamily: 'sans-serif',
        fontSize: 16.0,
        textAlign: TextAlign.justify,
      ),
      TextOnlyPost(
        id: 'text_3',
        title: 'La Persévérance',
        content: 'Le succès n\'est pas final, l\'échec n\'est pas fatal : c\'est le courage de continuer qui compte.',
        signature: 'Winston Churchill',
        createdAt: DateTime.now().subtract(const Duration(days: 3)),
        updatedAt: DateTime.now().subtract(const Duration(days: 3)),
        views: 234,
        shares: 45,
        fontFamily: 'serif',
        fontSize: 20.0,
        textAlign: TextAlign.center,
      ),
      TextOnlyPost(
        id: 'text_4',
        title: 'La Sagesse',
        content: 'La sagesse commence dans l\'émerveillement.',
        signature: 'Socrate',
        createdAt: DateTime.now().subtract(const Duration(days: 2)),
        updatedAt: DateTime.now().subtract(const Duration(days: 2)),
        views: 67,
        shares: 8,
        fontFamily: 'serif',
        fontSize: 22.0,
        textAlign: TextAlign.center,
      ),
      TextOnlyPost(
        id: 'text_5',
        title: 'L\'Amour',
        content: 'L\'amour est la seule force capable de transformer un ennemi en ami.',
        signature: 'Martin Luther King Jr.',
        createdAt: DateTime.now().subtract(const Duration(days: 1)),
        updatedAt: DateTime.now().subtract(const Duration(days: 1)),
        views: 178,
        shares: 34,
        fontFamily: 'sans-serif',
        fontSize: 18.0,
        textAlign: TextAlign.center,
      ),
      TextOnlyPost(
        id: 'text_6',
        title: 'La Liberté',
        content: 'La liberté n\'est rien d\'autre qu\'une chance d\'être meilleur.',
        signature: 'Albert Camus',
        createdAt: DateTime.now().subtract(const Duration(hours: 12)),
        updatedAt: DateTime.now().subtract(const Duration(hours: 12)),
        views: 92,
        shares: 15,
        fontFamily: 'serif',
        fontSize: 19.0,
        textAlign: TextAlign.center,
      ),
      TextOnlyPost(
        id: 'text_7',
        title: 'La Paix',
        content: 'La paix ne peut être maintenue par la force. Elle ne peut être obtenue que par la compréhension.',
        signature: 'Albert Einstein',
        createdAt: DateTime.now().subtract(const Duration(hours: 6)),
        updatedAt: DateTime.now().subtract(const Duration(hours: 6)),
        views: 145,
        shares: 28,
        fontFamily: 'sans-serif',
        fontSize: 17.0,
        textAlign: TextAlign.justify,
      ),
      TextOnlyPost(
        id: 'text_8',
        title: 'L\'Espoir',
        content: 'L\'espoir est un réveil, un lever de soleil de l\'âme.',
        signature: 'Henry David Thoreau',
        createdAt: DateTime.now().subtract(const Duration(hours: 2)),
        updatedAt: DateTime.now().subtract(const Duration(hours: 2)),
        views: 76,
        shares: 11,
        fontFamily: 'serif',
        fontSize: 21.0,
        textAlign: TextAlign.center,
      ),
    ];

    for (final post in textPosts) {
      await _storageService.savePost(post);
    }
  }

  Future<void> _createTextOnImagePosts() async {
    final textOnImagePosts = [
      TextOnImagePost(
        id: 'image_1',
        title: 'Réveil Matinal',
        content: 'Chaque nouveau jour est une nouvelle chance de changer votre vie.',
        signature: 'Anonyme',
        createdAt: DateTime.now().subtract(const Duration(days: 5)),
        updatedAt: DateTime.now().subtract(const Duration(days: 5)),
        views: 189,
        shares: 31,
        predefinedImageId: 'demo_1',
        useDefaultImage: false,
        textColor: Colors.white,
        fontSize: 24.0,
        textAlign: TextAlign.center,
        overlayOpacity: 0.4,
        showSignature: true,
      ),
      TextOnImagePost(
        id: 'image_2',
        title: 'Horizons Infinis',
        content: 'L\'imagination est plus importante que le savoir.',
        signature: 'Albert Einstein',
        createdAt: DateTime.now().subtract(const Duration(days: 4)),
        updatedAt: DateTime.now().subtract(const Duration(days: 4)),
        views: 267,
        shares: 52,
        predefinedImageId: 'demo_2',
        useDefaultImage: false,
        textColor: Colors.white,
        fontSize: 22.0,
        textAlign: TextAlign.center,
        overlayOpacity: 0.3,
        showSignature: true,
      ),
      TextOnImagePost(
        id: 'image_3',
        title: 'Sommet de la Réussite',
        content: 'Le succès est la somme de petits efforts répétés jour après jour.',
        signature: 'Robert Collier',
        createdAt: DateTime.now().subtract(const Duration(days: 3)),
        updatedAt: DateTime.now().subtract(const Duration(days: 3)),
        views: 198,
        shares: 37,
        predefinedImageId: 'demo_3',
        useDefaultImage: false,
        textColor: Colors.white,
        fontSize: 20.0,
        textAlign: TextAlign.center,
        overlayOpacity: 0.5,
        showSignature: true,
      ),
      TextOnImagePost(
        id: 'image_4',
        title: 'Sérénité',
        content: 'La paix vient de l\'intérieur. Ne la cherchez pas à l\'extérieur.',
        signature: 'Bouddha',
        createdAt: DateTime.now().subtract(const Duration(days: 2)),
        updatedAt: DateTime.now().subtract(const Duration(days: 2)),
        views: 156,
        shares: 24,
        predefinedImageId: 'demo_4',
        useDefaultImage: false,
        textColor: Colors.white,
        fontSize: 23.0,
        textAlign: TextAlign.center,
        overlayOpacity: 0.4,
        showSignature: true,
      ),
      TextOnImagePost(
        id: 'image_5',
        title: 'Croissance',
        content: 'Dans la nature, rien n\'est parfait et tout est parfait.',
        signature: 'Alice Walker',
        createdAt: DateTime.now().subtract(const Duration(days: 1)),
        updatedAt: DateTime.now().subtract(const Duration(days: 1)),
        views: 134,
        shares: 19,
        predefinedImageId: 'demo_5',
        useDefaultImage: false,
        textColor: Colors.white,
        fontSize: 21.0,
        textAlign: TextAlign.center,
        overlayOpacity: 0.3,
        showSignature: true,
      ),
      TextOnImagePost(
        id: 'image_6',
        title: 'Fin de Journée',
        content: 'Chaque fin est un nouveau commencement.',
        signature: 'T.S. Eliot',
        createdAt: DateTime.now().subtract(const Duration(hours: 12)),
        updatedAt: DateTime.now().subtract(const Duration(hours: 12)),
        views: 98,
        shares: 16,
        predefinedImageId: 'demo_6',
        useDefaultImage: false,
        textColor: Colors.white,
        fontSize: 22.0,
        textAlign: TextAlign.center,
        overlayOpacity: 0.4,
        showSignature: true,
      ),
      TextOnImagePost(
        id: 'image_7',
        title: 'Abondance',
        content: 'La gratitude transforme ce que nous avons en suffisance.',
        signature: 'Anonyme',
        createdAt: DateTime.now().subtract(const Duration(hours: 6)),
        updatedAt: DateTime.now().subtract(const Duration(hours: 6)),
        views: 167,
        shares: 29,
        predefinedImageId: 'demo_7',
        useDefaultImage: false,
        textColor: Colors.white,
        fontSize: 20.0,
        textAlign: TextAlign.center,
        overlayOpacity: 0.3,
        showSignature: true,
      ),
      TextOnImagePost(
        id: 'image_8',
        title: 'Réflexion',
        content: 'La vie est un miroir qui reflète ce que vous êtes.',
        signature: 'Louise Hay',
        createdAt: DateTime.now().subtract(const Duration(hours: 2)),
        updatedAt: DateTime.now().subtract(const Duration(hours: 2)),
        views: 112,
        shares: 18,
        predefinedImageId: 'demo_8',
        useDefaultImage: false,
        textColor: Colors.white,
        fontSize: 24.0,
        textAlign: TextAlign.center,
        overlayOpacity: 0.4,
        showSignature: true,
      ),
    ];

    for (final post in textOnImagePosts) {
      await _storageService.savePost(post);
    }
  }

  Future<void> _createVideoPosts() async {
    final videoPosts = [
      VideoPost(
        id: 'video_1',
        title: 'La Motivation Quotidienne',
        content: 'Découvrez comment rester motivé chaque jour avec ces conseils pratiques.',
        signature: 'Coach Motivation',
        createdAt: DateTime.now().subtract(const Duration(days: 5)),
        updatedAt: DateTime.now().subtract(const Duration(days: 5)),
        views: 456,
        shares: 78,
        downloads: 23,
        videoUrl: 'https://sample-videos.com/zip/10/mp4/SampleVideo_1280x720_1mb.mp4',
        thumbnailUrl: 'https://via.placeholder.com/320x180/FF5611/FFFFFF?text=Motivation',
        duration: const Duration(minutes: 3, seconds: 45),
        description: 'Une vidéo inspirante pour commencer votre journée avec motivation.',
      ),
      VideoPost(
        id: 'video_2',
        title: 'Méditation Guidée',
        content: 'Séance de méditation de 10 minutes pour retrouver la paix intérieure.',
        signature: 'Maître Zen',
        createdAt: DateTime.now().subtract(const Duration(days: 4)),
        updatedAt: DateTime.now().subtract(const Duration(days: 4)),
        views: 389,
        shares: 65,
        downloads: 18,
        videoUrl: 'https://sample-videos.com/zip/10/mp4/SampleVideo_1280x720_2mb.mp4',
        thumbnailUrl: 'https://via.placeholder.com/320x180/4CAF50/FFFFFF?text=Méditation',
        duration: const Duration(minutes: 10),
        description: 'Méditation guidée pour la relaxation et la sérénité.',
      ),
      VideoPost(
        id: 'video_3',
        title: 'Citations Inspirantes',
        content: 'Les plus belles citations de grands penseurs pour vous inspirer.',
        signature: 'Bibliothèque de Sagesse',
        createdAt: DateTime.now().subtract(const Duration(days: 3)),
        updatedAt: DateTime.now().subtract(const Duration(days: 3)),
        views: 523,
        shares: 89,
        downloads: 34,
        videoUrl: 'https://sample-videos.com/zip/10/mp4/SampleVideo_1280x720_5mb.mp4',
        thumbnailUrl: 'https://via.placeholder.com/320x180/2196F3/FFFFFF?text=Citations',
        duration: const Duration(minutes: 5, seconds: 30),
        description: 'Collection de citations inspirantes avec de belles images.',
      ),
      VideoPost(
        id: 'video_4',
        title: 'Techniques de Respiration',
        content: 'Apprenez des techniques de respiration pour gérer le stress.',
        signature: 'Expert Bien-être',
        createdAt: DateTime.now().subtract(const Duration(days: 2)),
        updatedAt: DateTime.now().subtract(const Duration(days: 2)),
        views: 267,
        shares: 42,
        downloads: 15,
        videoUrl: 'https://sample-videos.com/zip/10/mp4/SampleVideo_1280x720_1mb.mp4',
        thumbnailUrl: 'https://via.placeholder.com/320x180/9C27B0/FFFFFF?text=Respiration',
        duration: const Duration(minutes: 7, seconds: 15),
        description: 'Techniques simples de respiration pour la relaxation.',
      ),
      VideoPost(
        id: 'video_5',
        title: 'Pensée Positive',
        content: 'Comment cultiver la pensée positive dans votre vie quotidienne.',
        signature: 'Coach Positif',
        createdAt: DateTime.now().subtract(const Duration(days: 1)),
        updatedAt: DateTime.now().subtract(const Duration(days: 1)),
        views: 334,
        shares: 56,
        downloads: 21,
        videoUrl: 'https://sample-videos.com/zip/10/mp4/SampleVideo_1280x720_2mb.mp4',
        thumbnailUrl: 'https://via.placeholder.com/320x180/FF9800/FFFFFF?text=Positif',
        duration: const Duration(minutes: 4, seconds: 20),
        description: 'Guide pratique pour développer une attitude positive.',
      ),
      VideoPost(
        id: 'video_6',
        title: 'Réflexion du Soir',
        content: 'Moment de réflexion pour terminer votre journée en beauté.',
        signature: 'Guide Spirituel',
        createdAt: DateTime.now().subtract(const Duration(hours: 6)),
        updatedAt: DateTime.now().subtract(const Duration(hours: 6)),
        views: 198,
        shares: 33,
        downloads: 12,
        videoUrl: 'https://sample-videos.com/zip/10/mp4/SampleVideo_1280x720_1mb.mp4',
        thumbnailUrl: 'https://via.placeholder.com/320x180/607D8B/FFFFFF?text=Réflexion',
        duration: const Duration(minutes: 6, seconds: 45),
        description: 'Réflexion apaisante pour une fin de journée sereine.',
      ),
    ];

    for (final post in videoPosts) {
      await _storageService.savePost(post);
    }
  }

  Future<void> _createMixPosts() async {
    final mixPosts = [
      MixPost(
        id: 'mix_1',
        title: 'Motivation & Méditation',
        content: 'Combinez motivation et méditation pour une journée parfaite.',
        signature: 'Guide Complet',
        createdAt: DateTime.now().subtract(const Duration(days: 4)),
        updatedAt: DateTime.now().subtract(const Duration(days: 4)),
        views: 289,
        shares: 47,
        downloads: 16,
        textPost: TextOnlyPost(
          id: 'mix_text_1',
          title: 'Citation du Jour',
          content: 'La méditation n\'est pas une évasion, mais une rencontre sereine avec la réalité.',
          signature: 'Thich Nhat Hanh',
          createdAt: DateTime.now().subtract(const Duration(days: 4)),
          updatedAt: DateTime.now().subtract(const Duration(days: 4)),
          fontFamily: 'serif',
          fontSize: 18.0,
          textAlign: TextAlign.center,
        ),
        videoPost: VideoPost(
          id: 'mix_video_1',
          title: 'Méditation Guidée',
          content: 'Séance de méditation de 5 minutes.',
          signature: 'Maître Zen',
          createdAt: DateTime.now().subtract(const Duration(days: 4)),
          updatedAt: DateTime.now().subtract(const Duration(days: 4)),
          videoUrl: 'https://sample-videos.com/zip/10/mp4/SampleVideo_1280x720_1mb.mp4',
          thumbnailUrl: 'https://via.placeholder.com/320x180/4CAF50/FFFFFF?text=Méditation',
          duration: const Duration(minutes: 5),
        ),
        description: 'Commencez par la citation inspirante, puis pratiquez la méditation.',
      ),
      MixPost(
        id: 'mix_2',
        title: 'Réflexion & Relaxation',
        content: 'Un moment de réflexion suivi d\'une séance de relaxation.',
        signature: 'Bien-être Total',
        createdAt: DateTime.now().subtract(const Duration(days: 2)),
        updatedAt: DateTime.now().subtract(const Duration(days: 2)),
        views: 156,
        shares: 28,
        downloads: 9,
        textPost: TextOnlyPost(
          id: 'mix_text_2',
          title: 'Pensée du Jour',
          content: 'La relaxation est la clé de la créativité et de la productivité.',
          signature: 'Anonyme',
          createdAt: DateTime.now().subtract(const Duration(days: 2)),
          updatedAt: DateTime.now().subtract(const Duration(days: 2)),
          fontFamily: 'sans-serif',
          fontSize: 19.0,
          textAlign: TextAlign.center,
        ),
        videoPost: VideoPost(
          id: 'mix_video_2',
          title: 'Relaxation Profonde',
          content: 'Techniques de relaxation pour le corps et l\'esprit.',
          signature: 'Thérapeute',
          createdAt: DateTime.now().subtract(const Duration(days: 2)),
          updatedAt: DateTime.now().subtract(const Duration(days: 2)),
          videoUrl: 'https://sample-videos.com/zip/10/mp4/SampleVideo_1280x720_2mb.mp4',
          thumbnailUrl: 'https://via.placeholder.com/320x180/9C27B0/FFFFFF?text=Relaxation',
          duration: const Duration(minutes: 8),
        ),
        description: 'Réfléchissez sur cette pensée, puis détendez-vous avec la vidéo.',
      ),
    ];

    for (final post in mixPosts) {
      await _storageService.savePost(post);
    }
  }
}
