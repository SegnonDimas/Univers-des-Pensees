import 'package:flutter/material.dart';
import '../../utils/app_colors.dart';
import '../../models/post.dart';
import '../../services/admin_service.dart';

class AdminEditPostScreen extends StatefulWidget {
  final Post post;

  const AdminEditPostScreen({
    super.key,
    required this.post,
  });

  @override
  State<AdminEditPostScreen> createState() => _AdminEditPostScreenState();
}

class _AdminEditPostScreenState extends State<AdminEditPostScreen> {
  final AdminService _adminService = AdminService.instance;
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _contentController = TextEditingController();
  final TextEditingController _signatureController = TextEditingController();
  
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _initializeFields();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    _signatureController.dispose();
    super.dispose();
  }

  void _initializeFields() {
    _titleController.text = widget.post.title;
    _contentController.text = widget.post.content;
    _signatureController.text = widget.post.signature ?? '';
  }

  Future<void> _updatePost() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final updatedPost = widget.post.copyWith(
        title: _titleController.text.trim(),
        content: _contentController.text.trim(),
        signature: _signatureController.text.trim().isEmpty 
            ? null 
            : _signatureController.text.trim(),
        updatedAt: DateTime.now(),
      );

      await _adminService.updatePost(updatedPost);
      
      _showSuccessSnackBar('Post mis à jour avec succès');
      Navigator.of(context).pop(true);
      
    } catch (e) {
      _showErrorSnackBar('Erreur lors de la mise à jour: $e');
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
      appBar: AppBar(
        title: const Text('Modifier le Post'),
        backgroundColor: AppColors.primary,
        actions: [
          TextButton(
            onPressed: _isLoading ? null : _updatePost,
            child: Text(
              'Sauvegarder',
              style: TextStyle(
                color: _isLoading ? Colors.grey : Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Informations du post
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: _getPostTypeColor(widget.post.type).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: _getPostTypeColor(widget.post.type).withOpacity(0.3),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      _getPostTypeIcon(widget.post.type),
                      color: _getPostTypeColor(widget.post.type),
                      size: 24,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _getTypeLabel(widget.post.type),
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              color: _getPostTypeColor(widget.post.type),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            'Créé le ${_formatDate(widget.post.createdAt)}',
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppColors.getTextSecondaryColor(context),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: widget.post.isPublished ? AppColors.success : AppColors.warning,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        widget.post.isPublished ? 'Publié' : 'Brouillon',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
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
              
              // Statistiques
              _buildStatisticsCard(),
              
              const SizedBox(height: 32),
              
              // Bouton de mise à jour
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _updatePost,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: AppColors.textOnPrimary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(AppColors.textOnPrimary),
                          ),
                        )
                      : const Text(
                          'Mettre à Jour',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatisticsCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.border,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Statistiques',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: AppColors.getTextPrimaryColor(context),
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildStatItem(
                  'Vues',
                  '${widget.post.views}',
                  Icons.visibility,
                  AppColors.info,
                ),
              ),
              Expanded(
                child: _buildStatItem(
                  'Partages',
                  '${widget.post.shares}',
                  Icons.share,
                  AppColors.success,
                ),
              ),
              Expanded(
                child: _buildStatItem(
                  'Téléchargements',
                  '${widget.post.downloads}',
                  Icons.download,
                  AppColors.warning,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: color.withOpacity(0.3),
        ),
      ),
      child: Column(
        children: [
          Icon(
            icon,
            color: color,
            size: 20,
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: color,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Color _getPostTypeColor(PostType type) {
    switch (type) {
      case PostType.textOnly:
        return AppColors.primary;
      case PostType.textOnImage:
        return AppColors.primary;
      case PostType.video:
        return AppColors.primary;
      case PostType.mix:
        return AppColors.primary;
    }
  }

  IconData _getPostTypeIcon(PostType type) {
    switch (type) {
      case PostType.textOnly:
        return Icons.text_fields;
      case PostType.textOnImage:
        return Icons.image;
      case PostType.video:
        return Icons.play_circle_filled;
      case PostType.mix:
        return Icons.merge;
    }
  }

  String _getTypeLabel(PostType type) {
    switch (type) {
      case PostType.textOnly:
        return 'Post Texte Simple';
      case PostType.textOnImage:
        return 'Post Texte sur Image';
      case PostType.video:
        return 'Post Vidéo';
      case PostType.mix:
        return 'Post Mixte';
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year} à ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
  }
}
