import 'package:flutter/material.dart';
import '../data/movie_database.dart';
import '../models/movie.dart';
import '../theme.dart';

class MovieList extends StatefulWidget {
  final MovieDatabase database;
  final bool onlyFavorites;
  final Widget Function(List<Movie>) buildResults;

  const MovieList(
    this.database, {
    super.key,
    this.onlyFavorites = false,
    required this.buildResults,
  });

  @override
  State<MovieList> createState() => _MovieListState();
}

class _MovieListState extends State<MovieList> {
  final search = TextEditingController();
  String genre = 'Все жанры';

  bool get onlyFavorites => widget.onlyFavorites;
  double get width => screenWidth(context);

  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  String prepareText(String text) {
    return text.trim().toLowerCase().replaceAll('ё', 'е');
  }

  List<Movie> findMovies() {
    final result = <Movie>[];
    final query = prepareText(search.text);

    for (final movie in widget.database.movies) {
      final matchesTitle = prepareText(movie.title).contains(query);
      final matchesGenre = genre == 'Все жанры' || movie.genre == genre;
      final matchesPage = !onlyFavorites || widget.database.isFavorite(movie);

      if (matchesTitle && matchesGenre && matchesPage) {
        result.add(movie);
      }
    }
    return result;
  }

  void resetFilters() {
    search.clear();
    genre = 'Все жанры';
  }

  void switchPage() {
    if (onlyFavorites) {
      Navigator.pop(context);
    } else {
      Navigator.pushNamed(context, '/favorites');
    }
  }

  @override
  Widget build(BuildContext context) {
    final small = width < 720;
    final wide = width >= 1024 && MediaQuery.textScalerOf(context).scale(1) <= 1.25;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SizedBox(
            width: 1280,
            child: ListenableBuilder(
              listenable: widget.database,
              builder: (context, child) {
                final films = findMovies();
                return ListView(
                  padding: small
                      ? const EdgeInsets.all(16)
                      : const EdgeInsets.symmetric(horizontal: 40, vertical: 32),
                  children: [
                    header(small, wide),
                    if (!wide) const SizedBox(height: 16),
                    if (!wide) filters(),
                    SizedBox(height: small ? 16 : 24),
                    if (films.isEmpty) emptyMessage() else widget.buildResults(films),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget header(bool small, bool wide) {
    String title = small ? 'Фильмы' : 'Каталог фильмов';
    if (onlyFavorites) title = 'Избранное';

    final heading = Text(
      title,
      style: TextStyle(fontSize: small ? 26 : 32, fontWeight: FontWeight.w500),
    );

    final button = TextButton.icon(
      onPressed: switchPage,
      icon: onlyFavorites ? null : const Icon(Icons.favorite_border, size: 21),
      label: Text(onlyFavorites ? 'В каталог' : 'Избранное', style: const TextStyle(fontSize: 16)),
    );

    if (width < 280 && onlyFavorites) {
      return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [heading, button]);
    }

    return Row(
      spacing: 16,
      children: [
        Expanded(child: heading),
        if (wide) SizedBox(width: 428, child: filters()),
        if (width < 350 && !onlyFavorites)
          IconButton(
            onPressed: switchPage,
            tooltip: 'Избранное',
            icon: const Icon(Icons.favorite_border),
          )
        else
          SizedBox(width: wide ? MediaQuery.textScalerOf(context).scale(148) : null, child: button),
      ],
    );
  }

  Widget filters() {
    final genres = {'Все жанры', for (final movie in widget.database.movies) movie.genre};
    final field = TextField(
      controller: search,
      onChanged: (_) => setState(() {}),
      style: const TextStyle(fontSize: 15),
      decoration: InputDecoration(
        hintText: width < 210 ? 'Поиск' : 'Поиск по названию',
        hintStyle: const TextStyle(color: grey),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: grey),
        ),
        filled: true,
        fillColor: surface,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide.none,
        ),
        suffixIcon: search.text.isEmpty
            ? null
            : TextButton(onPressed: () => setState(search.clear), child: const Text('Очистить')),
      ),
    );

    final menu = PopupMenuButton<String>(
      tooltip: 'Выбрать жанр',
      position: PopupMenuPosition.under,
      onSelected: (name) => setState(() => genre = name),
      itemBuilder: (_) => [
        for (final name in genres) PopupMenuItem(value: name, height: 44, child: Text(name)),
      ],
      child: SizedBox(
        width: MediaQuery.textScalerOf(context).scale(112),
        height: 48,
        child: Center(child: Text(genre, style: const TextStyle(fontSize: 16))),
      ),
    );

    if (width < 350) {
      return Column(spacing: 12, children: [field, menu]);
    }
    return Row(
      spacing: 16,
      children: [
        Expanded(child: field),
        menu,
      ],
    );
  }

  Widget emptyMessage() {
    final emptyFavorites = onlyFavorites && !widget.database.movies.any(widget.database.isFavorite);
    return Padding(
      padding: const EdgeInsets.only(top: 56),
      child: Column(
        children: [
          Text(
            emptyFavorites ? 'В избранном пока пусто' : 'Фильмы не найдены',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 22),
          ),
          if (!emptyFavorites)
            TextButton(
              onPressed: () => setState(resetFilters),
              child: const Text('Сбросить фильтры'),
            ),
        ],
      ),
    );
  }
}
