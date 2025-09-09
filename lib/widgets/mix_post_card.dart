import 'package:flutter/material.dart';
import '../utils/app_colors.dart';
import '../models/mix_post.dart';
import '../services/storage_service.dart';
import 'video_player_widget.dart';

class MixPostCard extends StatefulWidget {
  final MixPost post;
  final VoidCallback onToggleFavorite;
  final VoidCallback onShare;

  const MixPostCard({
    super.key,
    required this.post,
    required this.onToggleFavorite,
    required this.onShare,
  });

  @override
  State<MixPostCard> createState() => _MixPostCardState();
}

class _MixPostCardState extends State<MixPostCard> with TickerProviderStateMixin {
  bool _isFavorite = false;
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _checkFavoriteStatus();
    
    // Initialiser le TabController avec le nombre d'onglets disponibles
    int tabCount = 0;
    if (widget.post.textPost != null) tabCount++;
    if (widget.post.videoPost != null) tabCount++;
    
    _tabController = TabController(length: tabCount, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // En-tête
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColors.primary.withOpacity(0.1),
                  AppColors.primary.withOpacity(0.05),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Titre
                Text(
                  widget.post.title,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: AppColors.getTextPrimaryColor(context),
                    fontWeight: FontWeight.bold,
                  ),
                ),
                
                const SizedBox(height: 8),
                
                // Description
                if (widget.post.description != null) ...[
                  Text(
                    widget.post.description!,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.getTextSecondaryColor(context),
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
                
                // Contenu principal
                Text(
                  widget.post.content,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: AppColors.getTextPrimaryColor(context),
                  ),
                ),
                
                if (widget.post.signature != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    '- ${widget.post.signature}',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.getTextSecondaryColor(context),
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ],
            ),
          ),
          
          // Onglets pour le contenu mixte
          if (_tabController.length > 1) ...[
            Container(
              color: AppColors.getSurfaceVariantColor(context),
              child: TabBar(
                controller: _tabController,
                indicatorColor: AppColors.primary,
                labelColor: AppColors.primary,
                unselectedLabelColor: AppColors.getTextSecondaryColor(context),
                tabs: [
                  if (widget.post.textPost != null)
                    const Tab(
                      icon: Icon(Icons.text_fields),
                      text: 'Texte',
                    ),
                  if (widget.post.videoPost != null)
                    const Tab(
                      icon: Icon(Icons.play_circle_filled),
                      text: 'Vidéo',
                    ),
                ],
              ),
            ),
          ],
          
          // Contenu des onglets
          SizedBox(
            height: 300,
            child: TabBarView(
              controller: _tabController,
              children: [
                if (widget.post.textPost != null)
                  _buildTextContent(),
                if (widget.post.videoPost != null)
                  _buildVideoContent(),
              ],
            ),
          ),
          
          // Pied de carte avec statistiques et actions
          Container(
            padding: const EdgeInsets.all(16),
            child: Row(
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
          ),
        ],
      ),
    );
  }

  Widget _buildTextContent() {
    if (widget.post.textPost == null) {
      return const Center(
        child: Text('Aucun contenu texte disponible'),
      );
    }

    final textPost = widget.post.textPost!;
    
    return Container(
      padding: const EdgeInsets.all(16),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Titre du texte
            Text(
              textPost.title,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: textPost.textColor ?? AppColors.getTextPrimaryColor(context),
                fontWeight: FontWeight.bold,
                fontFamily: textPost.fontFamily,
                fontSize: textPost.fontSize,
              ),
              textAlign: textPost.textAlign,
            ),
            
            const SizedBox(height: 16),
            
            // Contenu du texte
            Text(
              textPost.content,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: textPost.textColor ?? AppColors.getTextPrimaryColor(context),
                fontFamily: textPost.fontFamily,
                fontSize: (textPost.fontSize ?? 16) - 2,
                height: 1.5,
              ),
              textAlign: textPost.textAlign,
            ),
            
            if (textPost.signature != null) ...[
              const SizedBox(height: 16),
              Text(
                '- ${textPost.signature}',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: (textPost.textColor ?? AppColors.getTextPrimaryColor(context)).withOpacity(0.8),
                  fontStyle: FontStyle.italic,
                  fontFamily: textPost.fontFamily,
                  fontSize: (textPost.fontSize ?? 16) - 4,
                ),
                textAlign: textPost.textAlign,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildVideoContent() {
    if (widget.post.videoPost == null) {
      return const Center(
        child: Text('Aucune vidéo disponible'),
      );
    }

    final videoPost = widget.post.videoPost!;
    
    return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Lecteur vidéo
          Expanded(
            child: VideoPlayerWidget(
              videoPost: videoPost,
              showControls: true,
              autoPlay: false,
            ),
          ),
          
          // Informations sur la vidéo
          Container(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  videoPost.title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: AppColors.getTextPrimaryColor(context),
                    fontWeight: FontWeight.bold,
                  ),
                ),
                
                if (videoPost.description != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    videoPost.description!,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.getTextSecondaryColor(context),
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            ),
          ),
        ],
    );
  }
}
