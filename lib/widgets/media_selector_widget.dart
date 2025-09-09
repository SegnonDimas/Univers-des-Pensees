import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../utils/app_colors.dart';
import '../services/media_picker_service.dart';

class MediaSelectorWidget extends StatelessWidget {
  final File? selectedFile;
  final String? selectedAssetPath;
  final String label;
  final String? hint;
  final bool isVideo;
  final Function(File?) onFileSelected;
  final Function(String?) onAssetSelected;
  final List<String> predefinedAssets;

  const MediaSelectorWidget({
    super.key,
    required this.selectedFile,
    required this.selectedAssetPath,
    required this.label,
    required this.onFileSelected,
    required this.onAssetSelected,
    required this.predefinedAssets,
    this.hint,
    this.isVideo = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            color: AppColors.getTextPrimaryColor(context),
            fontWeight: FontWeight.bold,
          ),
        ),
        
        if (hint != null) ...[
          const SizedBox(height: 4),
          Text(
            hint!,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: AppColors.getTextSecondaryColor(context),
            ),
          ),
        ],
        
        const SizedBox(height: 12),
        
        // Aperçu du fichier sélectionné
        if (selectedFile != null || selectedAssetPath != null) ...[
          Container(
            width: double.infinity,
            height: 200,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: AppColors.border,
                width: 1,
              ),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: _buildPreview(context),
            ),
          ),
          const SizedBox(height: 12),
        ],
        
        // Boutons de sélection
        Row(
          children: [
            Expanded(
              child: ElevatedButton.icon(
                onPressed: () => _showMediaPicker(context),
                icon: Icon(isVideo ? Icons.videocam : Icons.photo_camera),
                label: Text(isVideo ? 'Sélectionner Vidéo' : 'Sélectionner Image'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: AppColors.textOnPrimary,
                ),
              ),
            ),
            
            const SizedBox(width: 12),
            
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => _showPredefinedAssets(context),
                icon: const Icon(Icons.image),
                label: const Text('Images Prédéfinies'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.primary,
                  side: BorderSide(color: AppColors.primary),
                ),
              ),
            ),
          ],
        ),
        
        // Bouton pour utiliser l'image par défaut
        const SizedBox(height: 8),
        
        SizedBox(
          width: double.infinity,
          child: TextButton.icon(
            onPressed: () {
              onFileSelected(null);
              onAssetSelected(null);
            },
            icon: const Icon(Icons.image_not_supported),
            label: const Text('Utiliser l\'image par défaut'),
            style: TextButton.styleFrom(
              foregroundColor: AppColors.getTextSecondaryColor(context),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPreview(BuildContext context) {
    if (selectedFile != null) {
      if (isVideo) {
        return Stack(
          fit: StackFit.expand,
          children: [
            Container(
              color: AppColors.getSurfaceVariantColor(context),
              child: const Icon(
                Icons.play_circle_outline,
                size: 64,
                color: AppColors.primary,
              ),
            ),
            Positioned(
              bottom: 8,
              left: 8,
              right: 8,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.black54,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  selectedFile!.path.split('/').last,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ],
        );
      } else {
        return Image.file(
          selectedFile!,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            return Container(
              color: AppColors.getSurfaceVariantColor(context),
              child: const Icon(
                Icons.broken_image,
                size: 64,
                color: AppColors.error,
              ),
            );
          },
        );
      }
    } else if (selectedAssetPath != null) {
      if (selectedAssetPath!.endsWith('.svg')) {
        return Container(
          color: AppColors.getSurfaceVariantColor(context),
          child: const Icon(
            Icons.image,
            size: 64,
            color: AppColors.primary,
          ),
        );
      } else {
        return Image.asset(
          selectedAssetPath!,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            return Container(
              color: AppColors.getSurfaceVariantColor(context),
              child: const Icon(
                Icons.broken_image,
                size: 64,
                color: AppColors.error,
              ),
            );
          },
        );
      }
    }
    
    return Container(
      color: AppColors.getSurfaceVariantColor(context),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            isVideo ? Icons.videocam_outlined : Icons.image_outlined,
            size: 64,
            color: AppColors.getTextSecondaryColor(context),
          ),
          const SizedBox(height: 8),
          Text(
            isVideo ? 'Aucune vidéo sélectionnée' : 'Aucune image sélectionnée',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppColors.getTextSecondaryColor(context),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _showMediaPicker(BuildContext context) async {
    final file = isVideo 
        ? await MediaPickerService.instance.showVideoPickerDialog(context)
        : await MediaPickerService.instance.showImagePickerDialog(context);
    
    if (file != null) {
      onFileSelected(file);
      onAssetSelected(null); // Effacer la sélection d'asset
    }
  }

  Future<void> _showPredefinedAssets(BuildContext context) async {
    if (predefinedAssets.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isVideo 
                ? 'Aucune vidéo prédéfinie disponible'
                : 'Aucune image prédéfinie disponible',
          ),
          backgroundColor: AppColors.warning,
        ),
      );
      return;
    }

    await showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Sélectionner ${isVideo ? 'une vidéo' : 'une image'} prédéfinie'),
          content: SizedBox(
            width: double.maxFinite,
            height: 400,
            child: GridView.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
              ),
              itemCount: predefinedAssets.length,
              itemBuilder: (context, index) {
                final asset = predefinedAssets[index];
                final isSelected = selectedAssetPath == asset;
                
                return GestureDetector(
                  onTap: () {
                    onAssetSelected(asset);
                    onFileSelected(null); // Effacer la sélection de fichier
                    Navigator.of(context).pop();
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: isSelected ? AppColors.primary : AppColors.border,
                        width: isSelected ? 2 : 1,
                      ),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: asset.endsWith('.svg')
                          ? SvgPicture.asset(
                              asset,
                              fit: BoxFit.cover,
                              placeholderBuilder: (context) => Container(
                                color: AppColors.getSurfaceVariantColor(context),
                                child: const Icon(
                                  Icons.image,
                                  size: 32,
                                  color: AppColors.primary,
                                ),
                              ),
                            )
                          : Image.asset(
                              asset,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return Container(
                                  color: AppColors.getSurfaceVariantColor(context),
                                  child: const Icon(
                                    Icons.broken_image,
                                    size: 32,
                                    color: AppColors.error,
                                  ),
                                );
                              },
                            ),
                    ),
                  ),
                );
              },
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Annuler'),
            ),
          ],
        );
      },
    );
  }
}
