import 'package:flutter/material.dart';

class AppColors {
  // Couleur principale de l'application (identique pour les deux modes)
  static const Color primary = Color.fromARGB(255, 248, 86, 17);
  
  // Couleurs secondaires dérivées de la couleur principale
  static const Color primaryLight = Color.fromARGB(255, 255, 120, 50);
  static const Color primaryDark = Color.fromARGB(255, 200, 60, 10);
  
  // Couleurs d'accent
  static const Color accent = Color.fromARGB(255, 255, 193, 7);
  static const Color accentLight = Color.fromARGB(255, 255, 224, 130);
  
  // Couleurs de fond - Mode Clair
  static const Color backgroundLight = Color.fromARGB(255, 250, 250, 250);
  static const Color surfaceLight = Colors.white;
  static const Color surfaceVariantLight = Color.fromARGB(255, 245, 245, 245);
  
  // Couleurs de fond - Mode Sombre
  static const Color backgroundDark = Color.fromARGB(255, 18, 18, 18);
  static const Color surfaceDark = Color.fromARGB(255, 28, 28, 28);
  static const Color surfaceVariantDark = Color.fromARGB(255, 38, 38, 38);
  
  // Couleurs de texte - Mode Clair
  static const Color textPrimaryLight = Color.fromARGB(255, 33, 33, 33);
  static const Color textSecondaryLight = Color.fromARGB(255, 117, 117, 117);
  
  // Couleurs de texte - Mode Sombre
  static const Color textPrimaryDark = Color.fromARGB(255, 255, 255, 255);
  static const Color textSecondaryDark = Color.fromARGB(255, 180, 180, 180);
  
  // Couleur de texte sur la couleur principale (identique pour les deux modes)
  static const Color textOnPrimary = Colors.white;
  
  // Couleurs d'état
  static const Color success = Color.fromARGB(255, 76, 175, 80);
  static const Color warning = Color.fromARGB(255, 255, 152, 0);
  static const Color error = Color.fromARGB(255, 244, 67, 54);
  static const Color info = Color.fromARGB(255, 33, 150, 243);
  
  // Couleurs pour les dégradés modernes
  static const Color gradientStart = Color.fromARGB(255, 248, 86, 17);
  static const Color gradientMiddle = Color.fromARGB(255, 255, 120, 50);
  static const Color gradientEnd = Color.fromARGB(255, 255, 193, 7);
  
  // Couleurs pour les dégradés sombres
  static const Color gradientDarkStart = Color.fromARGB(255, 200, 60, 10);
  static const Color gradientDarkMiddle = Color.fromARGB(255, 248, 86, 17);
  static const Color gradientDarkEnd = Color.fromARGB(255, 255, 120, 50);
  
  // Couleurs pour les dégradés subtils
  static const Color gradientSubtleStart = Color.fromARGB(255, 255, 120, 50);
  static const Color gradientSubtleEnd = Color.fromARGB(255, 255, 193, 7);
  
  // Couleurs pour les overlays
  static const Color overlay = Color.fromARGB(100, 0, 0, 0);
  static const Color overlayLight = Color.fromARGB(50, 0, 0, 0);
  
  // Couleurs pour les bordures
  static const Color border = Color.fromARGB(255, 224, 224, 224);
  static const Color borderLight = Color.fromARGB(255, 240, 240, 240);
  
  // Couleurs pour les ombres
  static const Color shadow = Color.fromARGB(30, 0, 0, 0);
  static const Color shadowLight = Color.fromARGB(15, 0, 0, 0);
  
  // Couleurs pour les favoris
  static const Color favorite = Color.fromARGB(255, 233, 30, 99);
  
  // Couleurs pour les étoiles de notation
  static const Color starFilled = Color.fromARGB(255, 255, 193, 7);
  static const Color starEmpty = Color.fromARGB(255, 200, 200, 200);
  
  // Couleurs pour les sections
  static const Color videoSection = Color.fromARGB(255, 33, 150, 243);
  static const Color textSection = Color.fromARGB(255, 76, 175, 80);
  static const Color mixSection = Color.fromARGB(255, 156, 39, 176);
  
  // Méthode pour obtenir une couleur avec opacité
  static Color withOpacity(Color color, double opacity) {
    return color.withOpacity(opacity);
  }
  
  // Méthode pour obtenir la couleur primaire avec opacité
  static Color primaryWithOpacity(double opacity) {
    return primary.withOpacity(opacity);
  }
  
  // Méthodes pour obtenir les couleurs selon le thème
  static Color getBackgroundColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark 
        ? backgroundDark 
        : backgroundLight;
  }
  
  static Color getSurfaceColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark 
        ? surfaceDark 
        : surfaceLight;
  }
  
  static Color getSurfaceVariantColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark 
        ? surfaceVariantDark 
        : surfaceVariantLight;
  }
  
  static Color getTextPrimaryColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark 
        ? textPrimaryDark 
        : textPrimaryLight;
  }
  
  static Color getTextSecondaryColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark 
        ? textSecondaryDark 
        : textSecondaryLight;
  }
  
  // Couleurs de compatibilité (pour maintenir l'existant)
  static Color get background => backgroundLight;
  static Color get surface => surfaceLight;
  static Color get surfaceVariant => surfaceVariantLight;
  static Color get textPrimary => textPrimaryLight;
  static Color get textSecondary => textSecondaryLight;
  
  // Méthodes pour créer des dégradés
  static LinearGradient get primaryGradient => const LinearGradient(
    colors: [gradientStart, gradientMiddle, gradientEnd],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    stops: [0.0, 0.5, 1.0],
  );
  
  static LinearGradient get primaryGradientVertical => const LinearGradient(
    colors: [gradientStart, gradientEnd],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );
  
  static LinearGradient get primaryGradientHorizontal => const LinearGradient(
    colors: [gradientStart, gradientEnd],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );
  
  static LinearGradient get subtleGradient => const LinearGradient(
    colors: [gradientSubtleStart, gradientSubtleEnd],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  static LinearGradient get cardGradient => const LinearGradient(
    colors: [
      Color.fromARGB(255, 255, 255, 255),
      Color.fromARGB(255, 250, 250, 250),
    ],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  static LinearGradient get cardGradientDark => const LinearGradient(
    colors: [
      Color.fromARGB(255, 35, 35, 35),
      Color.fromARGB(255, 25, 25, 25),
    ],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  // Dégradés adaptatifs selon le thème
  static LinearGradient getAdaptiveGradient(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? const LinearGradient(
            colors: [gradientDarkStart, gradientDarkMiddle, gradientDarkEnd],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            stops: [0.0, 0.5, 1.0],
          )
        : primaryGradient;
  }
  
  static LinearGradient getAdaptiveCardGradient(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? cardGradientDark
        : cardGradient;
  }
}
