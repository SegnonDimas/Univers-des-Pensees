import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import '../../utils/app_colors.dart';
import '../../models/post.dart';
import '../../models/mix_post.dart';
import '../../services/storage_service.dart';
import '../../widgets/mix_post_card.dart';
import '../../widgets/theme_toggle_button.dart';
import '../../widgets/gradient_app_bar.dart';

class MixScreen extends StatefulWidget {
  const MixScreen({super.key});

  @override
  State<MixScreen> createState() => _MixScreenState();
}

class _MixScreenState extends State<MixScreen> {
  final StorageService _storageService = StorageService.instance;
  
  List<MixPost> _mixPosts = [];
  bool _isLoading = true;
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadMixPosts();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadMixPosts() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final allPosts = await _storageService.getAllPosts();
      final mixPosts = allPosts
          .where((post) => post.type == PostType.mix && post.isPublished)
          .cast<MixPost>()
          .toList();
      
      // Trier par date de création (plus récent en premier)
      mixPosts.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      
      setState(() {
        _mixPosts = mixPosts;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      _showErrorSnackBar('Erreur lors du chargement des contenus mixtes');
    }
  }

  List<MixPost> get _filteredMixPosts {
    if (_searchQuery.isEmpty) return _mixPosts;
    
    return _mixPosts.where((post) {
      return post.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
             post.content.toLowerCase().contains(_searchQuery.toLowerCase()) ||
             (post.signature?.toLowerCase().contains(_searchQuery.toLowerCase()) ?? false) ||
             (post.description?.toLowerCase().contains(_searchQuery.toLowerCase()) ?? false);
    }).toList();
  }

  Future<void> _toggleFavorite(String postId) async {
    await _storageService.toggleFavorite(postId);
    _loadMixPosts(); // Recharger pour mettre à jour l'état des favoris
  }

  Future<void> _sharePost(MixPost post) async {
    try {
      final text = '${post.title}\n\n${post.content}\n\n- ${post.signature ?? "Anonyme"}';
      await Share.share(text, subject: post.title);
    } catch (e) {
      _showErrorSnackBar('Erreur lors du partage');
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: GradientAppBar(
        title: 'Contenus Mixtes',
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadMixPosts,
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
                hintText: 'Rechercher un contenu mixte...',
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
          
          // Liste des contenus mixtes
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _filteredMixPosts.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.merge,
                              size: 64,
                              color: AppColors.getTextSecondaryColor(context),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              _searchQuery.isEmpty
                                  ? 'Aucun contenu mixte disponible'
                                  : 'Aucun contenu mixte trouvé',
                              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                color: AppColors.getTextSecondaryColor(context),
                              ),
                            ),
                            if (_searchQuery.isEmpty) ...[
                              const SizedBox(height: 8),
                              Text(
                                'Les combinaisons texte et vidéo apparaîtront ici',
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
                        itemCount: _filteredMixPosts.length,
                        itemBuilder: (context, index) {
                          final post = _filteredMixPosts[index];
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 16),
                            child: MixPostCard(
                              post: post,
                              onToggleFavorite: () => _toggleFavorite(post.id),
                              onShare: () => _sharePost(post),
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
