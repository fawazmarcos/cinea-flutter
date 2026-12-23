import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../api/tmdb_service.dart';
import '../state/catalog.dart';
import '../theme.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key, required this.onSource});
  final ValueChanged<String?>? onSource;

  @override
  Widget build(BuildContext context) {
    final demo = context.read<Catalog>().service.isDemo;
    return Scaffold(
      appBar: AppBar(title: const Text('À propos')),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: ListView(
              padding: EdgeInsets.all(gutter(context)),
              children: [
                const Text(
                  'CINÉA',
                  style: TextStyle(
                    color: red,
                    fontFamily: 'Bebas Neue',
                    fontSize: 56,
                    letterSpacing: 1,
                  ),
                ),
                Text(
                  'Projet étudiant réalisé avec Flutter. Découvrez des films, consultez leurs fiches et ouvrez leurs bandes-annonces sur YouTube.',
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                const SizedBox(height: 20),
                Text(
                  demo ? 'Catalogue de démonstration' : 'Catalogue en direct',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                Text(
                  demo
                      ? 'Sélection de 26 films. Une connexion est nécessaire pour les affiches et les vidéos. Votre liste reste sur cet appareil.'
                      : 'Données fournies par TMDB. Votre liste reste sur cet appareil.',
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                const SizedBox(height: 28),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Image.asset(
                    'assets/tmdb.png',
                    width: 110,
                    semanticLabel: 'TMDB',
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'This product uses the TMDB API but is not endorsed or certified by TMDB.',
                ),
                const SizedBox(height: 16),
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton(
                    onPressed: () => showLicensePage(
                      context: context,
                      applicationName: 'Cinéa',
                    ),
                    child: const Text('Licences des composants'),
                  ),
                ),
                if (onSource case final change?) ...[
                  const Divider(height: 40),
                  if (demo)
                    _SessionForm(
                      onConnect: (token) {
                        Navigator.pop(context);
                        change(token);
                      },
                    )
                  else
                    FilledButton(
                      onPressed: () {
                        Navigator.pop(context);
                        change(null);
                      },
                      child: const Text('Revenir à la démo'),
                    ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SessionForm extends StatefulWidget {
  const _SessionForm({required this.onConnect});
  final ValueChanged<String> onConnect;
  @override
  State<_SessionForm> createState() => _SessionFormState();
}

class _SessionFormState extends State<_SessionForm> {
  final _token = TextEditingController();
  bool _invalid = false;
  @override
  void dispose() {
    _token.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        'Développement local',
        style: Theme.of(context).textTheme.titleLarge,
      ),
      const SizedBox(height: 8),
      const Text(
        'Utilisez votre propre jeton de lecture TMDB pour cette session. Il est conservé en mémoire jusqu’au retour à la démo ou à la fermeture de l’application.',
      ),
      const SizedBox(height: 16),
      TextField(
        controller: _token,
        obscureText: true,
        autocorrect: false,
        enableSuggestions: false,
        enableIMEPersonalizedLearning: false,
        decoration: InputDecoration(
          labelText: 'Jeton de lecture TMDB',
          errorText: _invalid ? 'Vérifiez le format du jeton.' : null,
          border: const OutlineInputBorder(),
        ),
      ),
      const SizedBox(height: 12),
      FilledButton(
        onPressed: () {
          final token = _token.text.trim();
          if (!TmdbService.validToken(token)) {
            setState(() => _invalid = true);
            return;
          }
          _token.clear();
          widget.onConnect(token);
        },
        child: const Text('Charger le catalogue en direct'),
      ),
    ],
  );
}
