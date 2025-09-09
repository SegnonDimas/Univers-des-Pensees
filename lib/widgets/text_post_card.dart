import 'package:flutter/material.dart';
import '../utils/app_colors.dart';
import '../models/text_only_post.dart';
import '../services/storage_service.dart';

class TextPostCard extends StatefulWidget {
  final TextOnlyPost post;
  final VoidCallback onToggleFavorite;
  final VoidCallback onShare;

  const TextPostCard({
    super.key,
    required this.post,
    required this.onToggleFavorite,
    required this.onShare,
  });

  @override
  State<TextPostCard> createState() => _TextPostCardState();
}

class _TextPostCardState extends State<TextPostCard> {
  bool _isFavorite = false;

  @override
  void initState() {
    super.initState();
    _checkFavoriteStatus();
  }

  Future<void> _checkFavoriteStatus() async {
    final storageService = StorageService.instance;
    final isFavorite = await storageService.isFavorite(widget.post.id);
    setState(() {
      _isFavorite = isFavorite;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          gradient: LinearGradient(
            colors: [
              widget.post.backgroundColor ?? AppColors.getSurfaceColor(context),
              (widget.post.backgroundColor ?? AppColors.getSurfaceColor(context)).withOpacity(0.8),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Titre
              Text(
                widget.post.title,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: widget.post.textColor ?? AppColors.getTextPrimaryColor(context),
                  fontWeight: FontWeight.bold,
                  fontFamily: widget.post.fontFamily,
                  fontSize: widget.post.fontSize,
                ),
                textAlign: widget.post.textAlign,
              ),
              
              const SizedBox(height: 16),
              
              // Contenu
              Text(
                widget.post.content,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: widget.post.textColor ?? AppColors.getTextPrimaryColor(context),
                  fontFamily: widget.post.fontFamily,
                  fontSize: (widget.post.fontSize ?? 16) - 2,
                  height: 1.5,
                ),
                textAlign: widget.post.textAlign,
              ),
              
              if (widget.post.signature != null) ...[
                const SizedBox(height: 16),
                Text(
                  '- ${widget.post.signature}',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: (widget.post.textColor ?? AppColors.getTextPrimaryColor(context)).withOpacity(0.8),
                    fontStyle: FontStyle.italic,
                    fontFamily: widget.post.fontFamily,
                    fontSize: (widget.post.fontSize ?? 16) - 4,
                  ),
                  textAlign: widget.post.textAlign,
                ),
              ],
              
              const SizedBox(height: 20),
              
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
                          color: AppColors.getTextSecondaryColor(context),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${widget.post.views}',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppColors.getTextSecondaryColor(context),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Icon(
                          Icons.share,
                          size: 16,
                          color: AppColors.getTextSecondaryColor(context),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${widget.post.shares}',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppColors.getTextSecondaryColor(context),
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
                          color: _isFavorite ? AppColors.favorite : AppColors.getTextSecondaryColor(context),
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
                          color: AppColors.getTextSecondaryColor(context),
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
      ),
    );
  }
}
