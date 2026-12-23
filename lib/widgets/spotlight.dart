import 'package:flutter/material.dart';

import '../models/movie_model.dart';
import '../theme.dart';
import 'movie_actions.dart';
import 'movie_art.dart';

class Spotlight extends StatefulWidget {
  const Spotlight({super.key, required this.movies, required this.onMovie});
  final List<Movie> movies;
  final ValueChanged<Movie> onMovie;

  @override
  State<Spotlight> createState() => _SpotlightState();
}

class _SpotlightState extends State<Spotlight> {
  final _pager = PageController();
  int _index = 0;

  @override
  void dispose() {
    _pager.dispose();
    super.dispose();
  }

  void _show(int index) {
    _pager.animateToPage(
      index,
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final wide = size.width >= 760;
    final count = widget.movies.length;
    final selected = _index.clamp(0, count - 1);
    final movie = widget.movies[selected];
    final height = wide
        ? (size.width * .42).clamp(365.0, 540.0)
        : (size.width * 1.07).clamp(330.0, 510.0);
    final padding = gutter(context);
    return Stack(
      alignment: Alignment.bottomCenter,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 72),
          child: SizedBox(
            height: height,
            child: PageView.builder(
              controller: _pager,
              itemCount: count,
              onPageChanged: (index) => setState(() => _index = index),
              itemBuilder: (_, index) {
                final current = widget.movies[index];
                return Semantics(
                  button: true,
                  label: 'Voir la fiche de ${current.title}',
                  child: GestureDetector(
                    onTap: () => widget.onMovie(current),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        MovieArt(current, wide: true),
                        const DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Color(0x99000000),
                                Colors.transparent,
                                Colors.transparent,
                                Color(0x990a0a0d),
                                background,
                              ],
                              stops: [0, .26, .49, .8, 1],
                            ),
                          ),
                        ),
                        if (wide)
                          const DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [Color(0xcc0a0a0d), Colors.transparent],
                                stops: [0, .65],
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: padding),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: wide
                ? CrossAxisAlignment.start
                : CrossAxisAlignment.center,
            children: [
              SizedBox(height: height * .54),
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: wide ? size.width * .55 : 520,
                ),
                child: InkWell(
                  onTap: () => widget.onMovie(movie),
                  child: Column(
                    crossAxisAlignment: wide
                        ? CrossAxisAlignment.start
                        : CrossAxisAlignment.center,
                    children: [
                      _MovieTitle(movie, wide: wide),
                      const SizedBox(height: 14),
                      MovieInfo(movie, center: !wide),
                    ],
                  ),
                ),
              ),
              if (wide && movie.overview.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: SizedBox(
                    width: 460,
                    child: Text(
                      movie.overview.split('. ').first +
                          (movie.overview.contains('. ') ? '.' : ''),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                  ),
                ),
              const SizedBox(height: 18),
              MovieActions(movie),
              const SizedBox(height: 6),
              Row(
                mainAxisAlignment: wide
                    ? MainAxisAlignment.start
                    : MainAxisAlignment.center,
                children: [
                  if (wide && count > 1)
                    IconButton(
                      tooltip: 'Film précédent',
                      onPressed: () => _show((selected - 1) % count),
                      icon: const Icon(Icons.chevron_left_rounded),
                    ),
                  for (int i = 0; i < count; i++)
                    Semantics(
                      selected: i == selected,
                      button: true,
                      label: widget.movies[i].title,
                      child: InkWell(
                        onTap: () => _show(i),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: 16,
                            horizontal: 5,
                          ),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 220),
                            width: i == selected ? 21 : 6,
                            height: 6,
                            decoration: BoxDecoration(
                              color: i == selected ? red : Colors.white38,
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                        ),
                      ),
                    ),
                  if (wide && count > 1)
                    IconButton(
                      tooltip: 'Film suivant',
                      onPressed: () => _show((selected + 1) % count),
                      icon: const Icon(Icons.chevron_right_rounded),
                    ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _MovieTitle extends StatelessWidget {
  const _MovieTitle(this.movie, {required this.wide});
  final Movie movie;
  final bool wide;
  @override
  Widget build(BuildContext context) {
    final text = Text(
      movie.title,
      textAlign: wide ? TextAlign.left : TextAlign.center,
      style: Theme.of(context).textTheme.headlineMedium!.copyWith(
        fontSize: wide ? 44 : 32,
        shadows: const [Shadow(blurRadius: 16)],
      ),
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
    );
    final logo = movie.logo;
    if (logo == null) return text;
    return Image.network(
      Uri.https('image.tmdb.org', '/t/p/w500$logo').toString(),
      width: wide ? 320 : 238,
      height: wide ? 62 : 46,
      semanticLabel: movie.title,
      fit: BoxFit.contain,
      errorBuilder: (_, _, _) => text,
    );
  }
}
