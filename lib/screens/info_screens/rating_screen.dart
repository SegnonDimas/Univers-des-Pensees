import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../utils/app_colors.dart';
import '../../services/storage_service.dart';

class RatingScreen extends StatefulWidget {
  const RatingScreen({super.key});

  @override
  State<RatingScreen> createState() => _RatingScreenState();
}

class _RatingScreenState extends State<RatingScreen> {
  final StorageService _storageService = StorageService.instance;
  final TextEditingController _commentController = TextEditingController();
  
  int _rating = 0;
  bool _isSubmitting = false;
  bool _hasRated = false;

  @override
  void initState() {
    super.initState();
    _checkExistingRating();
  }

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _checkExistingRating() async {
    final existingRating = await _storageService.getAppRating();
    if (existingRating != null) {
      setState(() {
        _rating = existingRating.round();
        _hasRated = true;
      });
    }
  }

  Future<void> _submitRating() async {
    if (_rating == 0) {
      _showErrorSnackBar('Veuillez sélectionner une note');
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    try {
      // Sauvegarder la note
      await _storageService.setAppRating(_rating.toDouble());
      
      // Vibration de succès
      HapticFeedback.lightImpact();
      
      setState(() {
        _hasRated = true;
        _isSubmitting = false;
      });
      
      _showSuccessSnackBar('Merci pour votre évaluation !');
      
      // Optionnel : envoyer vers l'App Store/Play Store
      _showStoreRatingDialog();
      
    } catch (e) {
      setState(() {
        _isSubmitting = false;
      });
      _showErrorSnackBar('Erreur lors de la sauvegarde');
    }
  }

  void _showStoreRatingDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Évaluer sur le Store'),
        content: const Text(
          'Voulez-vous également évaluer l\'application sur l\'App Store ou Google Play Store ?'
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Plus tard'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              // Ici vous pourriez ouvrir le store
              _showErrorSnackBar('Fonctionnalité à implémenter');
            },
            child: const Text('Évaluer'),
          ),
        ],
      ),
    );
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
      appBar: AppBar(
        title: const Text('Noter l\'Application'),
        backgroundColor: AppColors.primary,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Message d'introduction
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppColors.primary.withOpacity(0.1),
                    AppColors.primaryLight.withOpacity(0.05),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: AppColors.primary.withOpacity(0.2),
                  width: 1,
                ),
              ),
              child: Column(
                children: [
                  Icon(
                    Icons.star,
                    color: AppColors.primary,
                    size: 48,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Votre Avis Compte',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      color: AppColors.getTextPrimaryColor(context),
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Aidez-nous à améliorer l\'application en partageant votre expérience.',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: AppColors.getTextSecondaryColor(context),
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 32),
            
            // Étoiles de notation
            if (!_hasRated) ...[
              Text(
                'Comment évaluez-vous l\'application ?',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: AppColors.getTextPrimaryColor(context),
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              
              const SizedBox(height: 24),
              
              // Widget d'étoiles
              _buildStarRating(),
              
              const SizedBox(height: 16),
              
              // Texte de la note
              Text(
                _getRatingText(),
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w600,
                ),
                textAlign: TextAlign.center,
              ),
              
              const SizedBox(height: 32),
              
              // Commentaire optionnel
              Text(
                'Commentaire (optionnel)',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: AppColors.getTextPrimaryColor(context),
                  fontWeight: FontWeight.bold,
                ),
              ),
              
              const SizedBox(height: 12),
              
              TextField(
                controller: _commentController,
                maxLines: 4,
                decoration: InputDecoration(
                  hintText: 'Partagez votre expérience, suggestions ou commentaires...',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: AppColors.border),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: AppColors.primary),
                  ),
                  filled: true,
                  fillColor: AppColors.getSurfaceColor(context),
                ),
              ),
              
              const SizedBox(height: 32),
              
              // Bouton de soumission
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _isSubmitting ? null : _submitRating,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: AppColors.textOnPrimary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 2,
                  ),
                  child: _isSubmitting
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(AppColors.textOnPrimary),
                          ),
                        )
                      : const Text(
                          'Soumettre l\'Évaluation',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                ),
              ),
            ] else ...[
              // Message de remerciement
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: AppColors.success.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: AppColors.success.withOpacity(0.3),
                    width: 1,
                  ),
                ),
                child: Column(
                  children: [
                    Icon(
                      Icons.check_circle,
                      color: AppColors.success,
                      size: 64,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Merci pour votre évaluation !',
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        color: AppColors.success,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Votre note : $_rating/5 étoiles',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: AppColors.getTextSecondaryColor(context),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Votre avis nous aide à améliorer l\'application pour tous les utilisateurs.',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.getTextSecondaryColor(context),
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ],
            
            const SizedBox(height: 32),
            
            // Informations sur l'évaluation
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.info.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppColors.info.withOpacity(0.3),
                  width: 1,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.info_outline,
                        color: AppColors.info,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'À propos de l\'évaluation',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: AppColors.info,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    '• Votre évaluation est anonyme et privée\n'
                    '• Elle nous aide à améliorer l\'application\n'
                    '• Vous pouvez modifier votre note à tout moment\n'
                    '• Les commentaires sont optionnels',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.getTextSecondaryColor(context),
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStarRating() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(5, (index) {
        return GestureDetector(
          onTap: () {
            setState(() {
              _rating = index + 1;
            });
            HapticFeedback.selectionClick();
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Icon(
              index < _rating ? Icons.star : Icons.star_border,
              size: 48,
              color: index < _rating ? AppColors.starFilled : AppColors.starEmpty,
            ),
          ),
        );
      }),
    );
  }

  String _getRatingText() {
    switch (_rating) {
      case 1:
        return 'Très décevant';
      case 2:
        return 'Décevant';
      case 3:
        return 'Correct';
      case 4:
        return 'Bien';
      case 5:
        return 'Excellent';
      default:
        return 'Sélectionnez une note';
    }
  }
}
