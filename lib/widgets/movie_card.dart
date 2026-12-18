import 'package:flutter/material.dart';
import '../data/movie_database.dart';
import '../models/movie.dart';
import '../theme.dart';

class MovieCard extends StatelessWidget {
  final MovieDatabase database;
  final Movie movie;
  final double width;

  const MovieCard(this.database, this.movie, this.width, {super.key});

  @override
  Widget build(BuildContext context) {
    final saved = database.isFavorite(movie);
    final compact = width < MediaQuery.textScalerOf(context).scale(184);
    final titleStyle = TextStyle(
      fontSize: compact ? 15 : 17,
      fontWeight: FontWeight.w500,
      height: 1.25,
    );
    final infoStyle = TextStyle(fontSize: compact ? 13 : 14, color: grey);

    final poster = ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: Image.asset(
        movie.imagePath,
        width: width,
        height: width * 1.5,
        fit: BoxFit.cover,
        excludeFromSemantics: true,
      ),
    );

    final heart = IconButton(
      tooltip: saved ? 'Убрать из избранного' : 'Добавить в избранное',
      onPressed: () => database.toggleFavorite(movie),
      color: saved || compact ? Colors.white : grey,
      style: IconButton.styleFrom(
        minimumSize: Size.square(compact ? 32 : 44),
        padding: EdgeInsets.zero,
        tapTargetSize: MaterialTapTargetSize.padded,
        backgroundColor: compact ? Colors.black54 : null,
      ),
      icon: Icon(saved ? Icons.favorite : Icons.favorite_border, size: 21),
    );

    final info = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 4,
      children: [
        Text(movie.title, style: titleStyle),
        Text('${movie.year}   ${movie.genre}', style: infoStyle),
      ],
    );

    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: () => Navigator.pushNamed(context, '/movie/${movie.poster}'),
      child: SizedBox(
        width: width,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 12,
          children: [
            if (compact) ...[
              Stack(alignment: Alignment.topRight, children: [poster, heart]),
              info,
            ] else ...[
              poster,
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: info),
                  heart,
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
