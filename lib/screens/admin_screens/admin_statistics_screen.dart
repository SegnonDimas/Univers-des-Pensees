import 'package:flutter/material.dart';
import '../../utils/app_colors.dart';
import '../../services/admin_service.dart';

class AdminStatisticsScreen extends StatefulWidget {
  const AdminStatisticsScreen({super.key});

  @override
  State<AdminStatisticsScreen> createState() => _AdminStatisticsScreenState();
}

class _AdminStatisticsScreenState extends State<AdminStatisticsScreen> {
  final AdminService _adminService = AdminService.instance;
  
  Map<String, dynamic> _statistics = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadStatistics();
  }

  Future<void> _loadStatistics() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final stats = await _adminService.getStatistics();
      setState(() {
        _statistics = stats;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      _showErrorSnackBar('Erreur lors du chargement des statistiques');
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
      appBar: AppBar(
        title: const Text('Statistiques Détaillées'),
        backgroundColor: AppColors.primary,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadStatistics,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Statistiques générales
                  _buildSection(
                    'Vue d\'ensemble',
                    [
                      _buildStatCard(
                        'Total des Posts',
                        '${_statistics['totalPosts'] ?? 0}',
                        Icons.article,
                        AppColors.primary,
                      ),
                      _buildStatCard(
                        'Posts Publiés',
                        '${_statistics['publishedPosts'] ?? 0}',
                        Icons.published_with_changes,
                        AppColors.success,
                      ),
                      _buildStatCard(
                        'Brouillons',
                        '${_statistics['draftPosts'] ?? 0}',
                        Icons.edit_note,
                        AppColors.warning,
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: 24),
                  
                  // Types de posts
                  _buildSection(
                    'Répartition par Type',
                    [
                      _buildStatCard(
                        'Textes Simples',
                        '${_statistics['textOnlyCount'] ?? 0}',
                        Icons.text_fields,
                        AppColors.textSection,
                      ),
                      _buildStatCard(
                        'Textes sur Image',
                        '${_statistics['textOnImageCount'] ?? 0}',
                        Icons.image,
                        AppColors.primary,
                      ),
                      _buildStatCard(
                        'Vidéos',
                        '${_statistics['videoCount'] ?? 0}',
                        Icons.play_circle_filled,
                        AppColors.videoSection,
                      ),
                      _buildStatCard(
                        'Contenus Mixtes',
                        '${_statistics['mixCount'] ?? 0}',
                        Icons.merge,
                        AppColors.mixSection,
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: 24),
                  
                  // Engagement
                  _buildSection(
                    'Engagement',
                    [
                      _buildStatCard(
                        'Total des Vues',
                        '${_statistics['totalViews'] ?? 0}',
                        Icons.visibility,
                        AppColors.info,
                      ),
                      _buildStatCard(
                        'Total des Partages',
                        '${_statistics['totalShares'] ?? 0}',
                        Icons.share,
                        AppColors.success,
                      ),
                      _buildStatCard(
                        'Total des Téléchargements',
                        '${_statistics['totalDownloads'] ?? 0}',
                        Icons.download,
                        AppColors.warning,
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: 24),
                  
                  // Graphiques (simulés)
                  _buildChartsSection(),
                ],
              ),
            ),
    );
  }

  Widget _buildSection(String title, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            color: AppColors.getTextPrimaryColor(context),
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 1.2,
          children: children,
        ),
      ],
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            color.withOpacity(0.1),
            color.withOpacity(0.05),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: color.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            color: color,
            size: 32,
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              color: color,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: AppColors.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildChartsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Analyses',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            color: AppColors.getTextPrimaryColor(context),
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        
        // Graphique des types de posts
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppColors.getSurfaceColor(context),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: AppColors.border,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Répartition des Types de Posts',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: AppColors.getTextPrimaryColor(context),
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              _buildTypeChart(),
            ],
          ),
        ),
        
        const SizedBox(height: 16),
        
        // Graphique de l'engagement
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppColors.getSurfaceColor(context),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: AppColors.border,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Engagement Global',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: AppColors.getTextPrimaryColor(context),
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              _buildEngagementChart(),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTypeChart() {
    final totalPosts = _statistics['totalPosts'] ?? 1;
    final textOnly = _statistics['textOnlyCount'] ?? 0;
    final textOnImage = _statistics['textOnImageCount'] ?? 0;
    final video = _statistics['videoCount'] ?? 0;
    final mix = _statistics['mixCount'] ?? 0;

    return Column(
      children: [
        _buildChartBar('Textes Simples', textOnly, totalPosts, AppColors.textSection),
        _buildChartBar('Textes sur Image', textOnImage, totalPosts, AppColors.primary),
        _buildChartBar('Vidéos', video, totalPosts, AppColors.videoSection),
        _buildChartBar('Contenus Mixtes', mix, totalPosts, AppColors.mixSection),
      ],
    );
  }

  Widget _buildEngagementChart() {
    final totalViews = _statistics['totalViews'] ?? 0;
    final totalShares = _statistics['totalShares'] ?? 0;
    final totalDownloads = _statistics['totalDownloads'] ?? 0;
    
    final maxValue = [totalViews, totalShares, totalDownloads].reduce((a, b) => a > b ? a : b);
    final max = maxValue > 0 ? maxValue : 1;

    return Column(
      children: [
        _buildChartBar('Vues', totalViews, max, AppColors.info),
        _buildChartBar('Partages', totalShares, max, AppColors.success),
        _buildChartBar('Téléchargements', totalDownloads, max, AppColors.warning),
      ],
    );
  }

  Widget _buildChartBar(String label, int value, int max, Color color) {
    final percentage = max > 0 ? (value / max) : 0.0;
    
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppColors.getTextPrimaryColor(context),
              ),
            ),
          ),
          Expanded(
            child: Container(
              height: 20,
              decoration: BoxDecoration(
                color: AppColors.surfaceVariant,
                borderRadius: BorderRadius.circular(10),
              ),
              child: FractionallySizedBox(
                alignment: Alignment.centerLeft,
                widthFactor: percentage,
                child: Container(
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 40,
            child: Text(
              '$value',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppColors.getTextSecondaryColor(context),
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }
}
