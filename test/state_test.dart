import 'package:cinea/models/movie_model.dart';
import 'package:cinea/services/movie_service.dart';
import 'package:cinea/state/catalog.dart';
import 'package:cinea/state/watchlist.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support.dart';

class _UnavailableStorage extends Fake implements SharedPreferencesAsync {
  @override
  Future<String?> getString(String key) async => null;
  @override
  Future<void> setString(String key, String value) async =>
      throw StateError('disque plein');
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'démo complète sans jeton, liens contrôlés et catégories distinctes',
    () async {
      final demo = Catalog(DemoService());
      addTearDown(demo.dispose);
      await demo.refresh();
      expect(demo.all, hasLength(26));
      for (final film in demo.all) {
        expect(film.artwork()?.host, 'image.tmdb.org');
        expect(film.trailer?.host, 'www.youtube.com');
        expect(Movie.parse(film.toJson())!.toJson(), film.toJson());
      }
    },
  );

  test(
    'déduplication, conservation des données sur erreur et nouvel essai ciblé',
    () async {
      final service = FakeMovies();
      final catalog = Catalog(service);
      addTearDown(catalog.dispose);
      await Future.wait([catalog.refresh(), catalog.refresh()]);
      expect(service.calls, hasLength(3));
      expect(catalog.all, hasLength(2));
      service.errors.add(Collection.popular);
      await catalog.refresh();
      expect(catalog.error(Collection.popular), CatalogError.network);
      expect(catalog.movies(Collection.popular), hasLength(2));
      expect(catalog.movies(Collection.topRated), isNotEmpty);
      service.errors.clear();
      await catalog.load(Collection.popular);
      expect(catalog.error(Collection.popular), isNull);
      expect(service.calls, hasLength(7));
    },
  );

  test('fermeture pendant le chargement', () async {
    final service = FakeMovies();
    final catalog = Catalog(service);
    final pending = catalog.refresh();
    catalog.dispose();
    await pending;
    expect(service.closed, isTrue);
  });

  test(
    'liste persistée, double écriture bloquée, suppression après restauration',
    () async {
      final prefs = memoryPreferences();
      final film = FakeMovies().film;
      final first = Watchlist(prefs);
      addTearDown(first.dispose);
      await first.restore();
      final saving = first.toggle(film);
      expect(await first.toggle(film), isFalse);
      expect(await saving, isTrue);
      final second = Watchlist(prefs);
      addTearDown(second.dispose);
      await second.restore();
      expect(second.contains(film), isTrue);
      expect(await second.toggle(film), isTrue);
      expect(second.items, isEmpty);
    },
  );

  test('écriture impossible, aucune confirmation trompeuse', () async {
    final list = Watchlist(_UnavailableStorage());
    addTearDown(list.dispose);
    await list.restore();
    expect(await list.toggle(FakeMovies().film), isFalse);
    expect(list.items, isEmpty);
    expect(list.canEdit, isTrue);
  });

  test('lecture impossible, conservation de la valeur enregistrée', () async {
    final prefs = memoryPreferences();
    await prefs.setString(Watchlist.storageKey, '{');
    final list = Watchlist(prefs);
    addTearDown(list.dispose);
    await list.restore();
    expect(list.failed, isTrue);
    expect(list.canEdit, isFalse);
    expect(await prefs.getString(Watchlist.storageKey), '{');
  });
}
