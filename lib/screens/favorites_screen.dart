import 'package:flutter/material.dart';
import '../data/movie_database.dart';
import '../models/movie.dart';
import '../theme.dart';
import '../widgets/movie_list.dart';

class FavoritesScreen extends StatelessWidget {
  final MovieDatabase database;
  const FavoritesScreen(this.database, {super.key});

  @override
  Widget build(BuildContext context) {
    return MovieList(
      database,
      onlyFavorites: true,
      buildResults: (movies) => Column(
        children: [
          for (final movie in movies) ...[
            favoriteRow(context, movie),
            const Divider(color: Colors.white12, height: 24),
          ],
        ],
      ),
    );
  }

  Widget favoriteRow(BuildContext context, Movie movie) {
    final small = screenWidth(context) < 600;
    final posterWidth = small ? 72.0 : 96.0;

    final poster = ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: Image.asset(
        movie.imagePath,
        width: posterWidth,
        height: posterWidth * 1.5,
        fit: BoxFit.cover,
      ),
    );
    final info = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 6,
      children: [
        Text(
          movie.title,
          style: TextStyle(fontSize: small ? 18 : 22, fontWeight: FontWeight.w500),
        ),
        Text('${movie.year}   ${movie.genre}', style: const TextStyle(color: grey)),
        if (!small) Text(movie.director, style: const TextStyle(color: grey)),
      ],
    );
    final heart = IconButton(
      tooltip: 'Убрать из избранного',
      onPressed: () => database.toggleFavorite(movie),
      icon: const Icon(Icons.favorite, color: Colors.white, size: 22),
    );

    return InkWell(
      onTap: () => Navigator.pushNamed(context, '/favorites/${movie.poster}'),
      borderRadius: BorderRadius.circular(8),
      child: screenWidth(context) < 300
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 8,
              children: [
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [poster, heart]),
                info,
              ],
            )
          : Row(
              spacing: small ? 12 : 24,
              children: [
                poster,
                Expanded(child: info),
                heart,
              ],
            ),
    );
  }
}
