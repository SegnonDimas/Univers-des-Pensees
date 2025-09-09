#!/bin/bash

echo "🚀 Génération des APK Release pour Android"
echo "=========================================="
echo ""

# Vérifier que Flutter est installé
if ! command -v flutter &> /dev/null; then
    echo "❌ Flutter n'est pas installé ou n'est pas dans le PATH"
    exit 1
fi

echo "✅ Flutter détecté"
echo ""

# Nettoyer les builds précédents
echo "🧹 Nettoyage des builds précédents..."
flutter clean
flutter pub get

echo ""
echo "🎨 Mise à jour des icônes..."
./update_icons.sh

echo ""
echo "📱 Génération des APK Release..."

# APK universel (toutes architectures)
echo "   • APK universel (52MB environ)..."
flutter build apk --release

# APK split par architecture (plus petits)
echo "   • APK par architecture (16-20MB chacun)..."
flutter build apk --split-per-abi

echo ""
echo "✅ APK Release générés avec succès !"
echo ""
echo "📂 Fichiers générés dans build/app/outputs/flutter-apk/:"
echo "   • app-release.apk (universel - 52MB)"
echo "   • app-arm64-v8a-release.apk (ARM64 - 19MB)"
echo "   • app-armeabi-v7a-release.apk (ARMv7 - 17MB)"
echo "   • app-x86_64-release.apk (x86_64 - 20MB)"
echo ""
echo "💡 Recommandation:"
echo "   • Utilisez app-release.apk pour la distribution générale"
echo "   • Utilisez les APK split pour réduire la taille de téléchargement"
echo ""
echo "🔐 Note: Les APK sont signés avec les clés de debug"
echo "   Pour la production, configurez un keystore de release"
