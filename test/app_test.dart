import 'package:flutter_test/flutter_test.dart';
import 'package:udp/main.dart';

void main() {
  testWidgets('Application démarre correctement', (WidgetTester tester) async {
    // Construire l'application
    await tester.pumpWidget(const PenseesApp());

    // Vérifier que l'écran d'accueil s'affiche
    expect(find.text('Pensées Inspirantes'), findsOneWidget);
    expect(find.text('Coup de stress ? Coup de colère ? Ou découragement ?'), findsOneWidget);
    expect(find.text('Bienvenue dans l\'univers des Pensées'), findsOneWidget);
  });

  testWidgets('Navigation vers les sections fonctionne', (WidgetTester tester) async {
    await tester.pumpWidget(const PenseesApp());

    // Vérifier la présence des boutons de navigation
    expect(find.text('Vidéos'), findsOneWidget);
    expect(find.text('Textes'), findsOneWidget);
    expect(find.text('Mix'), findsOneWidget);
  });

  testWidgets('Menu secondaire est présent', (WidgetTester tester) async {
    await tester.pumpWidget(const PenseesApp());

    // Vérifier la présence des boutons du menu secondaire
    expect(find.text('Admin'), findsOneWidget);
    expect(find.text('Dons'), findsOneWidget);
    expect(find.text('Contact'), findsOneWidget);
    expect(find.text('Noter'), findsOneWidget);
  });
}
