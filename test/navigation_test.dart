import 'package:cinea/main.dart';
import 'package:cinea/models/movie_model.dart';
import 'package:cinea/widgets/movie_section.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support.dart';

void main() {
  Future<FakeMovies> boot(
    WidgetTester tester, {
    Size size = const Size(390, 844),
    double scale = 1,
    FakeMovies? service,
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    tester.platformDispatcher.textScaleFactorTestValue = scale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final source = service ?? FakeMovies();
    await tester.pumpWidget(
      CineaApp(service: source, preferences: memoryPreferences()),
    );
    await tester.pumpAndSettle();
    return source;
  }

  testWidgets('fiche, bande-annonce manquante, ajout et retrait', (
    tester,
  ) async {
    await boot(tester);
    await tester.tap(find.text('Éclipse').first);
    await tester.pumpAndSettle();
    expect(find.text('Synopsis'), findsOneWidget);
    await tester.tap(find.text('Bande-annonce'));
    await tester.pumpAndSettle();
    expect(find.text('Aucune bande-annonce disponible.'), findsOneWidget);
    await tester.tap(find.text('Ma liste'));
    await tester.pumpAndSettle();
    expect(find.text('Dans ma liste'), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.bookmark_border_rounded));
    await tester.pumpAndSettle();
    expect(find.byType(MoviePoster), findsOneWidget);
    await tester.tap(find.byType(MoviePoster));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dans ma liste'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('Explorer les films'), findsOneWidget);
  });

  testWidgets('recherche insensible aux accents et filtre de genre', (
    tester,
  ) async {
    await boot(tester);
    await tester.tap(find.byTooltip('Rechercher'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'ecli');
    await tester.pumpAndSettle();
    expect(find.byType(MoviePoster), findsOneWidget);
    await tester.tap(find.text('Drame'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Aucun film'), findsOneWidget);
    await tester.tap(find.byTooltip('Effacer'));
    await tester.pumpAndSettle();
    expect(find.text('La forêt'), findsOneWidget);
  });

  testWidgets('échec total, nouvel essai et retour au catalogue', (
    tester,
  ) async {
    final source = FakeMovies()..errors.addAll(Collection.values);
    await boot(tester, service: source);
    expect(find.text('Réessayer'), findsOneWidget);
    source.errors.clear();
    await tester.tap(find.text('Réessayer'));
    await tester.pumpAndSettle();
    expect(find.text('Films populaires'), findsOneWidget);
    expect(
      tester.widget<Text>(find.text('Films populaires')).style?.color,
      Colors.white,
    );
  });

  testWidgets('la galerie change de film au balayage', (tester) async {
    await boot(tester);
    await tester.drag(find.byType(PageView), const Offset(-310, 0));
    await tester.pumpAndSettle();
    expect(find.text('Éclipse'), findsNothing);
    expect(find.text('La forêt'), findsWidgets);
  });

  for (final size in [
    const Size(320, 568),
    const Size(844, 390),
    const Size(1024, 768),
  ]) {
    testWidgets('accueil et recherche • $size • texte agrandi', (tester) async {
      await boot(tester, size: size, scale: 1.65);
      expect(tester.takeException(), isNull);
      await tester.tap(find.byTooltip('Rechercher'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      tester.view.viewInsets = FakeViewPadding(bottom: size.height * .42);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }
}
