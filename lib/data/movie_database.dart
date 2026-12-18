import 'package:flutter/foundation.dart';
import 'package:sembast/sembast.dart';
import '../models/movie.dart';
import 'initial_movies.dart';

class MovieDatabase extends ChangeNotifier {
  final Database _db;
  final _films = intMapStoreFactory.store('movies');
  final _favorites = StoreRef<String, bool>('favorites');

  final movies = <Movie>[];
  final _favoriteIds = <String>{};

  MovieDatabase._(this._db);

  static Future<MovieDatabase> open(DatabaseFactory factory) async {
    final db = await factory.openDatabase('kinoteka.db');
    final catalog = MovieDatabase._(db);
    await catalog._readMovies();
    return catalog;
  }

  Future<void> _readMovies() async {
    await _db.transaction((transaction) async {
      if (await _films.count(transaction) == 0) {
        for (final movie in initialMovies) {
          await _films.add(transaction, movie.toMap());
        }
      }
    });

    final records = await _films.find(_db);
    for (final record in records) {
      movies.add(Movie.fromMap(record.value));
    }
    _favoriteIds.addAll(await _favorites.findKeys(_db));
  }

  bool isFavorite(Movie movie) => _favoriteIds.contains(movie.poster);

  Future<void> toggleFavorite(Movie movie) async {
    final id = movie.poster;
    final record = _favorites.record(id);
    final saved = await _db.transaction((transaction) async {
      if (await record.exists(transaction)) {
        await record.delete(transaction);
        return false;
      }
      await record.put(transaction, true);
      return true;
    });

    if (saved) {
      _favoriteIds.add(id);
    } else {
      _favoriteIds.remove(id);
    }
    notifyListeners();
  }

  Future<void> close() => _db.close();
}
