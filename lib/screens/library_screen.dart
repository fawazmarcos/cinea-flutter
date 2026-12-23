import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/movie_model.dart';
import '../state/catalog.dart';
import '../state/watchlist.dart';
import '../theme.dart';
import '../widgets/movie_section.dart';
import '../widgets/status_message.dart';
import 'movie_details_screen.dart';

String _normalize(String input) => input
    .toLowerCase()
    .trim()
    .replaceAll(RegExp('[éèêë]'), 'e')
    .replaceAll(RegExp('[àâä]'), 'a')
    .replaceAll(RegExp('[îï]'), 'i')
    .replaceAll(RegExp('[ôö]'), 'o')
    .replaceAll(RegExp('[ùûü]'), 'u')
    .replaceAll('ç', 'c')
    .replaceAll('œ', 'oe')
    .replaceAll(RegExp('[’–—-]'), ' ')
    .replaceAll("'", ' ');

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key, this.autofocus = false});
  final bool autofocus;
  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final _query = TextEditingController();
  int? _genre;

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final catalog = context.watch<Catalog>();
    final all = catalog.all;
    final available = all.expand((m) => m.genreIds).toSet();
    final selected = available.contains(_genre) ? _genre : null;
    final query = _normalize(_query.text);
    final result = all
        .where(
          (m) =>
              (selected == null || m.genreIds.contains(selected)) &&
              _normalize(m.title).contains(query),
        )
        .toList();
    final padding = gutter(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Explorer'),
        centerTitle: false,
        titleSpacing: padding,
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: padding, vertical: 8),
              child: TextField(
                controller: _query,
                autofocus: widget.autofocus,
                onChanged: (_) => setState(() {}),
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: 'Rechercher dans le catalogue',
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: _query.text.isEmpty
                      ? null
                      : IconButton(
                          tooltip: 'Effacer',
                          icon: const Icon(Icons.close_rounded),
                          onPressed: () => setState(_query.clear),
                        ),
                  filled: true,
                  fillColor: surface,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
            if (all.isNotEmpty)
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: EdgeInsets.symmetric(horizontal: padding),
                child: Row(
                  children: [
                    for (final id in [null, ...available])
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(genres[id] ?? 'Tous'),
                          selected: selected == id,
                          showCheckmark: false,
                          selectedColor: Colors.white,
                          backgroundColor: surface,
                          labelStyle: TextStyle(
                            color: selected == id ? Colors.black : Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
                          shape: const StadiumBorder(),
                          side: BorderSide.none,
                          onSelected: (_) => setState(() => _genre = id),
                        ),
                      ),
                  ],
                ),
              ),
            Expanded(
              child: result.isEmpty
                  ? Center(
                      child: SingleChildScrollView(
                        child: all.isEmpty
                            ? catalog.busy
                                  ? const CircularProgressIndicator()
                                  : StatusMessage(
                                      'Catalogue indisponible.',
                                      retry: catalog.refresh,
                                    )
                            : const StatusMessage(
                                'Aucun film trouvé. Essayez un autre titre ou genre.',
                                icon: Icons.search_off_rounded,
                              ),
                      ),
                    )
                  : MovieGrid(
                      result,
                      key: ValueKey((query, selected)),
                      onMovie: (m) => openMovie(context, m),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class WatchlistScreen extends StatelessWidget {
  const WatchlistScreen({super.key, required this.explore});
  final VoidCallback explore;

  @override
  Widget build(BuildContext context) {
    final list = context.watch<Watchlist>();
    final movies = list.items;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ma liste'),
        centerTitle: false,
        titleSpacing: gutter(context),
      ),
      body: SafeArea(
        top: false,
        child: movies.isNotEmpty
            ? MovieGrid(movies, onMovie: (m) => openMovie(context, m))
            : Center(
                child: SingleChildScrollView(
                  child: list.failed
                      ? StatusMessage(
                          'Lecture de la liste impossible.',
                          retry: list.restore,
                        )
                      : !list.ready
                      ? const CircularProgressIndicator()
                      : StatusMessage(
                          'Retrouvez ici les films que vous ajoutez à votre liste.',
                          icon: Icons.bookmark_border_rounded,
                          action: 'Explorer les films',
                          retry: explore,
                        ),
                ),
              ),
      ),
    );
  }
}
