import 'package:dio/dio.dart';

import '../models/movie_model.dart';
import '../services/movie_service.dart';

class TmdbService implements MovieService {
  TmdbService(String token, {HttpClientAdapter? adapter})
    : _client = Dio(
        BaseOptions(
          baseUrl: 'https://api.themoviedb.org/3',
          headers: {
            'Accept': 'application/json',
            'Authorization': 'Bearer $token',
          },
          followRedirects: false,
          connectTimeout: const Duration(seconds: 8),
          receiveTimeout: const Duration(seconds: 12),
          sendTimeout: const Duration(seconds: 8),
          receiveDataWhenStatusError: false,
        ),
      ) {
    if (!validToken(token)) {
      throw CatalogError.access;
    }
    if (adapter != null) _client.httpClientAdapter = adapter;
  }

  static bool validToken(String token) =>
      RegExp(r'^[A-Za-z0-9._-]{1,2048}$').hasMatch(token);

  final Dio _client;
  @override
  bool get isDemo => false;

  // Aucun appelant ne peut fournir d’URL ni changer l’hôte du jeton.
  Future<List<Object?>> _results(String path, String language) async {
    try {
      final response = await _client.get<Object?>(
        path,
        queryParameters: {'language': language},
      );
      final body = response.data;
      if (body case {'results': final List<Object?> results}) return results;
      throw CatalogError.invalid;
    } on DioException catch (error) {
      // Ne jamais propager les en-têtes de Dio à l’interface ou aux journaux.
      if (error.error is FormatException) throw CatalogError.invalid;
      throw switch (error.response?.statusCode) {
        401 || 403 => CatalogError.access,
        429 => CatalogError.limit,
        null => CatalogError.network,
        _ => CatalogError.unavailable,
      };
    }
  }

  @override
  Future<List<Movie>> movies(Collection collection) async =>
      parseMovies(await _results('/movie/${collection.path}', 'fr-FR'));

  @override
  Future<Uri?> trailer(Movie movie) async {
    for (final language in ['fr-FR', 'en-US']) {
      final videos = await _results('/movie/${movie.id}/videos', language);
      final uri = pickTrailer(videos);
      if (uri != null) return uri;
    }
    return null;
  }

  @override
  void close() {
    _client.options.headers.remove('Authorization');
    _client.close(force: true);
  }
}

Uri? pickTrailer(List<Object?> videos) {
  Uri? trailer;
  Uri? teaser;
  for (final video in videos.whereType<Map<String, Object?>>()) {
    if (video['site'] != 'YouTube') continue;
    final link = youtubeTrailer(video['key']);
    if (link == null) continue;
    if (video['type'] == 'Trailer') {
      if (video['official'] == true) return link;
      trailer ??= link;
    } else if (video['type'] == 'Teaser') {
      teaser ??= link;
    }
  }
  return trailer ?? teaser;
}
