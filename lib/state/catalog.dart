import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/movie_model.dart';
import '../services/movie_service.dart';

class Catalog extends ChangeNotifier {
  Catalog(this.service);
  final MovieService service;
  final _movies = <Collection, List<Movie>>{};
  final _errors = <Collection, CatalogError>{};
  final _requests = <Collection, Future<void>>{};
  bool _disposed = false;

  String title(Collection key) => service.isDemo && key == Collection.upcoming
      ? 'À redécouvrir'
      : key.title;

  List<Movie> movies(Collection key) => _movies[key] ?? const [];
  CatalogError? error(Collection key) => _errors[key];
  bool loading(Collection key) => _requests.containsKey(key);
  bool get busy => _requests.isNotEmpty;

  List<Movie> get all {
    final unique = <int, Movie>{};
    for (final key in Collection.values) {
      for (final movie in movies(key)) {
        unique[movie.id] = movie;
      }
    }
    return unique.values.toList(growable: false);
  }

  Future<void> refresh() async {
    await Future.wait(Collection.values.map(load));
  }

  Future<void> load(Collection key) {
    final current = _requests[key];
    if (current != null) return current;
    final request = _fetch(key);
    _requests[key] = request;
    _errors.remove(key);
    notifyListeners();
    return request;
  }

  Future<void> _fetch(Collection key) async {
    try {
      _movies[key] = await Future.sync(() => service.movies(key));
    } on CatalogError catch (error) {
      _errors[key] = error;
    } catch (_) {
      _errors[key] = CatalogError.unavailable;
    } finally {
      unawaited(_requests.remove(key));
      if (!_disposed) notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    service.close();
    super.dispose();
  }
}
