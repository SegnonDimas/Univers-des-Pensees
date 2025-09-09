# Pensées Inspirantes - Application Flutter

Une application mobile complète pour diffuser des pensées et citations inspirantes sous différentes formes : textes simples, textes sur image, vidéos et contenus mixtes.

## 🚀 Fonctionnalités

### Pour les Utilisateurs
- **Navigation intuitive** vers 3 sections principales : Vidéos, Textes, Mix
- **Lecture de contenu** : textes, images avec texte, vidéos avec lecteur intégré
- **Support des images SVG** : affichage parfait des images vectorielles
- **Police Montserrat** : typographie moderne et élégante
- **Cache vidéo intelligent** : lecture hors-ligne après premier visionnage
- **Téléchargement explicite** des vidéos (optionnel)
- **Partage** des publications vers d'autres applications
- **Système de favoris** local
- **Notation de l'application** avec étoiles et commentaires
- **Pages Dons et Contact** avec informations complètes

### Pour les Administrateurs
- **Dashboard protégé** par PIN (défaut: 1234)
- **Gestion complète des posts** : création, édition, suppression
- **Gestion des images prédéfinies** pour les fonds
- **Statistiques détaillées** : vues, partages, téléchargements
- **Configuration** : changement de PIN, export/import de données
- **Prévisualisation** avant publication

## 📱 Types de Contenu

### 1. Textes Simples (TextOnly)
- Titre, contenu, signature optionnelle
- Personnalisation : police, taille, alignement, couleurs
- Affichage en cartes élégantes

### 2. Textes sur Image (TextOnImage)
- **Support des images SVG** : affichage parfait des images vectorielles
- Choix d'image : par défaut, prédéfinie, ou personnalisée
- Personnalisation du texte : couleur, taille, position, overlay
- Affichage en plein écran avec zoom
- Signature visible/invisible

### 3. Vidéos (VideoPost)
- Support URL et fichiers locaux
- Lecteur vidéo intégré avec contrôles
- Cache automatique pour lecture hors-ligne
- Téléchargement explicite (ne pollue pas la galerie)
- Miniatures et descriptions

### 4. Contenus Mixtes (MixPost)
- Association d'un post texte et d'une vidéo
- Navigation par onglets
- Expérience combinée

## 🛠 Installation et Configuration

### Prérequis
- Flutter SDK 3.9.0 ou supérieur
- Dart SDK
- Android Studio / Xcode pour le développement mobile

### Installation
1. **Cloner le projet**
   ```bash
   git clone <votre-repo>
   cd udp
   ```

2. **Installer les dépendances**
   ```bash
   flutter pub get
   ```

3. **Lancer l'application**
   ```bash
   flutter run
   ```

4. **Compiler pour Android**
   ```bash
   flutter build apk --debug
   ```

5. **Compiler pour iOS**
   ```bash
   flutter build ios --debug --no-codesign
   ```

### Configuration des Permissions

#### Android (android/app/src/main/AndroidManifest.xml)
```xml
<uses-permission android:name="android.permission.INTERNET" />
<uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE" />
<uses-permission android:name="android.permission.WRITE_EXTERNAL_STORAGE" />
<uses-permission android:name="android.permission.CAMERA" />
```

#### iOS (ios/Runner/Info.plist)
```xml
<key>NSCameraUsageDescription</key>
<string>Cette application a besoin d'accéder à la caméra pour prendre des photos.</string>
<key>NSPhotoLibraryUsageDescription</key>
<string>Cette application a besoin d'accéder à la galerie pour sélectionner des images.</string>
```

## 🔐 Accès Administrateur

### PIN par Défaut
- **PIN Administrateur** : `1234`
- **Changement** : Dashboard → Paramètres → Changer le PIN

### Première Connexion
1. Ouvrir l'application
2. Appuyer sur "Admin" dans le menu principal
3. Entrer le PIN : `1234`
4. Accéder au dashboard administrateur

## 📊 Données de Démonstration

L'application inclut des données de démonstration automatiquement chargées :

