import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../utils/app_colors.dart';
import '../models/text_on_image_post.dart';
import '../models/predefined_image.dart';
import '../services/storage_service.dart';

class TextOnImageCard extends StatefulWidget {
  final TextOnImagePost post;
  final VoidCallback onToggleFavorite;
  final VoidCallback onShare;

  const TextOnImageCard({
    super.key,
    required this.post,
    required this.onToggleFavorite,
    required this.onShare,
  });

  @override
  State<TextOnImageCard> createState() => _TextOnImageCardState();
}

class _TextOnImageCardState extends State<TextOnImageCard> {
  bool _isFavorite = false;
  PredefinedImage? _backgroundImage;

  @override
  void initState() {
    super.initState();
    _checkFavoriteStatus();
    _loadBackgroundImage();
  }

  Future<void> _checkFavoriteStatus() async {
    final storageService = StorageService.instance;
    final isFavorite = await storageService.isFavorite(widget.post.id);
    setState(() {
      _isFavorite = isFavorite;
    });
  }

  Future<void> _loadBackgroundImage() async {
    final storageService = StorageService.instance;
    final images = await storageService.getPredefinedImages();
    
    if (widget.post.predefinedImageId != null) {
      // Charger l'image prédéfinie spécifiée
      final image = images.firstWhere(
        (img) => img.id == widget.post.predefinedImageId,
        orElse: () => images.first, // Fallback vers la première image
      );
      setState(() {
        _backgroundImage = image;
      });
    } else if (images.isNotEmpty) {
      // Utiliser la première image comme image par défaut
      setState(() {
        _backgroundImage = images.first;
      });
    }
  }

  void _showImageFullScreen() {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        child: Stack(
          children: [
            // Image en plein écran
            Center(
              child: Container(
                constraints: BoxConstraints(
                  maxWidth: MediaQuery.of(context).size.width * 0.9,
                  maxHeight: MediaQuery.of(context).size.height * 0.8,
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: _buildImageWidget(),
                ),
              ),
            ),
            
            // Bouton fermer
            Positioned(
              top: 40,
              right: 20,
              child: IconButton(
                icon: const Icon(
                  Icons.close,
                  color: Colors.white,
                  size: 30,
                ),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImageWidget() {
    if (widget.post.imagePath != null) {
      // Image personnalisée
      return _buildImageFromPath(widget.post.imagePath!);
    } else if (_backgroundImage != null) {
      // Image prédéfinie
      return _buildImageFromPath(_backgroundImage!.assetPath);
    } else {
      // Image par défaut
      return _buildPlaceholderImage();
    }
  }

  Widget _buildImageFromPath(String path) {
    if (path.toLowerCase().endsWith('.svg')) {
      // Image SVG
      return SvgPicture.asset(
        path,
        fit: BoxFit.cover,
        placeholderBuilder: (context) => _buildPlaceholderImage(),
      );
    } else {
      // Image classique (PNG, JPG, etc.)
      return Image.asset(
        path,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return _buildPlaceholderImage();
        },
      );
    }
  }

  Widget _buildPlaceholderImage() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.primary.withOpacity(0.1),
            AppColors.primary.withOpacity(0.05),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.format_quote,
              size: 48,
              color: AppColors.primary,
            ),
            const SizedBox(height: 8),
            Text(
              'Citation Inspirante',
              style: TextStyle(
                color: AppColors.primary,
                fontSize: 16,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Image avec texte
          GestureDetector(
            onTap: _showImageFullScreen,
            child: Container(
              height: 250,
              width: double.infinity,
              decoration: BoxDecoration(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                color: AppColors.surfaceVariant,
              ),
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                child: Stack(
                  children: [
                    // Image de fond
                    Positioned.fill(
                      child: _buildImageWidget(),
                    ),
                    
                    // Overlay
                    if (widget.post.overlayOpacity > 0)
                      Positioned.fill(
                        child: Container(
                          color: Colors.black.withOpacity(widget.post.overlayOpacity),
                        ),
                      ),
                    
                    // Texte
                    Positioned.fill(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            // Titre
                            Text(
                              widget.post.title,
                              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                color: widget.post.textColor ?? AppColors.getTextPrimaryColor(context),
                                fontWeight: FontWeight.bold,
                                fontSize: widget.post.fontSize,
                                shadows: [
                                  Shadow(
                                    color: Colors.black.withOpacity(0.5),
                                    blurRadius: 4,
                                    offset: const Offset(1, 1),
                                  ),
                                ],
                              ),
                              textAlign: widget.post.textAlign,
                            ),
                            
                            const SizedBox(height: 12),
                            
                            // Contenu
                            Text(
                              widget.post.content,
                              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                color: widget.post.textColor ?? AppColors.getTextPrimaryColor(context),
                                fontSize: widget.post.fontSize - 4,
                                height: 1.4,
                                shadows: [
                                  Shadow(
                                    color: Colors.black.withOpacity(0.5),
                                    blurRadius: 4,
                                    offset: const Offset(1, 1),
                                  ),
                                ],
                              ),
                              textAlign: widget.post.textAlign,
                              maxLines: 4,
                              overflow: TextOverflow.ellipsis,
                            ),
                            
                            // Signature
                            if (widget.post.signature != null && widget.post.showSignature) ...[
                              const SizedBox(height: 12),
                              Text(
                                '- ${widget.post.signature}',
                                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  color: (widget.post.textColor ?? AppColors.getTextPrimaryColor(context)).withOpacity(0.9),
                                  fontStyle: FontStyle.italic,
                                  fontSize: widget.post.fontSize - 6,
                                  shadows: [
                                    Shadow(
                                      color: Colors.black.withOpacity(0.5),
                                      blurRadius: 4,
                                      offset: const Offset(1, 1),
                                    ),
                                  ],
                                ),
                                textAlign: widget.post.textAlign,
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                    
                    // Icône d'agrandissement
                    Positioned(
                      top: 12,
                      right: 12,
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.5),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Icon(
                          Icons.zoom_in,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          
          // Contenu de la carte
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Statistiques et actions
                Row(
                  children: [
                    // Statistiques
                    Expanded(
                      child: Row(
                        children: [
                          Icon(
                            Icons.visibility,
                            size: 16,
                            color: AppColors.textSecondary,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${widget.post.views}',
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Icon(
                            Icons.share,
                            size: 16,
                            color: AppColors.textSecondary,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${widget.post.shares}',
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    
                    // Actions
                    Row(
                      children: [
                        IconButton(
                          icon: Icon(
                            _isFavorite ? Icons.favorite : Icons.favorite_border,
                            color: _isFavorite ? AppColors.favorite : AppColors.textSecondary,
                          ),
                          onPressed: () {
                            setState(() {
                              _isFavorite = !_isFavorite;
                            });
                            widget.onToggleFavorite();
                          },
                        ),
                        IconButton(
                          icon: Icon(
                            Icons.share,
                            color: AppColors.textSecondary,
                          ),
                          onPressed: widget.onShare,
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
