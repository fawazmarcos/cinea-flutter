import 'dart:convert';

import 'package:flutter/services.dart';

import '../models/movie_model.dart';

enum CatalogError implements Exception {
  access('Le service de films a refusé l’accès.'),
  limit('Trop de requêtes. Réessayez dans un instant.'),
  network('Connexion impossible. Vérifiez votre accès à Internet.'),
  invalid('Les données reçues sont illisibles.'),
  unavailable('Le service est temporairement indisponible.');

  const CatalogError(this.message);
  final String message;
}

abstract interface class MovieService {
  bool get isDemo;
  Future<List<Movie>> movies(Collection collection);
  Future<Uri?> trailer(Movie movie);
  void close();
}

List<Movie> parseMovies(Object? data) {
  if (data is! List<Object?>) throw CatalogError.invalid;
  final result = <int, Movie>{};
  for (final item in data) {
    final movie = Movie.parse(item);
    if (movie != null) result[movie.id] = movie;
  }
  if (data.isNotEmpty && result.isEmpty) throw CatalogError.invalid;
  return List.unmodifiable(result.values);
}

class DemoService implements MovieService {
  @override
  bool get isDemo => true;

  Future<Map<String, Object?>>? _snapshot;

  Future<Map<String, Object?>> _load() async {
    final text = await rootBundle.loadString('assets/catalogue.json');
    final Object? data = jsonDecode(text);
    if (data is! Map<String, Object?>) throw CatalogError.invalid;
    return data;
  }

  @override
  Future<List<Movie>> movies(Collection collection) async {
    try {
      final data = await (_snapshot ??= _load());
      return parseMovies(data[collection.path]);
    } catch (_) {
      _snapshot = null;
      throw CatalogError.invalid;
    }
  }

  @override
  Future<Uri?> trailer(Movie movie) async => movie.trailer;

  @override
  void close() {}
}
