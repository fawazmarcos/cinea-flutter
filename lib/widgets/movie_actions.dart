import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/movie_model.dart';
import '../services/movie_service.dart';
import '../state/catalog.dart';
import '../state/watchlist.dart';
import '../theme.dart';

void _message(BuildContext context, String text) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(content: Text(text), duration: const Duration(seconds: 2)),
    );
}

class MovieActions extends StatelessWidget {
  const MovieActions(this.movie, {super.key});
  final Movie movie;

  @override
  Widget build(BuildContext context) {
    final list = context.watch<Watchlist>();
    final saved = list.contains(movie);
    final button = FilledButton.icon(
      style: FilledButton.styleFrom(
        backgroundColor: const Color(0xe6313139),
        foregroundColor: Colors.white,
      ),
      onPressed: !list.canEdit
          ? null
          : () async {
              final success = await list.toggle(movie);
              if (!context.mounted) return;
              _message(
                context,
                success
                    ? saved
                          ? 'Film retiré de ma liste'
                          : 'Film ajouté à ma liste'
                    : 'Impossible de modifier la liste.',
              );
            },
      icon: Icon(saved ? Icons.check_rounded : Icons.add_rounded, size: 21),
      label: Text(saved ? 'Dans ma liste' : 'Ma liste'),
    );
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 10,
      runSpacing: 10,
      children: [
        _TrailerButton(movie, key: ValueKey(movie.id)),
        button,
      ],
    );
  }
}

class _TrailerButton extends StatefulWidget {
  const _TrailerButton(this.movie, {super.key});
  final Movie movie;
  @override
  State<_TrailerButton> createState() => _TrailerButtonState();
}

class _TrailerButtonState extends State<_TrailerButton> {
  bool _busy = false;

  Future<void> _open() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final service = context.read<Catalog>().service;
      // Sur le Web, conserver le geste utilisateur pour l’ouverture du lien.
      final uri = widget.movie.trailer ?? await service.trailer(widget.movie);
      if (!mounted || ModalRoute.of(context)?.isCurrent != true) return;
      if (uri == null) {
        _message(context, 'Aucune bande-annonce disponible.');
        return;
      }
      if (!await launchUrl(uri, mode: LaunchMode.externalApplication) &&
          mounted) {
        _message(context, 'Impossible d’ouvrir YouTube.');
      }
    } on CatalogError catch (error) {
      if (mounted) _message(context, error.message);
    } catch (_) {
      if (mounted) _message(context, 'Impossible d’ouvrir la bande-annonce.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => FilledButton.icon(
    onPressed: _busy ? null : _open,
    icon: _busy
        ? const SizedBox.square(
            dimension: 18,
            child: CircularProgressIndicator(strokeWidth: 2, color: muted),
          )
        : const Icon(Icons.play_arrow_rounded, size: 25),
    label: const Text('Bande-annonce'),
  );
}
