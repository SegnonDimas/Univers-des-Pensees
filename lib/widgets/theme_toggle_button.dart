import 'package:flutter/material.dart';
import '../utils/app_colors.dart';
import '../services/theme_service.dart';

class ThemeToggleButton extends StatelessWidget {
  const ThemeToggleButton({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: ThemeService.instance,
      builder: (context, child) {
        return PopupMenuButton<AppThemeMode>(
          icon: Icon(
            ThemeService.instance.themeIcon,
            color: AppColors.textOnPrimary,
          ),
          tooltip: 'Changer le thème',
          onSelected: (AppThemeMode theme) {
            ThemeService.instance.setTheme(theme);
          },
          itemBuilder: (BuildContext context) => [
            PopupMenuItem<AppThemeMode>(
              value: AppThemeMode.system,
              child: Row(
                children: [
                  Icon(
                    Icons.brightness_auto,
                    color: ThemeService.instance.currentTheme == AppThemeMode.system
                        ? AppColors.primary
                        : AppColors.getTextSecondaryColor(context),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Système',
                    style: TextStyle(
                      color: ThemeService.instance.currentTheme == AppThemeMode.system
                          ? AppColors.primary
                          : AppColors.getTextPrimaryColor(context),
                      fontWeight: ThemeService.instance.currentTheme == AppThemeMode.system
                          ? FontWeight.bold
                          : FontWeight.normal,
                    ),
                  ),
                ],
              ),
            ),
            PopupMenuItem<AppThemeMode>(
              value: AppThemeMode.light,
              child: Row(
                children: [
                  Icon(
                    Icons.brightness_high,
                    color: ThemeService.instance.currentTheme == AppThemeMode.light
                        ? AppColors.primary
                        : AppColors.getTextSecondaryColor(context),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Clair',
                    style: TextStyle(
                      color: ThemeService.instance.currentTheme == AppThemeMode.light
                          ? AppColors.primary
                          : AppColors.getTextPrimaryColor(context),
                      fontWeight: ThemeService.instance.currentTheme == AppThemeMode.light
                          ? FontWeight.bold
                          : FontWeight.normal,
                    ),
                  ),
                ],
              ),
            ),
            PopupMenuItem<AppThemeMode>(
              value: AppThemeMode.dark,
              child: Row(
                children: [
                  Icon(
                    Icons.brightness_2,
                    color: ThemeService.instance.currentTheme == AppThemeMode.dark
                        ? AppColors.primary
                        : AppColors.getTextSecondaryColor(context),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Sombre',
                    style: TextStyle(
                      color: ThemeService.instance.currentTheme == AppThemeMode.dark
                          ? AppColors.primary
                          : AppColors.getTextPrimaryColor(context),
                      fontWeight: ThemeService.instance.currentTheme == AppThemeMode.dark
                          ? FontWeight.bold
                          : FontWeight.normal,
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}
