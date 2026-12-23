import 'dart:convert';
import 'dart:typed_data';

import 'package:cinea/api/tmdb_service.dart';
import 'package:cinea/models/movie_model.dart';
import 'package:cinea/services/movie_service.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

class _Adapter implements HttpClientAdapter {
  _Adapter(this.respond);
  final ResponseBody Function(RequestOptions request) respond;
  final calls = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    calls.add(options);
    return respond(options);
  }

  @override
  void close({bool force = false}) {}
}

ResponseBody _json(Object? value, {int status = 200}) =>
    ResponseBody.fromString(
      jsonEncode(value),
      status,
      headers: {
        'content-type': ['application/json'],
      },
    );

void main() {
  test(
    'GET HTTPS borné au catalogue, sans secret dans l’URL ni redirection',
    () async {
      final adapter = _Adapter(
        (_) => _json({
          'results': [
            {'id': 3, 'title': 'Dune'},
            null,
            {'id': 3, 'title': 'Dune'},
            {'id': 2, 'title': 'Exclu', 'adult': true},
          ],
        }),
      );
      final client = TmdbService('test.session', adapter: adapter);
      addTearDown(client.close);
      final result = await client.movies(Collection.topRated);
      expect(result.single.title, 'Dune');
      final request = adapter.calls.single;
      expect(
        request.uri.toString(),
        'https://api.themoviedb.org/3/movie/top_rated?language=fr-FR',
      );
      expect(request.headers['Authorization'], 'Bearer test.session');
      expect(request.method, 'GET');
      expect(request.followRedirects, isFalse);
      expect(request.connectTimeout, isNotNull);
      expect(request.receiveTimeout, isNotNull);
    },
  );

  for (final entry in {
    302: CatalogError.unavailable,
    401: CatalogError.access,
    403: CatalogError.access,
    429: CatalogError.limit,
    500: CatalogError.unavailable,
  }.entries) {
    test(
      'HTTP ${entry.key} renvoie une erreur sans le contenu serveur',
      () async {
        final adapter = _Adapter(
          (_) => _json({'message': 'confidentiel'}, status: entry.key),
        );
        final api = TmdbService('test', adapter: adapter);
        addTearDown(api.close);
        await expectLater(api.movies(Collection.popular), throwsA(entry.value));
        expect(adapter.calls, hasLength(1));
      },
    );
  }

  test('délai dépassé', () async {
    final adapter = _Adapter(
      (r) => throw DioException(
        requestOptions: r,
        type: DioExceptionType.receiveTimeout,
      ),
    );
    final api = TmdbService('test', adapter: adapter);
    addTearDown(api.close);
    await expectLater(
      api.movies(Collection.upcoming),
      throwsA(CatalogError.network),
    );
  });

  test('jeton vide ou présentant un saut de ligne refusé', () {
    for (final token in ['', 'A\r\nX-Header: test', 'Bearer abc']) {
      expect(() => TmdbService(token), throwsA(CatalogError.access));
    }
  });

  test('schéma imprévu distinct d’une rubrique vide', () async {
    final api = TmdbService(
      'test',
      adapter: _Adapter((_) => _json({'results': <String, Object?>{}})),
    );
    addTearDown(api.close);
    await expectLater(
      api.movies(Collection.popular),
      throwsA(CatalogError.invalid),
    );
    expect(parseMovies([]), isEmpty);
    expect(
      () => parseMovies([
        null,
        'x',
        {'id': -1},
      ]),
      throwsA(CatalogError.invalid),
    );
  });

  test('bande-annonce officielle prioritaire et repli en anglais', () async {
    final adapter = _Adapter(
      (r) => _json({
        'results': r.queryParameters['language'] == 'fr-FR'
            ? [
                {'site': 'YouTube', 'type': 'Trailer', 'key': 'bad<script>'},
              ]
            : [
                {'site': 'YouTube', 'type': 'Teaser', 'key': 'abcdefghij0'},
                {'site': 'YouTube', 'type': 'Trailer', 'key': 'abcdefghij1'},
                {
                  'site': 'YouTube',
                  'type': 'Trailer',
                  'key': 'abcdefghij2',
                  'official': true,
                },
              ],
      }),
    );
    final client = TmdbService('test', adapter: adapter);
    addTearDown(client.close);
    final link = await client.trailer(
      Movie.parse({'id': 7, 'title': 'Exemple'})!,
    );
    expect(link.toString(), 'https://www.youtube.com/watch?v=abcdefghij2');
    expect(
      adapter.calls.map((c) => c.uri.path),
      everyElement('/3/movie/7/videos'),
    );
    expect(adapter.calls.map((c) => c.queryParameters['language']), [
      'fr-FR',
      'en-US',
    ]);
  });

  test('dates courtes, champs corrompus, URL et chemins externes', () {
    final movie = Movie.parse({
      'id': 1,
      'title': 'Essai',
      'release_date': '20',
      'poster_path': '//evil.example/a.jpg',
      'backdrop_path': '/../a.jpg',
      'vote_average': 'neuf',
      'genre_ids': [28, null, 999],
      'trailer_key': 'abc&x=12345',
      'runtime': 135,
    })!;
    expect(movie.year, isNull);
    expect(movie.score, isNull);
    expect(movie.artwork(), isNull);
    expect(movie.trailer, isNull);
    expect(movie.categories, ['Action']);
    expect(movie.duration, '2 h 15');
    expect(Movie.parse(movie.toJson())!.toJson(), movie.toJson());
    expect(
      pickTrailer([
        {'site': 'Autre', 'key': 'abcdefghijk', 'type': 'Trailer'},
      ]),
      isNull,
    );
  });
}
