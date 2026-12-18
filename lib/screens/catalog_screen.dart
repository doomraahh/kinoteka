import 'package:flutter/material.dart';
import '../data/movie_database.dart';
import '../widgets/movie_card.dart';
import '../widgets/movie_list.dart';
import '../theme.dart';

class CatalogScreen extends StatelessWidget {
  final MovieDatabase database;
  const CatalogScreen(this.database, {super.key});

  @override
  Widget build(BuildContext context) {
    final small = screenWidth(context) < 720;
    return MovieList(
      database,
      buildResults: (films) {
        return LayoutBuilder(
          builder: (context, size) {
            final gap = small ? 16.0 : 24.0;
            final available = size.maxWidth / MediaQuery.textScalerOf(context).scale(1);
            int columns = (available / 198).floor().clamp(2, 5);
            if (available < 288) columns = 1;
            final width = (size.maxWidth - gap * (columns - 1)) / columns;

            return Wrap(
              spacing: gap,
              runSpacing: small ? 20 : 32,
              children: [for (final movie in films) MovieCard(database, movie, width)],
            );
          },
        );
      },
    );
  }
}
