import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/movie_model.dart';
import '../state/catalog.dart';
import '../theme.dart';
import '../widgets/movie_actions.dart';
import '../widgets/movie_art.dart';
import '../widgets/movie_section.dart';

void openMovie(BuildContext context, Movie movie) {
  Navigator.of(context).push(
    MaterialPageRoute<void>(builder: (_) => MovieDetailsScreen(movie: movie)),
  );
}

class MovieDetailsScreen extends StatelessWidget {
  const MovieDetailsScreen({super.key, required this.movie});
  final Movie movie;

  @override
  Widget build(BuildContext context) {
    final padding = gutter(context);
    final catalog = context.watch<Catalog>();
    final similar = catalog.all
        .where(
          (other) =>
              other.id != movie.id &&
              other.genreIds.any(movie.genreIds.contains),
        )
        .take(10)
        .toList();
    return Scaffold(
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 960),
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              Stack(
                children: [
                  AspectRatio(
                    aspectRatio: MediaQuery.sizeOf(context).width < 600
                        ? 1.32
                        : 2.25,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        MovieArt(movie, wide: true),
                        const DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Color(0x55000000),
                                Colors.transparent,
                                background,
                              ],
                              stops: [0, .58, 1],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  SafeArea(
                    bottom: false,
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(padding, 8, padding, 0),
                      child: BackButton(
                        style: IconButton.styleFrom(
                          foregroundColor: Colors.white,
                          backgroundColor: Colors.black54,
                          minimumSize: const Size.square(44),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: padding),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      movie.title,
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 12),
                    MovieInfo(movie),
                    const SizedBox(height: 24),
                    MovieActions(movie),
                    const SizedBox(height: 26),
                    Text(
                      'Synopsis',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      movie.overview.isEmpty
                          ? 'Aucun résumé disponible.'
                          : movie.overview,
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                    const SizedBox(height: 18),
                  ],
                ),
              ),
              if (similar.isNotEmpty)
                MovieSection(
                  title: 'Dans le même genre',
                  movies: similar,
                  onMovie: (other) => openMovie(context, other),
                ),
              SizedBox(height: MediaQuery.paddingOf(context).bottom + 22),
            ],
          ),
        ),
      ),
    );
  }
}
