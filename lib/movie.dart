class Movie {
  final String imdbID;
  final String title;
  final String year;
  final String? poster;
  final String? genre;
  final String? plot;
  final String? imdbRating;

  Movie({
    required this.imdbID,
    required this.title,
    required this.year,
    this.poster,
    this.genre,
    this.plot,
    this.imdbRating,
  });

  factory Movie.fromJson(Map<String, dynamic> json) {
    return Movie(
      imdbID: json['imdbID'] ?? '',
      title: json['Title'] ?? '',
      year: json['Year'] ?? '',
      poster: json['Poster'] != 'N/A' ? json['Poster'] : null,
      genre: json['Genre'],
      plot: json['Plot'],
      imdbRating: json['imdbRating'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'imdbID': imdbID,
      'Title': title,
      'Year': year,
      'Poster': poster,
      'Genre': genre,
      'Plot': plot,
      'imdbRating': imdbRating,
    };
  }
}
