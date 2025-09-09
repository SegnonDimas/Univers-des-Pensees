import 'package:flutter/material.dart';
import '../../utils/app_colors.dart';
import '../../models/post.dart';
import '../../services/admin_service.dart';
import 'admin_create_post_screen.dart';
import 'admin_edit_post_screen.dart';

class AdminPostsScreen extends StatefulWidget {
  const AdminPostsScreen({super.key});

  @override
  State<AdminPostsScreen> createState() => _AdminPostsScreenState();
}

class _AdminPostsScreenState extends State<AdminPostsScreen> with TickerProviderStateMixin {
  final AdminService _adminService = AdminService.instance;
  
  List<Post> _posts = [];
  bool _isLoading = true;
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _loadPosts();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadPosts() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final posts = await _adminService.getAllPosts();
      setState(() {
        _posts = posts;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      _showErrorSnackBar('Erreur lors du chargement des posts');
    }
  }

  List<Post> get _filteredPosts {
    if (_searchQuery.isEmpty) return _posts;
    
    return _posts.where((post) {
      return post.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
             post.content.toLowerCase().contains(_searchQuery.toLowerCase()) ||
             (post.signature?.toLowerCase().contains(_searchQuery.toLowerCase()) ?? false);
    }).toList();
  }

  List<Post> get _textOnlyPosts {
    return _filteredPosts.where((post) => post.type == PostType.textOnly).toList();
  }

  List<Post> get _textOnImagePosts {
    return _filteredPosts.where((post) => post.type == PostType.textOnImage).toList();
  }

  List<Post> get _videoPosts {
    return _filteredPosts.where((post) => post.type == PostType.video).toList();
  }

  List<Post> get _mixPosts {
    return _filteredPosts.where((post) => post.type == PostType.mix).toList();
  }

  Future<void> _deletePost(Post post) async {
    final confirmed = await _showDeleteConfirmation(post);
    if (confirmed) {
      try {
        await _adminService.deletePost(post.id);
        _showSuccessSnackBar('Post supprimé avec succès');
        _loadPosts();
      } catch (e) {
        _showErrorSnackBar('Erreur lors de la suppression');
      }
    }
  }

  Future<bool> _showDeleteConfirmation(Post post) async {
    return await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmer la suppression'),
        content: Text('Êtes-vous sûr de vouloir supprimer le post "${post.title}" ?\n\nCette action est irréversible.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(
              foregroundColor: AppColors.error,
            ),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    ) ?? false;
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
        title: const Text('Gestion des Posts'),
        backgroundColor: AppColors.primary,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          isScrollable: true,
          tabs: const [
            Tab(text: 'Tous'),
            Tab(text: 'Textes'),
            Tab(text: 'Images'),
            Tab(text: 'Vidéos'),
            Tab(text: 'Mix'),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () async {
              final result = await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const AdminCreatePostScreen(),
                ),
              );
              if (result == true) {
                _loadPosts();
              }
            },
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadPosts,
          ),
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
                hintText: 'Rechercher un post...',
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
          
          // Liste des posts
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildPostsList(_filteredPosts),
                _buildPostsList(_textOnlyPosts),
                _buildPostsList(_textOnImagePosts),
                _buildPostsList(_videoPosts),
                _buildPostsList(_mixPosts),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPostsList(List<Post> posts) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (posts.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.article_outlined,
              size: 64,
              color: AppColors.getTextSecondaryColor(context),
            ),
            const SizedBox(height: 16),
            Text(
              _searchQuery.isEmpty
                  ? 'Aucun post disponible'
                  : 'Aucun post trouvé',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: AppColors.getTextSecondaryColor(context),
              ),
            ),
            if (_searchQuery.isEmpty) ...[
              const SizedBox(height: 8),
              Text(
                'Créez votre premier post',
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
      itemCount: posts.length,
      itemBuilder: (context, index) {
        final post = posts[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: _buildPostCard(post),
        );
      },
    );
  }

  Widget _buildPostCard(Post post) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
      ),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: _getPostTypeColor(post.type),
          child: Icon(
            _getPostTypeIcon(post.type),
            color: Colors.white,
            size: 20,
          ),
        ),
        title: Text(
          post.title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              post.content,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                Icon(
                  Icons.visibility,
                  size: 14,
                  color: AppColors.getTextSecondaryColor(context),
                ),
                const SizedBox(width: 4),
                Text(
                  '${post.views}',
                  style: TextStyle(
                    color: AppColors.getTextSecondaryColor(context),
                    fontSize: 12,
                  ),
                ),
                const SizedBox(width: 16),
                Icon(
                  Icons.share,
                  size: 14,
                  color: AppColors.getTextSecondaryColor(context),
                ),
                const SizedBox(width: 4),
                Text(
                  '${post.shares}',
                  style: TextStyle(
                    color: AppColors.getTextSecondaryColor(context),
                    fontSize: 12,
                  ),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: post.isPublished ? AppColors.success : AppColors.warning,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    post.isPublished ? 'Publié' : 'Brouillon',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
        trailing: PopupMenuButton<String>(
          onSelected: (value) async {
            switch (value) {
              case 'edit':
                final result = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => AdminEditPostScreen(post: post),
                  ),
                );
                if (result == true) {
                  _loadPosts();
                }
                break;
              case 'delete':
                await _deletePost(post);
                break;
            }
          },
          itemBuilder: (context) => [
            const PopupMenuItem(
              value: 'edit',
              child: Row(
                children: [
                  Icon(Icons.edit, size: 20),
                  SizedBox(width: 8),
                  Text('Modifier'),
                ],
              ),
            ),
            const PopupMenuItem(
              value: 'delete',
              child: Row(
                children: [
                  Icon(Icons.delete, size: 20, color: AppColors.error),
                  SizedBox(width: 8),
                  Text('Supprimer', style: TextStyle(color: AppColors.error)),
                ],
              ),
            ),
          ],
        ),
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
}
