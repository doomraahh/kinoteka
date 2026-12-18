import 'package:flutter/material.dart';
import '../data/movie_database.dart';
import '../models/movie.dart';
import '../theme.dart';

class DetailsScreen extends StatelessWidget {
  final MovieDatabase database;
  final Movie movie;
  final bool fromFavorites;

  const DetailsScreen(this.database, this.movie, {super.key, this.fromFavorites = false});

  @override
  Widget build(BuildContext context) {
    final small = screenWidth(context) < 600;
    final compact = screenWidth(context) < 960 || MediaQuery.sizeOf(context).height < 520;
    final posterWidth = compact ? 184.0 : 312.0;
    final poster = ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: Image.asset(
        movie.imagePath,
        width: posterWidth,
        height: posterWidth * 1.5,
        fit: BoxFit.cover,
      ),
    );

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SizedBox(
            width: 1080,
            child: ListView(
              padding: EdgeInsets.all(compact ? 16 : 40),
              children: [
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text(fromFavorites ? 'К избранному' : 'В каталог'),
                    ),
                    if (fromFavorites)
                      TextButton(
                        onPressed: () => Navigator.popUntil(context, (route) => route.isFirst),
                        child: const Text('В каталог'),
                      )
                    else
                      TextButton.icon(
                        onPressed: () => Navigator.pushReplacementNamed(context, '/favorites'),
                        icon: const Icon(Icons.favorite_border, size: 21),
                        label: const Text('Избранное'),
                      ),
                  ],
                ),
                SizedBox(height: compact ? 16 : 32),
                if (small) ...[
                  Center(child: poster),
                  const SizedBox(height: 24),
                  movieInfo(true),
                ] else
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: compact ? 24 : 40,
                    children: [
                      poster,
                      Expanded(child: movieInfo(compact)),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget movieInfo(bool small) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          movie.title,
          style: TextStyle(fontSize: small ? 28 : 40, fontWeight: FontWeight.w500, height: 1.15),
        ),
        const SizedBox(height: 12),
        Text('${movie.year}   ${movie.genre}', style: const TextStyle(fontSize: 16, color: grey)),
        SizedBox(height: small ? 16 : 24),
        Text(movie.description, style: const TextStyle(fontSize: 17, height: 1.5)),
        SizedBox(height: small ? 16 : 24),
        const Text('Режиссура', style: TextStyle(color: grey)),
        const SizedBox(height: 4),
        Text(movie.director, style: const TextStyle(fontSize: 17)),
        SizedBox(height: small ? 16 : 32),
        ListenableBuilder(
          listenable: database,
          builder: (context, child) {
            final saved = database.isFavorite(movie);
            return FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: saved ? surface : Colors.white,
                foregroundColor: saved ? Colors.white : Colors.black,
                minimumSize: const Size(0, 48),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              ),
              onPressed: () => database.toggleFavorite(movie),
              icon: Icon(saved ? Icons.favorite : Icons.favorite_border, size: 21),
              label: Text(
                saved ? 'Убрать из избранного' : 'В избранное',
                style: const TextStyle(fontSize: 16),
              ),
            );
          },
        ),
      ],
    );
  }
}
