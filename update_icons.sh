#!/bin/bash

echo "🎨 Mise à jour des icônes d'application..."
echo ""

# Vérifier que l'image source existe
if [ ! -f "assets/icons/logoUdp8.png" ]; then
    echo "❌ Erreur: Le fichier assets/icons/logoUdp8.png n'existe pas"
    exit 1
fi

echo "✅ Image source trouvée: assets/icons/logoUdp8.png"
echo ""

# Générer les icônes
echo "🔄 Génération des icônes pour toutes les plateformes..."
flutter pub run flutter_launcher_icons:main

if [ $? -eq 0 ]; then
    echo ""
    echo "✅ Icônes générées avec succès !"
    echo ""
    echo "📱 Plateformes supportées:"
    echo "   • Android (toutes les densités)"
    echo "   • iOS (toutes les tailles)"
    echo "   • Web"
    echo ""
    echo "🚀 Prochaines étapes:"
    echo "   1. Compiler l'application: flutter build apk"
    echo "   2. Ou pour iOS: flutter build ios"
    echo "   3. L'icône apparaîtra dans la liste des applications"
else
    echo "❌ Erreur lors de la génération des icônes"
    exit 1
fi
