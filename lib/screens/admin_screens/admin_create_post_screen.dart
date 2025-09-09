import 'dart:io';
import 'package:flutter/material.dart';
import '../../utils/app_colors.dart';
import '../../models/post.dart';
import '../../models/text_only_post.dart';
import '../../models/text_on_image_post.dart';
import '../../models/video_post.dart';
import '../../models/mix_post.dart';
import '../../services/admin_service.dart';
import '../../services/storage_service.dart';
import '../../widgets/media_selector_widget.dart';
import '../../widgets/gradient_app_bar.dart';
import '../../widgets/gradient_button.dart';

class AdminCreatePostScreen extends StatefulWidget {
  const AdminCreatePostScreen({super.key});

  @override
  State<AdminCreatePostScreen> createState() => _AdminCreatePostScreenState();
}

class _AdminCreatePostScreenState extends State<AdminCreatePostScreen> {
  final AdminService _adminService = AdminService.instance;
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  
  PostType _selectedType = PostType.textOnly;
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _contentController = TextEditingController();
  final TextEditingController _signatureController = TextEditingController();
  
  // Variables pour la sélection de médias
  File? _selectedImageFile;
  String? _selectedImageAsset;
  File? _selectedVideoFile;
  String? _selectedVideoAsset;
  List<String> _predefinedImages = [];
  List<String> _predefinedVideos = [];
  
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadPredefinedAssets();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    _signatureController.dispose();
    super.dispose();
  }

  Future<void> _loadPredefinedAssets() async {
    final storageService = StorageService.instance;
    final predefinedImages = await storageService.getPredefinedImages();
    
    setState(() {
      _predefinedImages = predefinedImages.map((img) => img.assetPath).toList();
      // Pour l'instant, pas de vidéos prédéfinies
      _predefinedVideos = [];
    });
  }

  Future<void> _createPost() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final postId = _adminService.generatePostId();
      final now = DateTime.now();
      
      Post newPost;
      
      switch (_selectedType) {
        case PostType.textOnly:
          newPost = TextOnlyPost(
            id: postId,
            title: _titleController.text.trim(),
            content: _contentController.text.trim(),
            signature: _signatureController.text.trim().isEmpty 
                ? null 
                : _signatureController.text.trim(),
            createdAt: now,
            updatedAt: now,
          );
          break;
        case PostType.textOnImage:
          newPost = TextOnImagePost(
            id: postId,
            title: _titleController.text.trim(),
            content: _contentController.text.trim(),
            signature: _signatureController.text.trim().isEmpty 
                ? null 
                : _signatureController.text.trim(),
            imagePath: _selectedImageAsset ?? 'assets/images/default_background.svg',
            createdAt: now,
            updatedAt: now,
          );
          break;
        case PostType.video:
          newPost = VideoPost(
            id: postId,
            title: _titleController.text.trim(),
            content: _contentController.text.trim(),
            signature: _signatureController.text.trim().isEmpty 
                ? null 
                : _signatureController.text.trim(),
            videoUrl: _selectedVideoFile?.path ?? 'https://example.com/default_video.mp4',
            createdAt: now,
            updatedAt: now,
          );
          break;
        case PostType.mix:
          newPost = MixPost(
            id: postId,
            title: _titleController.text.trim(),
            content: _contentController.text.trim(),
            signature: _signatureController.text.trim().isEmpty 
                ? null 
                : _signatureController.text.trim(),
            createdAt: now,
            updatedAt: now,
          );
          break;
      }

      await _adminService.createPost(newPost);
      
      _showSuccessSnackBar('Post créé avec succès');
      Navigator.of(context).pop(true);
      
    } catch (e) {
      _showErrorSnackBar('Erreur lors de la création: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppColors.error,
      ),
    );
  }

  void _showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppColors.success,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: GradientAppBar(
        title: 'Créer un Post',
        actions: [
          GradientButton(
            text: 'Créer',
            onPressed: _isLoading ? null : _createPost,
            isLoading: _isLoading,
            width: 100,
            height: 40,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Sélection du type
              Text(
                'Type de Post',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: AppColors.getTextPrimaryColor(context),
                  fontWeight: FontWeight.bold,
                ),
              ),
              
              const SizedBox(height: 12),
              
              Wrap(
                spacing: 8,
                children: PostType.values.map((type) {
                  return ChoiceChip(
                    label: Text(_getTypeLabel(type)),
                    selected: _selectedType == type,
                    onSelected: (selected) {
                      if (selected) {
                        setState(() {
                          _selectedType = type;
                        });
                      }
                    },
                    selectedColor: AppColors.primary.withOpacity(0.2),
                    checkmarkColor: AppColors.primary,
                  );
                }).toList(),
              ),
              
              const SizedBox(height: 24),
              
              // Titre
              TextFormField(
                controller: _titleController,
                decoration: InputDecoration(
                  labelText: 'Titre *',
                  hintText: 'Entrez le titre du post',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  prefixIcon: const Icon(Icons.title),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Le titre est obligatoire';
                  }
                  return null;
                },
              ),
              
              const SizedBox(height: 16),
              
              // Contenu
              TextFormField(
                controller: _contentController,
                maxLines: 5,
                decoration: InputDecoration(
                  labelText: 'Contenu *',
                  hintText: 'Entrez le contenu du post',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  prefixIcon: const Icon(Icons.text_fields),
                  alignLabelWithHint: true,
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Le contenu est obligatoire';
                  }
                  return null;
                },
              ),
              
              const SizedBox(height: 16),
              
              // Signature
              TextFormField(
                controller: _signatureController,
                decoration: InputDecoration(
                  labelText: 'Signature (optionnel)',
                  hintText: 'Ex: Nom de l\'auteur',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  prefixIcon: const Icon(Icons.person),
                ),
              ),
              
              const SizedBox(height: 24),
              
              // Informations selon le type
              _buildTypeSpecificInfo(),
              
              const SizedBox(height: 32),
              
              // Bouton de création
              GradientButton(
                text: 'Créer le Post',
                onPressed: _isLoading ? null : _createPost,
                isLoading: _isLoading,
                width: double.infinity,
                height: 50,
                icon: Icons.add,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTypeSpecificInfo() {
    switch (_selectedType) {
      case PostType.textOnly:
        return _buildTextOnlyInfo();
      case PostType.textOnImage:
        return _buildTextOnImageInfo();
      case PostType.video:
        return _buildVideoInfo();
      case PostType.mix:
        return _buildMixInfo();
    }
  }

  Widget _buildTextOnlyInfo() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.primary.withOpacity(0.3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.text_fields,
                color: AppColors.primary,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                'Post Texte Simple',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Un post avec du texte uniquement. Vous pourrez personnaliser la police, la taille et les couleurs lors de l\'édition.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppColors.getTextSecondaryColor(context),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextOnImageInfo() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.primary.withOpacity(0.3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.image,
                color: AppColors.primary,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                'Post Texte sur Image',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Un post avec du texte superposé sur une image. Choisissez une image ci-dessous ou utilisez l\'image par défaut.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppColors.getTextSecondaryColor(context),
            ),
          ),
          const SizedBox(height: 16),
          MediaSelectorWidget(
            selectedFile: _selectedImageFile,
            selectedAssetPath: _selectedImageAsset,
            label: 'Image de fond',
            hint: 'Sélectionnez une image pour votre post',
            isVideo: false,
            onFileSelected: (file) {
              setState(() {
                _selectedImageFile = file;
              });
            },
            onAssetSelected: (asset) {
              setState(() {
                _selectedImageAsset = asset;
              });
            },
            predefinedAssets: _predefinedImages,
          ),
        ],
      ),
    );
  }

  Widget _buildVideoInfo() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.primary.withOpacity(0.3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.play_circle_filled,
                color: AppColors.primary,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                'Post Vidéo',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Un post avec une vidéo. Sélectionnez une vidéo ci-dessous ou utilisez une vidéo par défaut.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppColors.getTextSecondaryColor(context),
            ),
          ),
          const SizedBox(height: 16),
          MediaSelectorWidget(
            selectedFile: _selectedVideoFile,
            selectedAssetPath: _selectedVideoAsset,
            label: 'Vidéo',
            hint: 'Sélectionnez une vidéo pour votre post',
            isVideo: true,
            onFileSelected: (file) {
              setState(() {
                _selectedVideoFile = file;
              });
            },
            onAssetSelected: (asset) {
              setState(() {
                _selectedVideoAsset = asset;
              });
            },
            predefinedAssets: _predefinedVideos,
          ),
        ],
      ),
    );
  }

  Widget _buildMixInfo() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.primary.withOpacity(0.3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                        Icons.merge,
                color: AppColors.primary,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                'Post Mixte',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Un post combinant du texte et une vidéo. Vous pourrez associer un post texte et un post vidéo lors de l\'édition.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppColors.getTextSecondaryColor(context),
            ),
          ),
        ],
      ),
    );
  }

  String _getTypeLabel(PostType type) {
    switch (type) {
      case PostType.textOnly:
        return 'Texte Simple';
      case PostType.textOnImage:
        return 'Texte sur Image';
      case PostType.video:
        return 'Vidéo';
      case PostType.mix:
        return 'Mixte';
    }
  }
}
