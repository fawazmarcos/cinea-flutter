import 'package:flutter/material.dart';

import '../models/movie_model.dart';
import '../theme.dart';
import 'movie_art.dart';

class MoviePoster extends StatelessWidget {
  const MoviePoster(this.movie, {super.key, required this.onMovie});
  final Movie movie;
  final ValueChanged<Movie> onMovie;
  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: movie.title,
      button: true,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: Stack(
          fit: StackFit.expand,
          children: [
            ExcludeSemantics(child: MovieArt(movie)),
            Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () => onMovie(movie),
                focusColor: Colors.white30,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class MovieSection extends StatelessWidget {
  const MovieSection({
    super.key,
    required this.title,
    required this.movies,
    required this.onMovie,
    this.onMore,
  });
  final String title;
  final List<Movie> movies;
  final ValueChanged<Movie> onMovie;
  final VoidCallback? onMore;

  @override
  Widget build(BuildContext context) {
    final padding = gutter(context);
    final width = (MediaQuery.sizeOf(context).width * .307).clamp(107.0, 176.0);
    return Padding(
      padding: const EdgeInsets.only(top: 10, bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.only(left: padding, right: padding - 8),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                if (onMore != null)
                  TextButton(
                    style: TextButton.styleFrom(foregroundColor: muted),
                    onPressed: onMore,
                    child: const Text('Tout voir'),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          SizedBox(
            height: width * 1.5,
            child: ListView.separated(
              key: PageStorageKey(title),
              primary: false,
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.symmetric(horizontal: padding),
              itemCount: movies.length,
              separatorBuilder: (_, _) => const SizedBox(width: 11),
              itemBuilder: (_, i) => SizedBox(
                width: width,
                child: MoviePoster(movies[i], onMovie: onMovie),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class MovieGrid extends StatelessWidget {
  const MovieGrid(this.movies, {super.key, required this.onMovie});
  final List<Movie> movies;
  final ValueChanged<Movie> onMovie;
  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    return GridView.builder(
      padding: EdgeInsets.symmetric(horizontal: gutter(context), vertical: 18),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: width < 350
            ? 2
            : width < 610
            ? 3
            : (width / 164).round().clamp(4, 12),
        childAspectRatio: 2 / 3,
        crossAxisSpacing: 12,
        mainAxisSpacing: 15,
      ),
      itemCount: movies.length,
      itemBuilder: (_, i) => MoviePoster(movies[i], onMovie: onMovie),
    );
  }
}
