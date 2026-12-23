import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/movie_model.dart';

class Watchlist extends ChangeNotifier {
  Watchlist(this._preferences);

  final SharedPreferencesAsync _preferences;
  static const storageKey = 'cinea.watchlist.v1';
  Map<int, Movie> _items = {};
  bool _disposed = false;
  bool _ready = false;
  bool _writing = false;
  bool _failed = false;

  List<Movie> get items =>
      _items.values.toList().reversed.toList(growable: false);
  bool contains(Movie movie) => _items.containsKey(movie.id);
  bool get canEdit => _ready && !_writing;
  bool get failed => _failed;
  bool get ready => _ready;

  Future<void> restore() async {
    _failed = false;
    try {
      final text = await _preferences.getString(storageKey);
      final Object? data = text == null ? <Object?>[] : jsonDecode(text);
      if (data is! List<Object?>) throw const FormatException();
      final saved = data.map(Movie.parse).whereType<Movie>();
      _items = {for (final movie in saved) movie.id: movie};
      _ready = true;
    } catch (_) {
      _failed = true;
    }
    if (!_disposed) notifyListeners();
  }

  Future<bool> toggle(Movie movie) async {
    if (!canEdit) return false;
    _writing = true;
    notifyListeners();
    final next = {..._items};
    if (next.remove(movie.id) == null) next[movie.id] = movie;
    try {
      // Le bouton ne confirme la modification qu’après l’écriture locale.
      await _preferences.setString(
        storageKey,
        jsonEncode(next.values.toList()),
      );
      _items = next;
      return true;
    } catch (_) {
      return false;
    } finally {
      _writing = false;
      if (!_disposed) notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
