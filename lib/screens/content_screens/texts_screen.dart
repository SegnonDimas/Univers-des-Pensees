import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import '../../utils/app_colors.dart';
import '../../models/post.dart';
import '../../models/text_only_post.dart';
import '../../models/text_on_image_post.dart';
import '../../services/storage_service.dart';
import '../../widgets/text_post_card.dart';
import '../../widgets/text_on_image_card.dart';
import '../../widgets/theme_toggle_button.dart';
import '../../widgets/gradient_app_bar.dart';

class TextsScreen extends StatefulWidget {
  const TextsScreen({super.key});

  @override
  State<TextsScreen> createState() => _TextsScreenState();
}

class _TextsScreenState extends State<TextsScreen> with TickerProviderStateMixin {
  final StorageService _storageService = StorageService.instance;
  
  List<Post> _textPosts = [];
  bool _isLoading = true;
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();
  
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadTextPosts();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadTextPosts() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final allPosts = await _storageService.getAllPosts();
      final textPosts = allPosts
          .where((post) => 
              (post.type == PostType.textOnly || post.type == PostType.textOnImage) && 
              post.isPublished)
          .toList();
      
      // Trier par date de création (plus récent en premier)
      textPosts.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      
      setState(() {
        _textPosts = textPosts;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      _showErrorSnackBar('Erreur lors du chargement des textes');
    }
  }

  List<Post> get _filteredTextPosts {
    if (_searchQuery.isEmpty) return _textPosts;
    
    return _textPosts.where((post) {
      return post.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
             post.content.toLowerCase().contains(_searchQuery.toLowerCase()) ||
             (post.signature?.toLowerCase().contains(_searchQuery.toLowerCase()) ?? false);
    }).toList();
  }

  List<Post> get _textOnlyPosts {
    return _filteredTextPosts.where((post) => post.type == PostType.textOnly).toList();
  }

  List<Post> get _textOnImagePosts {
    return _filteredTextPosts.where((post) => post.type == PostType.textOnImage).toList();
  }

  Future<void> _toggleFavorite(String postId) async {
    await _storageService.toggleFavorite(postId);
    _loadTextPosts(); // Recharger pour mettre à jour l'état des favoris
  }

  Future<void> _sharePost(Post post) async {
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
        title: 'Textes Inspirants',
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: const [
            Tab(text: 'Textes Simples'),
            Tab(text: 'Textes sur Image'),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadTextPosts,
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
                hintText: 'Rechercher un texte...',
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
          
          // Liste des textes
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildTextOnlyList(),
                _buildTextOnImageList(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextOnlyList() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_textOnlyPosts.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.text_fields,
              size: 64,
              color: AppColors.textSecondary,
            ),
            const SizedBox(height: 16),
            Text(
              _searchQuery.isEmpty
                  ? 'Aucun texte simple disponible'
                  : 'Aucun texte simple trouvé',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: AppColors.getTextSecondaryColor(context),
              ),
            ),
            if (_searchQuery.isEmpty) ...[
              const SizedBox(height: 8),
              Text(
                'Les citations inspirantes apparaîtront ici',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.getTextSecondaryColor(context),
                ),
              ),
            ],
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: _textOnlyPosts.length,
      itemBuilder: (context, index) {
        final post = _textOnlyPosts[index] as TextOnlyPost;
        return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: TextPostCard(
            post: post,
            onToggleFavorite: () => _toggleFavorite(post.id),
            onShare: () => _sharePost(post),
          ),
        );
      },
    );
  }

  Widget _buildTextOnImageList() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_textOnImagePosts.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.image,
              size: 64,
              color: AppColors.textSecondary,
            ),
            const SizedBox(height: 16),
            Text(
              _searchQuery.isEmpty
                  ? 'Aucun texte sur image disponible'
                  : 'Aucun texte sur image trouvé',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: AppColors.getTextSecondaryColor(context),
              ),
            ),
            if (_searchQuery.isEmpty) ...[
              const SizedBox(height: 8),
              Text(
                'Les citations avec images apparaîtront ici',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.getTextSecondaryColor(context),
                ),
              ),
            ],
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: _textOnImagePosts.length,
      itemBuilder: (context, index) {
        final post = _textOnImagePosts[index] as TextOnImagePost;
        return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: TextOnImageCard(
            post: post,
            onToggleFavorite: () => _toggleFavorite(post.id),
            onShare: () => _sharePost(post),
          ),
        );
      },
    );
  }
}
