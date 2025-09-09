import 'dart:async';
import 'package:flutter/material.dart';
import '../utils/app_colors.dart';
import '../models/post.dart';
import '../models/text_only_post.dart';
import '../models/text_on_image_post.dart';
import '../services/storage_service.dart';
import 'welcome_card.dart';

class QuotesCarousel extends StatefulWidget {
  const QuotesCarousel({super.key});

  @override
  State<QuotesCarousel> createState() => _QuotesCarouselState();
}

class _QuotesCarouselState extends State<QuotesCarousel>
    with TickerProviderStateMixin {
  late PageController _pageController;
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;
  List<Post> _quotes = [];
  int _currentIndex = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeInOut,
    ));
    
    _loadQuotes();
    _startAutoScroll();
  }

  @override
  void dispose() {
    _pageController.dispose();
    _fadeController.dispose();
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _loadQuotes() async {
    try {
      final allPosts = await StorageService.instance.getAllPosts();
      // Mélanger les posts et prendre les 7 premiers (le message de bienvenue sera le premier)
      _quotes = (allPosts..shuffle()).take(7).toList();
      if (mounted) {
        setState(() {});
        _fadeController.forward();
      }
    } catch (e) {
      print('Erreur lors du chargement des citations: $e');
    }
  }

  void _startAutoScroll() {
    _timer = Timer.periodic(const Duration(seconds: 4), (timer) {
      if (_quotes.isNotEmpty && mounted) {
        // Le carousel a maintenant 8 éléments (1 message de bienvenue + 7 citations)
        _currentIndex = (_currentIndex + 1) % (_quotes.length + 1);
        _pageController.animateToPage(
          _currentIndex,
          duration: const Duration(milliseconds: 800),
          curve: Curves.easeInOut,
        );
      }
    });
  }

  void _onPageChanged(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  Widget _buildQuoteCard(Post post) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: AppColors.getAdaptiveCardGradient(context),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
        border: Border.all(
          color: AppColors.primary.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Icône selon le type
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              gradient: AppColors.primaryGradient,
              borderRadius: BorderRadius.circular(25),
            ),
            child: Icon(
              _getPostTypeIcon(post.type),
              color: AppColors.textOnPrimary,
              size: 24,
            ),
          ),
          
          const SizedBox(height: 20),
          
          // Titre
          Text(
            post.title,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: AppColors.getTextPrimaryColor(context),
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          
          const SizedBox(height: 16),
          
          // Contenu
          Text(
            post.content,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: AppColors.getTextPrimaryColor(context),
              height: 1.5,
            ),
            textAlign: TextAlign.center,
            maxLines: 4,
            overflow: TextOverflow.ellipsis,
          ),
          
          // Signature si disponible
          if (post.signature != null) ...[
            const SizedBox(height: 16),
            Text(
              '- ${post.signature}',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppColors.getTextSecondaryColor(context),
                fontStyle: FontStyle.italic,
              ),
              textAlign: TextAlign.center,
            ),
          ],
          
          const SizedBox(height: 16),
          
          // Type de contenu
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              _getPostTypeLabel(post.type),
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  IconData _getPostTypeIcon(PostType type) {
    switch (type) {
      case PostType.textOnly:
        return Icons.format_quote;
      case PostType.textOnImage:
        return Icons.image;
      case PostType.video:
        return Icons.play_circle;
      case PostType.mix:
        return Icons.merge;
    }
  }

  String _getPostTypeLabel(PostType type) {
    switch (type) {
      case PostType.textOnly:
        return 'Citation';
      case PostType.textOnImage:
        return 'Image';
      case PostType.video:
        return 'Vidéo';
      case PostType.mix:
        return 'Mixte';
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_quotes.isEmpty) {
      return const SizedBox.shrink();
    }

    return FadeTransition(
      opacity: _fadeAnimation,
      child: Column(
        children: [
          // Titre du carousel
          Text(
            'Découvrez nos citations',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: AppColors.getTextPrimaryColor(context),
              fontWeight: FontWeight.bold,
            ),
          ),
          
          const SizedBox(height: 20),
          
          // Carousel
          SizedBox(
            height: 300,
            child: PageView.builder(
              controller: _pageController,
              onPageChanged: _onPageChanged,
              itemCount: _quotes.length + 1, // +1 pour le message de bienvenue
              itemBuilder: (context, index) {
                if (index == 0) {
                  // Premier élément : message de bienvenue
                  return const WelcomeCard();
                } else {
                  // Autres éléments : citations
                  return _buildQuoteCard(_quotes[index - 1]);
                }
              },
            ),
          ),
          
          const SizedBox(height: 16),
          
          // Indicateurs de page
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
              _quotes.length + 1, // +1 pour le message de bienvenue
              (index) => Container(
                margin: const EdgeInsets.symmetric(horizontal: 4),
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: index == _currentIndex
                      ? AppColors.primary
                      : AppColors.primary.withOpacity(0.3),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
