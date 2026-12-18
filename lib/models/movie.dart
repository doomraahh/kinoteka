class Movie {
  final String title;
  final int year;
  final String genre;
  final String poster;
  final String director;
  final String description;

  const Movie(this.title, this.year, this.genre, this.poster, this.director, this.description);

  String get imagePath => 'assets/posters/$poster.jpg';

  Map<String, Object> toMap() {
    return {
      'title': title,
      'year': year,
      'genre': genre,
      'poster': poster,
      'director': director,
      'description': description,
    };
  }

  factory Movie.fromMap(Map<String, Object?> data) {
    return Movie(
      data['title'] as String,
      data['year'] as int,
      data['genre'] as String,
      data['poster'] as String,
      data['director'] as String,
      data['description'] as String,
    );
  }
}
