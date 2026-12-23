import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/movie_model.dart';
import '../state/catalog.dart';
import '../theme.dart';
import '../widgets/movie_section.dart';
import '../widgets/spotlight.dart';
import '../widgets/status_message.dart';
import 'about_screen.dart';
import 'library_screen.dart';
import 'movie_details_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, this.onSource});
  final ValueChanged<String?>? onSource;
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _tab = 0;
  bool _focusSearch = false;

  void _select(int tab, {bool search = false}) {
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() {
      _tab = tab;
      _focusSearch = search;
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: switch (_tab) {
      1 => ExploreScreen(autofocus: _focusSearch),
      2 => WatchlistScreen(explore: () => _select(1)),
      _ => _Discover(
        onSearch: () => _select(1, search: true),
        onAbout: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => AboutScreen(onSource: widget.onSource),
          ),
        ),
      ),
    },
    bottomNavigationBar: DecoratedBox(
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: Colors.white12)),
      ),
      child: SafeArea(
        top: false,
        bottom: false,
        child: NavigationBar(
          selectedIndex: _tab,
          onDestinationSelected: _select,
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home_rounded),
              label: 'Accueil',
            ),
            NavigationDestination(
              icon: Icon(Icons.explore_outlined),
              selectedIcon: Icon(Icons.explore_rounded),
              label: 'Explorer',
            ),
            NavigationDestination(
              icon: Icon(Icons.bookmark_border_rounded),
              selectedIcon: Icon(Icons.bookmark_rounded),
              label: 'Ma liste',
            ),
          ],
        ),
      ),
    ),
  );
}

class _Discover extends StatelessWidget {
  const _Discover({required this.onSearch, required this.onAbout});
  final VoidCallback onSearch;
  final VoidCallback onAbout;

  @override
  Widget build(BuildContext context) {
    final catalog = context.watch<Catalog>();
    final all = catalog.all;
    final padding = gutter(context);
    final featured = all.take(5).toList();
    return RefreshIndicator(
      onRefresh: catalog.refresh,
      child: ListView(
        key: const PageStorageKey('home'),
        padding: EdgeInsets.zero,
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          Stack(
            children: [
              if (featured.isNotEmpty)
                Spotlight(
                  key: ValueKey(featured.map((m) => m.id).join(',')),
                  movies: featured,
                  onMovie: (m) => openMovie(context, m),
                )
              else
                SizedBox(height: MediaQuery.paddingOf(context).top + 76),
              SafeArea(
                bottom: false,
                child: Padding(
                  padding: EdgeInsets.fromLTRB(padding, 6, padding - 8, 0),
                  child: Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'CINÉA',
                          maxLines: 1,
                          style: TextStyle(
                            fontFamily: 'Bebas Neue',
                            fontSize: 38,
                            color: red,
                            letterSpacing: .8,
                            shadows: [Shadow(blurRadius: 8)],
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: 'Rechercher',
                        onPressed: onSearch,
                        icon: const Icon(
                          Icons.search_rounded,
                          size: 29,
                          color: Colors.white,
                        ),
                      ),
                      IconButton(
                        tooltip: 'À propos',
                        onPressed: onAbout,
                        icon: const Icon(
                          Icons.info_outline_rounded,
                          size: 25,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          if (all.isEmpty)
            SizedBox(
              height: MediaQuery.sizeOf(context).height * .58,
              child: Center(
                child: SingleChildScrollView(
                  child: catalog.busy
                      ? const CircularProgressIndicator()
                      : StatusMessage(
                          Collection.values
                                  .map(catalog.error)
                                  .nonNulls
                                  .firstOrNull
                                  ?.message ??
                              'Aucun film disponible.',
                          retry: catalog.refresh,
                        ),
                ),
              ),
            )
          else
            for (final key in Collection.values) _Shelf(collection: key),
          const SizedBox(height: 22),
        ],
      ),
    );
  }
}

class _Shelf extends StatelessWidget {
  const _Shelf({required this.collection});
  final Collection collection;

  @override
  Widget build(BuildContext context) {
    final catalog = context.watch<Catalog>();
    final title = catalog.title(collection);
    final items = catalog.movies(collection);
    final error = catalog.error(collection);
    final movies = collection == Collection.popular && items.length > 1
        ? items.skip(1).toList()
        : items;
    return Column(
      children: [
        if (movies.isNotEmpty)
          MovieSection(
            title: title,
            movies: movies,
            onMovie: (m) => openMovie(context, m),
            onMore: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (context) => Scaffold(
                  appBar: AppBar(title: Text(title)),
                  body: SafeArea(
                    child: MovieGrid(
                      items,
                      onMovie: (m) => openMovie(context, m),
                    ),
                  ),
                ),
              ),
            ),
          ),
        if (error != null)
          StatusMessage(
            '$title · ${error.message}',
            retry: () => catalog.load(collection),
          )
        else if (items.isEmpty && catalog.loading(collection))
          const LinearProgressIndicator(),
      ],
    );
  }
}
