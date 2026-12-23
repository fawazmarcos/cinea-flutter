import 'package:cinea/models/movie_model.dart';
import 'package:cinea/services/movie_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

SharedPreferencesAsync memoryPreferences() {
  SharedPreferencesAsyncPlatform.instance =
      InMemorySharedPreferencesAsync.empty();
  return SharedPreferencesAsync();
}

class FakeMovies implements MovieService {
  final film = Movie.parse({
    'id': 1,
    'title': 'Éclipse',
    'genre_ids': [28],
    'overview': 'Une histoire.',
    'release_date': '2026-01-01',
  })!;
  final other = Movie.parse({
    'id': 2,
    'title': 'La forêt',
    'genre_ids': [18],
  })!;
  final errors = <Collection>{};
  final calls = <Collection>[];
  bool closed = false;

  @override
  bool get isDemo => false;

  @override
  Future<List<Movie>> movies(Collection collection) async {
    calls.add(collection);
    if (errors.contains(collection)) throw CatalogError.network;
    return switch (collection) {
      Collection.popular => [film, other],
      Collection.topRated => [other],
      Collection.upcoming => [],
    };
  }

  @override
  Future<Uri?> trailer(Movie movie) async => null;
  @override
  void close() {
    closed = true;
  }
}