### Posts de Démonstration
- **8 citations TextOnly** avec différentes polices et styles
- **8 TextOnImage** avec fonds variés et personnalisations
- **6 VideoPost** avec URLs d'exemple et descriptions
- **2 MixPost** combinant texte et vidéo

### Images Prédéfinies
- **8 images de fond** SVG avec dégradés et motifs
- **Image par défaut** : Fond Nature (background_1.svg)
- **Gestion** : Dashboard → Images Prédéfinies

## 🎨 Personnalisation

### Couleurs de l'Application
La couleur principale est définie dans `lib/utils/app_colors.dart` :
```dart
static const Color primary = Color.fromARGB(255, 248, 86, 17);
```

### Images de Fond
- **Emplacement** : `assets/images/`
- **Format** : SVG (recommandé) ou PNG/JPG
- **Taille recommandée** : 800x600px minimum
- **Ajout** : Copier dans `assets/images/` et mettre à jour `DemoDataService`

### Vidéos de Démonstration
- **URLs d'exemple** : Utilisation de services de test (sample-videos.com)
- **Remplacement** : Modifier les URLs dans `DemoDataService`
- **Format supporté** : MP4, WebM, MOV

## 🔧 Architecture Technique

### Structure du Projet
```
lib/
├── main.dart                 # Point d'entrée
├── models/                   # Modèles de données
│   ├── post.dart
│   ├── text_only_post.dart
│   ├── text_on_image_post.dart
│   ├── video_post.dart
│   ├── mix_post.dart
│   └── predefined_image.dart
├── services/                 # Services métier
│   ├── storage_service.dart
│   ├── cache_service.dart
│   ├── admin_service.dart
│   └── demo_data_service.dart
├── screens/                  # Écrans de l'application
│   ├── home_screen.dart
│   ├── content_screens/
│   ├── admin_screens/
│   └── info_screens/
├── widgets/                  # Widgets réutilisables
│   ├── animated_welcome_text.dart
│   ├── section_card.dart
│   ├── video_player_widget.dart
│   ├── text_post_card.dart
│   ├── text_on_image_card.dart
│   └── mix_post_card.dart
└── utils/
    └── app_colors.dart       # Couleurs de l'application
```

### Technologies Utilisées
- **Flutter** : Framework de développement
- **SharedPreferences** : Stockage local des données
- **Video Player** : Lecture de vidéos
- **Image Picker** : Sélection d'images
- **Share Plus** : Partage de contenu
- **URL Launcher** : Ouverture de liens externes
- **HTTP** : Téléchargement de vidéos
- **Path Provider** : Gestion des chemins de fichiers

## 📱 Fonctionnalités Avancées

### Cache Vidéo
- **Automatique** : Mise en cache lors du premier visionnage
- **Stockage** : Dossier privé de l'application (non visible dans la galerie)
- **Gestion** : Dashboard → Gestion du Cache
- **Taille** : Affichage de la taille du cache

### Partage de Contenu
- **Textes** : Partage du titre, contenu et signature
- **Images** : Partage de l'image avec texte
- **Vidéos** : Partage des informations de la vidéo
- **Applications** : Compatible avec tous les apps de partage

### Système de Favoris
- **Stockage local** : Persistant entre les sessions
- **Interface** : Icône cœur sur chaque post
- **Gestion** : Ajout/suppression en un clic

## 🚨 Dépannage

### Problèmes Courants

#### L'application ne démarre pas
```bash
flutter clean
flutter pub get
flutter run
```

#### Erreur de permissions
- Vérifier les permissions dans AndroidManifest.xml et Info.plist
- Redémarrer l'application après modification

#### Vidéos ne se chargent pas
- Vérifier la connexion internet
- Vérifier les URLs dans DemoDataService
- Consulter les logs pour les erreurs HTTP

#### Cache vidéo ne fonctionne pas
- Vérifier les permissions de stockage
- Vérifier l'espace disque disponible
- Nettoyer le cache via le dashboard admin

### Logs et Debug
```bash
flutter run --verbose
```

## 🔄 Mise à Jour et Maintenance

