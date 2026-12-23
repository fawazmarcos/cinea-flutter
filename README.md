# Cinéa

[![Vérifications Flutter](https://github.com/fawazmarcos/cinea-flutter/actions/workflows/flutter.yml/badge.svg)](https://github.com/fawazmarcos/cinea-flutter/actions/workflows/flutter.yml)

Cinéa est une application Flutter de découverte de films inspirée de Netflix. Cherchez un titre, explorez un genre, ouvrez une bande-annonce sur YouTube et gardez les films à voir dans une liste personnelle.

Projet académique de programmation mobile et de sécurité applicative. Cette version reprend le travail initial d’un étudiant et les améliorations apportées pendant la revue pédagogique. Cinéa est indépendant de Netflix et ne diffuse aucun film intégral.

<p align="center">
  <img src="docs/screenshots/accueil.png" width="31%" alt="Accueil avec Dune à la une et affiches populaires">
  <img src="docs/screenshots/explorer.png" width="31%" alt="Recherche et sélection par genre">
  <img src="docs/screenshots/fiche.png" width="31%" alt="Fiche de Dune avec résumé et films similaires">
</p>

[Voir l’accueil sur grand écran](docs/screenshots/grand-ecran.png)

## Lancer la démo

Utilisez Flutter 3.44.4 et Dart 3.12.2, les versions utilisées pour les vérifications du projet. Vérifiez l’installation avec `flutter doctor`.

```sh
git clone https://github.com/fawazmarcos/cinea-flutter.git
cd cinea-flutter
flutter pub get
flutter run -d chrome
```

Pour Android ou iOS, démarrez un émulateur ou un simulateur, puis lancez `flutter run`. Le simulateur iOS nécessite macOS et Xcode. La distribution mobile nécessite vos propres identifiants d’application et de signature.

La démo démarre sans compte ni jeton. Les fiches de 26 films sont intégrées à l’application. Les affiches proviennent du CDN de TMDB et les bandes-annonces s’ouvrent dans une application externe. Ces deux fonctions nécessitent une connexion. Les notes et les liens de la démo correspondent à une sélection figée.

### Essai en une minute

1. Balayez la sélection de l’accueil et ouvrez une fiche en touchant l’image.
2. Ajoutez un film à **Ma liste**, puis relancez l’application pour vérifier sa conservation locale.
3. Dans **Explorer**, saisissez `evades` pour retrouver *Les Évadés*. Combinez le titre avec le filtre **Drame**.
4. Effacez la recherche, choisissez un autre film et ouvrez sa **Bande-annonce**.

## Tester les données TMDB en direct

Dans un lancement **natif en mode debug** avec `flutter run`, ouvrez **ⓘ → À propos → Développement local**. Saisissez votre propre [jeton de lecture TMDB](https://developer.themoviedb.org/docs/authentication-application) sans le préfixe `Bearer`. Sélectionnez **Charger le catalogue en direct**. Pour fermer la session, utilisez **Revenir à la démo** dans le même écran.

Le jeton est utilisé en mémoire pour la session. Il ne figure ni dans le dépôt, ni dans les paramètres de compilation, ni dans les préférences locales. Les versions Web et de distribution proposent la démo seule. Pour un service public alimenté en direct avec un identifiant partagé, gardez cet identifiant sur un serveur qui contrôle les requêtes et les quotas. [Recommandations Flutter sur les secrets](https://docs.flutter.dev/deployment/obfuscate).

Le client Dio utilise uniquement des requêtes GET vers `https://api.themoviedb.org/3`. Il limite les temps d’attente et désactive les redirections. Les erreurs d’accès, les limites de débit et les données invalides donnent lieu à des messages distincts.

| Ressource | Utilisation |
| --- | --- |
| `/movie/popular` | Sélection et films populaires |
| `/movie/top_rated` | Films les mieux notés |
| `/movie/upcoming` | Prochaines sorties |
| `/movie/{id}/videos` | Bandes-annonces en français puis en anglais si nécessaire |

La recherche et les suggestions travaillent sur les films déjà chargés. En direct, chaque rubrique utilise la première page de TMDB. Une rubrique en erreur peut être rechargée séparément. Si une actualisation échoue, les résultats précédents restent visibles.

## Organisation du code

| Emplacement | Responsabilité |
| --- | --- |
| [lib/models](lib/models) | Vérifier la structure des fiches et les identifiants des médias. |
| [lib/services](lib/services) et [lib/api](lib/api) | Fournir les films depuis un fichier local ou TMDB et traduire les erreurs réseau. |
| [lib/state](lib/state) | Coordonner les chargements avec Provider et sauvegarder les fiches de la liste avec SharedPreferences. |
| [lib/screens](lib/screens) et [lib/widgets](lib/widgets) | Afficher le catalogue, les résultats et les détails avec Material 3. |
| [test](test) | Simuler les réponses HTTP et le stockage, puis vérifier les parcours et les tailles d’écran. |

## Vérifier une modification

```sh
flutter pub get --enforce-lockfile
dart format --output=none --set-exit-if-changed lib test
flutter analyze --no-pub
flutter test --no-pub
flutter build web --release --no-pub --no-web-resources-cdn
```

Les tests se passent de compte TMDB. [GitHub Actions](.github/workflows/flutter.yml) exécute ces contrôles sur les propositions de modification et les envois vers `main`.

## Crédits

<img src="assets/tmdb.png" width="110" alt="TMDB">

This product uses the TMDB API but is not endorsed or certified by TMDB.

Les métadonnées, affiches, visuels et notes proviennent de [TMDB](https://www.themoviedb.org). Les œuvres et marques appartiennent à leurs titulaires respectifs. Voir les [conditions d’attribution TMDB](https://developer.themoviedb.org/docs/faq).

Les polices [Manrope](assets/fonts/manrope-OFL.txt) et [Bebas Neue](assets/fonts/bebasneue-OFL.txt) sont fournies sous licence SIL Open Font License.
