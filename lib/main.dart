import 'package:flutter/material.dart';
import 'package:sembast_web/sembast_web.dart';
import 'data/movie_database.dart';
import 'screens/catalog_screen.dart';
import 'screens/details_screen.dart';
import 'screens/favorites_screen.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final database = await MovieDatabase.open(databaseFactoryWeb);
  runApp(Kinoteka(database));
}

class Kinoteka extends StatelessWidget {
  final MovieDatabase database;

  const Kinoteka(this.database, {super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Кинотека',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        fontFamily: 'Roboto',
        scaffoldBackgroundColor: const Color(0xFF101010),
        colorScheme: const ColorScheme.dark(primary: Colors.white, surface: surface),
      ),
      routes: {
        '/': (_) => CatalogScreen(database),
        '/favorites': (_) => FavoritesScreen(database),
        for (final movie in database.movies)
          '/movie/${movie.poster}': (_) => DetailsScreen(database, movie),
        for (final movie in database.movies)
          '/favorites/${movie.poster}': (_) => DetailsScreen(database, movie, fromFavorites: true),
      },
    );
  }
}