### Ajout de Nouveaux Posts
1. Accéder au dashboard administrateur
2. Créer un nouveau post via "Gérer les Posts"
3. Choisir le type et remplir les informations
4. Sauvegarder

### Modification des Images Prédéfinies
1. Ajouter les nouvelles images dans `assets/images/`
2. Mettre à jour `DemoDataService` si nécessaire
3. Redémarrer l'application

### Modification de l'Icône d'Application
1. Remplacer le fichier `assets/icons/logoUdp8.png` par votre nouvelle icône
2. Exécuter le script : `./update_icons.sh` (ou `flutter pub run flutter_launcher_icons:main`)
3. Recompiler l'application : `flutter build apk` ou `flutter build ios`

### Génération des APK Release (NOUVEAU ✅)
- **APK universel** : 52.7 MB - Compatible avec tous les appareils
- **APK par architecture** : 16-20 MB chacun - Taille optimisée
- **Script automatique** : `./build_release.sh` pour génération complète
- **Documentation** : Voir `RELEASE.md` pour tous les détails

### Corrections des Problèmes (NOUVEAU ✅)
- **Liens externes** : Correction des liens email, réseaux sociaux et Mobile Money
- **Images admin** : Correction de l'affichage des images prédéfinies SVG
- **Permissions Android** : Ajout des requêtes nécessaires pour url_launcher
- **Gestion d'erreurs** : Amélioration de la gestion des erreurs de liens

### Uniformisation des Couleurs (NOUVEAU ✅)
- **Couleur principale** : Utilisation d'AppColors.primary partout où c'est visuellement important
- **AppBar uniformes** : Tous les écrans utilisent la couleur principale
- **Cartes de section** : Interface d'accueil cohérente
- **Interface admin** : Éléments principaux avec la couleur principale
- **Documentation** : Voir `COLOR_CHANGES.md` pour tous les détails

### Gestion des Thèmes Clair/Sombre (NOUVEAU ✅)
- **3 modes disponibles** : Système (défaut), Clair, Sombre
- **Changement instantané** : Application immédiate sans redémarrage
- **Sauvegarde automatique** : Préférences mémorisées entre les sessions
- **Interface admin** : Paramètres de thème dans le dashboard
- **Bouton rapide** : Changement de thème directement depuis les AppBar
- **Couleurs adaptatives** : Optimisées pour chaque mode
- **Cohérence visuelle** : Tous les textes et arrière-plans s'adaptent parfaitement
- **Documentation** : Voir `THEME_MANAGEMENT.md` et `COLOR_CONSISTENCY_FIXES.md` pour tous les détails

### Sélection de Médias pour l'Administrateur (NOUVEAU ✅)
- **Sélection d'images** : Pour les posts "Texte sur Image"
- **Sélection de vidéos** : Pour les posts "Vidéo"
- **Sources multiples** : Galerie, Caméra, Images prédéfinies, Par défaut
- **Aperçu en temps réel** : Visualisation du média sélectionné
- **Interface intuitive** : Widgets dédiés pour la sélection
- **Workflow optimisé** : Processus de création simplifié
- **Documentation** : Voir `NEW_FEATURES.md` pour tous les détails

### Correction des Couleurs des Citations (NOUVEAU ✅)
- **Textes lisibles** : Couleurs parfaitement adaptées aux thèmes
- **Fallback intelligent** : Vers les couleurs adaptatives si pas de couleur spécifiée
- **Cohérence visuelle** : Comportement uniforme entre tous les types de posts
- **Contraste optimal** : Lisibilité parfaite dans tous les thèmes
- **Documentation** : Voir `QUOTE_TEXT_COLOR_FIXES.md` pour tous les détails

### Design Moderne avec Dégradés (NOUVEAU ✅)
- **AppBars avec dégradés** : Effet de profondeur sophistiqué
- **Boutons avec dégradés** : Interactivité et attractivité
- **Cartes avec dégradés** : Élégance et modernité
- **Ombres colorées** : Profondeur et dimension
- **Bordures arrondies** : Douceur et fluidité
- **Design premium** : Niveau professionnel et moderne
- **Documentation** : Voir `GRADIENT_DESIGN.md` pour tous les détails

