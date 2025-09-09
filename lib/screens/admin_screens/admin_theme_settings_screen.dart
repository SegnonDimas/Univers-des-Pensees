import 'package:flutter/material.dart';
import '../../utils/app_colors.dart';
import '../../services/theme_service.dart';

class AdminThemeSettingsScreen extends StatefulWidget {
  const AdminThemeSettingsScreen({super.key});

  @override
  State<AdminThemeSettingsScreen> createState() => _AdminThemeSettingsScreenState();
}

class _AdminThemeSettingsScreenState extends State<AdminThemeSettingsScreen> {
  final ThemeService _themeService = ThemeService.instance;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Paramètres de Thème'),
        backgroundColor: AppColors.primary,
      ),
      body: AnimatedBuilder(
        animation: _themeService,
        builder: (context, child) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Message d'introduction
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        AppColors.primary.withOpacity(0.1),
                        AppColors.primary.withOpacity(0.05),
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
                        Icons.palette,
                        color: AppColors.primary,
                        size: 48,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Personnaliser l\'Apparence',
                        style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          color: AppColors.getTextPrimaryColor(context),
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Choisissez le thème qui vous convient le mieux pour une expérience optimale.',
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: AppColors.getTextSecondaryColor(context),
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
                
                const SizedBox(height: 32),
                
                // Thème actuel
                Text(
                  'Thème Actuel',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: AppColors.getTextPrimaryColor(context),
                    fontWeight: FontWeight.bold,
                  ),
                ),
                
                const SizedBox(height: 16),
                
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppColors.primary.withOpacity(0.3),
                      width: 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        _themeService.themeIcon,
                        color: AppColors.primary,
                        size: 32,
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _themeService.themeName,
                              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                color: AppColors.getTextPrimaryColor(context),
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _themeService.themeDescription,
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: AppColors.getTextSecondaryColor(context),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                
                const SizedBox(height: 32),
                
                // Options de thème
                Text(
                  'Choisir un Thème',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: AppColors.getTextPrimaryColor(context),
                    fontWeight: FontWeight.bold,
                  ),
                ),
                
                const SizedBox(height: 16),
                
                // Option Système
                _buildThemeOption(
                  context,
                  title: 'Système',
                  description: 'Suit automatiquement le thème du système',
                  icon: Icons.brightness_auto,
                  theme: AppThemeMode.system,
                  isSelected: _themeService.currentTheme == AppThemeMode.system,
                ),
                
                const SizedBox(height: 12),
                
                // Option Clair
                _buildThemeOption(
                  context,
                  title: 'Clair',
                  description: 'Thème clair en permanence',
                  icon: Icons.brightness_high,
                  theme: AppThemeMode.light,
                  isSelected: _themeService.currentTheme == AppThemeMode.light,
                ),
                
                const SizedBox(height: 12),
                
                // Option Sombre
                _buildThemeOption(
                  context,
                  title: 'Sombre',
                  description: 'Thème sombre en permanence',
                  icon: Icons.brightness_2,
                  theme: AppThemeMode.dark,
                  isSelected: _themeService.currentTheme == AppThemeMode.dark,
                ),
                
                const SizedBox(height: 32),
                
                // Aperçu des couleurs
                Text(
                  'Aperçu des Couleurs',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: AppColors.getTextPrimaryColor(context),
                    fontWeight: FontWeight.bold,
                  ),
                ),
                
                const SizedBox(height: 16),
                
                _buildColorPreview(context),
                
                const SizedBox(height: 24),
                
                // Informations
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.info.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppColors.info.withOpacity(0.3),
                      width: 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.info_outline,
                        color: AppColors.info,
                        size: 20,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Le thème choisi sera appliqué immédiatement et sauvegardé pour les prochaines utilisations.',
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: AppColors.info,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildThemeOption(
    BuildContext context, {
    required String title,
    required String description,
    required IconData icon,
    required AppThemeMode theme,
    required bool isSelected,
  }) {
    return InkWell(
      onTap: () => _themeService.setTheme(theme),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected 
              ? AppColors.primary.withOpacity(0.1)
              : AppColors.getSurfaceColor(context),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected 
                ? AppColors.primary
                : AppColors.border,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: isSelected 
                    ? AppColors.primary.withOpacity(0.2)
                    : AppColors.getSurfaceVariantColor(context),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                color: isSelected ? AppColors.primary : AppColors.getTextSecondaryColor(context),
                size: 24,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: AppColors.getTextPrimaryColor(context),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    description,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.getTextSecondaryColor(context),
                    ),
                  ),
                ],
              ),
            ),
            if (isSelected)
              Icon(
                Icons.check_circle,
                color: AppColors.primary,
                size: 24,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildColorPreview(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.getSurfaceColor(context),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.border,
          width: 1,
        ),
      ),
      child: Column(
        children: [
          // Couleur principale
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Couleur Principale',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: AppColors.getTextPrimaryColor(context),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      '#F85611',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.getTextSecondaryColor(context),
                        fontFamily: 'monospace',
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 16),
          
          // Couleurs de fond
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.getBackgroundColor(context),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: AppColors.border,
                    width: 1,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Arrière-plan',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: AppColors.getTextPrimaryColor(context),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      Theme.of(context).brightness == Brightness.dark ? 'Mode Sombre' : 'Mode Clair',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.getTextSecondaryColor(context),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 16),
          
          // Couleurs de surface
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.getSurfaceColor(context),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: AppColors.border,
                    width: 1,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Surface',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: AppColors.getTextPrimaryColor(context),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'Cartes et conteneurs',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.getTextSecondaryColor(context),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
