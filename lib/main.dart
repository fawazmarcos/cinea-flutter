import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'api/tmdb_service.dart';
import 'screens/home_screen.dart';
import 'services/movie_service.dart';
import 'state/catalog.dart';
import 'state/watchlist.dart';
import 'theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  for (final family in ['manrope', 'bebasneue']) {
    LicenseRegistry.addLicense(() async* {
      final text = await rootBundle.loadString('assets/fonts/$family-OFL.txt');
      yield LicenseEntryWithLineBreaks([family], text);
    });
  }
  runApp(
    CineaApp(service: DemoService(), preferences: SharedPreferencesAsync()),
  );
}

class CineaApp extends StatefulWidget {
  const CineaApp({super.key, required this.service, required this.preferences});

  final MovieService service;
  final SharedPreferencesAsync preferences;

  @override
  State<CineaApp> createState() => _CineaAppState();
}

class _CineaAppState extends State<CineaApp> {
  late MovieService _service = widget.service;

  void _switchSource(String? token) {
    setState(
      () => _service = token == null ? DemoService() : TmdbService(token),
    );
  }

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    create: (_) => Watchlist(widget.preferences)..restore(),
    lazy: false,
    child: ChangeNotifierProvider(
      key: ObjectKey(_service),
      create: (_) => Catalog(_service)..refresh(),
      child: MaterialApp(
        title: 'Cinéa',
        locale: const Locale('fr'),
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        supportedLocales: const [Locale('fr')],
        theme: cinemaTheme(),
        debugShowCheckedModeBanner: false,
        home: HomeScreen(
          onSource: kDebugMode && !kIsWeb ? _switchSource : null,
        ),
      ),
    ),
  );
}