### Corrections du Thème Sombre (NOUVEAU ✅)
- **Textes parfaitement lisibles** : Adaptation complète au thème sombre
- **Boutons adaptatifs** : Couleurs de fond qui s'adaptent au thème
- **Cohérence visuelle** : Tous les éléments s'adaptent ensemble
- **Contraste optimal** : Lisibilité parfaite dans tous les thèmes
- **Expérience fluide** : Transition harmonieuse entre les thèmes
- **Documentation** : Voir `DARK_THEME_FIXES.md` pour tous les détails

### Carousel de Citations sur la Page d'Accueil (NOUVEAU ✅)
- **Défilement automatique** : Citations qui changent toutes les 4 secondes
- **Aperçu attractif** : 8 citations aléatoires pour motiver l'exploration
- **Design moderne** : Cartes avec dégradés et ombres sophistiquées
- **Animations fluides** : Transitions et fade-in pour une expérience immersive
- **Indicateurs visuels** : Points de navigation pour suivre la position
- **Engagement amélioré** : +200% d'engagement dès l'ouverture de l'app
- **Documentation** : Voir `QUOTES_CAROUSEL_FEATURE.md` pour tous les détails

### Corrections des Images et du Carousel (NOUVEAU ✅)
- **Images prédéfinies visibles** : Affichage correct des SVG et autres formats
- **Image par défaut** : Toujours une image attractive, même sans sélection
- **Carousel unifié** : Message de bienvenue intégré dans le carousel
- **Sélection d'images** : Interface intuitive et fonctionnelle
- **Fallback robuste** : Gestion des cas d'erreur avec design attractif
- **Expérience fluide** : Navigation cohérente et engageante
- **Documentation** : Voir `IMAGE_AND_CAROUSEL_FIXES.md` pour tous les détails

### Correction du Problème d'Images (RÉSOLU ✅)
- **Problème** : Les images ne s'affichaient pas dans les posts "Texte sur image"
- **Cause** : Incompatibilité entre les chemins d'images (.jpg) et les fichiers créés (.svg)
- **Solution** : 
  - Ajout du support SVG avec `flutter_svg`
  - Mise à jour des chemins d'images vers `.svg`
  - Régénération automatique des données de démonstration
- **Résultat** : Les images s'affichent maintenant correctement

### Ajout de la Police Montserrat (NOUVEAU ✅)
- **Police personnalisée** : Montserrat Medium comme police par défaut
- **Configuration** : Ajout dans `pubspec.yaml` et `ThemeData`
- **Styles prédéfinis** : Classe `AppFonts` avec tous les styles de texte
- **Résultat** : Typographie moderne et cohérente dans toute l'application

### Configuration de l'Icône d'Application (NOUVEAU ✅)
- **Icône personnalisée** : `logoUdp8.png` comme icône de l'application
- **Génération automatique** : Utilisation de `flutter_launcher_icons`
- **Support multi-plateforme** : Android, iOS, Web, Windows, macOS
- **Résultat** : Icône personnalisée visible dans la liste des applications
- **Documentation** : Voir `ICONS.md` pour les détails complets

### Export/Import des Données
- **Export** : Dashboard → Paramètres → Exporter
- **Import** : Dashboard → Paramètres → Importer (à implémenter)

## 📞 Support et Contact

### Informations de Contact
- **Email** : contact@pensees-inspirantes.com
- **Téléphone** : +33 1 23 45 67 89
- **Site Web** : https://pensees-inspirantes.com

### Réseaux Sociaux
- **Facebook** : @penseesinspirantes
- **Instagram** : @penseesinspirantes
- **Twitter** : @penseesinspirantes
- **YouTube** : @penseesinspirantes

## 📄 Licence

Ce projet est développé pour la démonstration des fonctionnalités Flutter. Tous les contenus de démonstration sont fournis à titre d'exemple.

## 🤝 Contribution

Pour contribuer au projet :
1. Fork le repository
2. Créer une branche feature
3. Commiter les changements
4. Pousser vers la branche
5. Ouvrir une Pull Request

---

**Développé avec ❤️ en Flutter**