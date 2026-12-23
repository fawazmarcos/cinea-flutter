enum Collection {
  popular('popular', 'Films populaires'),
  topRated('top_rated', 'Les mieux notés'),
  upcoming('upcoming', 'Prochaines sorties');

  const Collection(this.path, this.title);
  final String path;
  final String title;
}

const genres = {
  28: 'Action',
  12: 'Aventure',
  16: 'Animation',
  35: 'Comédie',
  80: 'Crime',
  99: 'Documentaire',
  18: 'Drame',
  10751: 'Familial',
  14: 'Fantastique',
  36: 'Histoire',
  27: 'Horreur',
  10402: 'Musique',
  9648: 'Mystère',
  10749: 'Romance',
  878: 'Science-fiction',
  10770: 'Téléfilm',
  53: 'Thriller',
  10752: 'Guerre',
  37: 'Western',
};

String _text(Object? value) => value is String ? value.trim() : '';

final _imageName = RegExp(r'^/[a-zA-Z0-9_-]{1,128}\.(jpg|png|webp)$');
final _videoId = RegExp(r'^[a-zA-Z0-9_-]{11}$');

String? _image(Object? path) =>
    path is String && _imageName.hasMatch(path) ? path : null;

Uri? youtubeTrailer(Object? key) {
  if (key is! String || !_videoId.hasMatch(key)) return null;
  return Uri.https('www.youtube.com', '/watch', {'v': key});
}

class Movie {
  const Movie._({
    required this.id,
    required this.title,
    required this.overview,
    required this.genreIds,
    required this.year,
    required this.rating,
    required this.poster,
    required this.backdrop,
    required this.logo,
    required this.minutes,
    required this.trailer,
  });

  final int id;
  final String title;
  final String overview;
  final List<int> genreIds;
  final String? year;
  final double? rating;
  final String? poster;
  final String? backdrop;
  final String? logo;
  final int? minutes;
  final Uri? trailer;

  Iterable<String> get categories => genreIds.map((id) => genres[id]!).take(3);
  String? get score => rating?.toStringAsFixed(1).replaceAll('.', ',');
  String? get duration {
    final time = minutes;
    if (time == null) return null;
    if (time < 60) return '$time min';
    return '${time ~/ 60} h ${(time % 60).toString().padLeft(2, '0')}';
  }

  Uri? artwork({bool wide = false}) {
    final path = wide ? backdrop ?? poster : poster ?? backdrop;
    if (path == null) return null;
    return Uri.https('image.tmdb.org', '/t/p/${wide ? "w1280" : "w342"}$path');
  }

  static Movie? parse(Object? value) {
    if (value is! Map<String, Object?> || value['adult'] == true) return null;
    final id = value['id'];
    final title = _text(value['title']);
    if (id is! int || id <= 0 || title.isEmpty) return null;
    final date = _text(value['release_date']);
    final vote = value['vote_average'];
    final time = value['runtime'];
    final ids = value['genre_ids'];
    return Movie._(
      id: id,
      title: title,
      overview: _text(value['overview']),
      genreIds: ids is List<Object?>
          ? List.unmodifiable(
              ids.whereType<int>().where(genres.containsKey).toSet(),
            )
          : const [],
      year: RegExp(r'^\d{4}(-\d{2}-\d{2})?$').hasMatch(date)
          ? date.substring(0, 4)
          : null,
      rating: vote is num && vote > 0 && vote <= 10 ? vote.toDouble() : null,
      poster: _image(value['poster_path']),
      backdrop: _image(value['backdrop_path']),
      logo: _image(value['logo_path']),
      minutes: time is int && time > 0 ? time : null,
      trailer: youtubeTrailer(value['trailer_key']),
    );
  }

  Map<String, Object?> toJson() => {
    'id': id,
    'title': title,
    'overview': overview,
    'genre_ids': genreIds,
    'release_date': year,
    'vote_average': rating,
    'poster_path': poster,
    'backdrop_path': backdrop,
    'logo_path': logo,
    'runtime': minutes,
    'trailer_key': trailer?.queryParameters['v'],
  };
}
