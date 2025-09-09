# Configuration des Icônes d'Application

## 📱 Icône Actuelle

L'application utilise actuellement l'icône `logoUdp8.png` située dans `assets/icons/`.

## 🎨 Génération des Icônes

### Configuration dans pubspec.yaml

```yaml
flutter_launcher_icons:
  android: "launcher_icon"
  ios: true
  image_path: "assets/icons/logoUdp8.png"
  min_sdk_android: 21
  web:
    generate: true
    image_path: "assets/icons/logoUdp8.png"
    background_color: "#hexcode"
    theme_color: "#hexcode"
  windows:
    generate: true
    image_path: "assets/icons/logoUdp8.png"
    icon_size: 48
  macos:
    generate: true
    image_path: "assets/icons/logoUdp8.png"
```

### Génération Automatique

1. **Script automatique** (recommandé) :
   ```bash
   ./update_icons.sh
   ```

2. **Commande manuelle** :
   ```bash
   flutter pub run flutter_launcher_icons:main
   ```

## 📂 Fichiers Générés

### Android
- `android/app/src/main/res/mipmap-*/launcher_icon.png`
- Toutes les densités : hdpi, mdpi, xhdpi, xxhdpi, xxxhdpi

### iOS
- `ios/Runner/Assets.xcassets/AppIcon.appiconset/`
- Toutes les tailles requises par Apple

### Web
- `web/icons/`
- Icônes pour PWA et favicon

## 🔄 Modification de l'Icône

1. **Remplacer l'image source** :
   - Remplacer `assets/icons/logoUdp8.png` par votre nouvelle icône
   - Format recommandé : PNG, 1024x1024 pixels minimum

2. **Générer les nouvelles icônes** :
   ```bash
   ./update_icons.sh
   ```

3. **Recompiler l'application** :
   ```bash
   flutter build apk        # Pour Android
   flutter build ios        # Pour iOS
   ```

## ⚠️ Notes Importantes

- **iOS** : Les icônes avec canal alpha ne sont pas autorisées sur l'App Store
- **Android** : SDK minimum 21 requis
- **Format** : PNG recommandé pour la meilleure qualité
- **Taille** : 1024x1024 pixels minimum pour la source

## 🎯 Résultat

Après compilation et installation, l'icône personnalisée apparaîtra :
- Dans la liste des applications Android
- Sur l'écran d'accueil iOS
- Dans le dock macOS
- Comme favicon sur le web
