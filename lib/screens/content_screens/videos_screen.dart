import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import '../../utils/app_colors.dart';
import '../../models/post.dart';
import '../../models/video_post.dart';
import '../../services/storage_service.dart';
// import '../../services/cache_service.dart'; // Non utilisé pour l'instant
import '../../widgets/video_player_widget.dart';
import '../../widgets/theme_toggle_button.dart';
import '../../widgets/gradient_app_bar.dart';
// import '../../widgets/post_card.dart'; // Non utilisé

class VideosScreen extends StatefulWidget {
  const VideosScreen({super.key});

  @override
  State<VideosScreen> createState() => _VideosScreenState();
}

class _VideosScreenState extends State<VideosScreen> {
  final StorageService _storageService = StorageService.instance;
  // final CacheService _cacheService = CacheService.instance; // Non utilisé pour l'instant
  
  List<VideoPost> _videos = [];
  bool _isLoading = true;
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadVideos();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadVideos() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final allPosts = await _storageService.getAllPosts();
      final videos = allPosts
          .where((post) => post.type == PostType.video && post.isPublished)
          .cast<VideoPost>()
          .toList();
      
      // Trier par date de création (plus récent en premier)
      videos.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      
      setState(() {
        _videos = videos;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      _showErrorSnackBar('Erreur lors du chargement des vidéos');
    }
  }

  List<VideoPost> get _filteredVideos {
    if (_searchQuery.isEmpty) return _videos;
    
    return _videos.where((video) {
      return video.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
             video.content.toLowerCase().contains(_searchQuery.toLowerCase()) ||
             (video.signature?.toLowerCase().contains(_searchQuery.toLowerCase()) ?? false);
    }).toList();
  }

  Future<void> _toggleFavorite(String videoId) async {
    await _storageService.toggleFavorite(videoId);
    _loadVideos(); // Recharger pour mettre à jour l'état des favoris
  }

  Future<void> _shareVideo(VideoPost video) async {
    try {
      final text = '${video.title}\n\n${video.content}\n\n- ${video.signature ?? "Anonyme"}';
      await Share.share(text, subject: video.title);
    } catch (e) {
      _showErrorSnackBar('Erreur lors du partage');
    }
  }

  Future<void> _downloadVideo(VideoPost video) async {
    try {
      // Marquer comme téléchargé
      final updatedVideo = video.copyWith(
        isDownloaded: true,
        downloads: video.downloads + 1,
      );
      await _storageService.savePost(updatedVideo);
      
      _showSuccessSnackBar('Vidéo téléchargée avec succès');
      _loadVideos();
    } catch (e) {
      _showErrorSnackBar('Erreur lors du téléchargement');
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
        title: 'Vidéos Inspirantes',
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadVideos,
          ),
          const ThemeToggleButton(),
        ],
      ),
      body: Column(
        children: [
          // Barre de recherche
          Container(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Rechercher une vidéo...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          setState(() {
                            _searchQuery = '';
                          });
                        },
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: AppColors.border),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: AppColors.primary),
                ),
              ),
              onChanged: (value) {
                setState(() {
                  _searchQuery = value;
                });
              },
            ),
          ),
          
          // Liste des vidéos
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _filteredVideos.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.video_library_outlined,
                              size: 64,
                              color: AppColors.getTextSecondaryColor(context),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              _searchQuery.isEmpty
                                  ? 'Aucune vidéo disponible'
                                  : 'Aucune vidéo trouvée',
                              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                color: AppColors.getTextSecondaryColor(context),
                              ),
                            ),
                            if (_searchQuery.isEmpty) ...[
                              const SizedBox(height: 8),
                              Text(
                                'Les vidéos inspirantes apparaîtront ici',
                                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  color: AppColors.getTextSecondaryColor(context),
                                ),
                              ),
                            ],
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: _filteredVideos.length,
                        itemBuilder: (context, index) {
                          final video = _filteredVideos[index];
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 16),
                            child: VideoPostCard(
                              video: video,
                              onToggleFavorite: () => _toggleFavorite(video.id),
                              onShare: () => _shareVideo(video),
                              onDownload: () => _downloadVideo(video),
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}

class VideoPostCard extends StatefulWidget {
  final VideoPost video;
  final VoidCallback onToggleFavorite;
  final VoidCallback onShare;
  final VoidCallback onDownload;

  const VideoPostCard({
    super.key,
    required this.video,
    required this.onToggleFavorite,
    required this.onShare,
    required this.onDownload,
  });

  @override
  State<VideoPostCard> createState() => _VideoPostCardState();
}

class _VideoPostCardState extends State<VideoPostCard> {
  bool _isFavorite = false;

  @override
  void initState() {
    super.initState();
    _checkFavoriteStatus();
  }

  Future<void> _checkFavoriteStatus() async {
    final storageService = StorageService.instance;
    final isFavorite = await storageService.isFavorite(widget.video.id);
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
          // Miniature de la vidéo
          Container(
            height: 200,
            width: double.infinity,
            decoration: BoxDecoration(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
              color: AppColors.surfaceVariant,
            ),
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
              child: VideoPlayerWidget(
                videoPost: widget.video,
                showControls: true,
                autoPlay: false,
              ),
            ),
          ),
          
          // Contenu de la carte
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Titre
                Text(
                  widget.video.title,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: AppColors.getTextPrimaryColor(context),
                    fontWeight: FontWeight.bold,
                  ),
                ),
                
                const SizedBox(height: 8),
                
                // Description
                if (widget.video.description != null) ...[
                  Text(
                    widget.video.description!,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.getTextSecondaryColor(context),
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),
                ],
                
                // Contenu
                Text(
                  widget.video.content,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: AppColors.getTextPrimaryColor(context),
                  ),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
                
                const SizedBox(height: 8),
                
                // Signature
                if (widget.video.signature != null) ...[
                  Text(
                    '- ${widget.video.signature}',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.getTextSecondaryColor(context),
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                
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
                            '${widget.video.views}',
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
                            '${widget.video.shares}',
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppColors.getTextSecondaryColor(context),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Icon(
                            Icons.download,
                            size: 16,
                            color: AppColors.getTextSecondaryColor(context),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${widget.video.downloads}',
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
                            color: AppColors.getTextSecondaryColor(context),
                          ),
                          onPressed: widget.onShare,
                        ),
                        IconButton(
                          icon: Icon(
                            Icons.download,
                            color: AppColors.getTextSecondaryColor(context),
                          ),
                          onPressed: widget.onDownload,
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
