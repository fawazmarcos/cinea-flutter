import 'package:flutter/material.dart';

import '../models/movie_model.dart';
import '../theme.dart';

class MovieArt extends StatelessWidget {
  const MovieArt(this.movie, {super.key, this.wide = false});
  final Movie movie;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final link = movie.artwork(wide: wide);
    final fallback = ColoredBox(
      color: surface,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: wide
              ? const Icon(Icons.movie_outlined, color: muted, size: 44)
              : Text(
                  movie.title,
                  maxLines: 4,
                  textAlign: TextAlign.center,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
        ),
      ),
    );
    if (link == null) return fallback;
    return Image.network(
      link.toString(),
      fit: BoxFit.cover,
      excludeFromSemantics: true,
      errorBuilder: (_, _, _) => fallback,
      frameBuilder: (_, child, frame, sync) =>
          frame == null && !sync ? const ColoredBox(color: surface) : child,
    );
  }
}

class MovieInfo extends StatelessWidget {
  const MovieInfo(this.movie, {super.key, this.center = false});
  final Movie movie;
  final bool center;

  @override
  Widget build(BuildContext context) {
    final labels = [
      ?movie.year,
      ?movie.duration,
      if (movie.score != null) '★ ${movie.score}',
      if (movie.categories.isNotEmpty) movie.categories.first,
    ];
    return Text(
      labels.join('   •   '),
      textAlign: center ? TextAlign.center : TextAlign.start,
      style: const TextStyle(
        fontWeight: FontWeight.w600,
        fontSize: 13,
        color: Color(0xffeeeeef),
        shadows: [Shadow(blurRadius: 6)],
      ),
    );
  }
}
