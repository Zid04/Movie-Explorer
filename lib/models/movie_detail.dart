class MovieDetail {
  final String imdbId;
  final String title;
  final String year;
  final String poster;
  final String plot;
  final String actors;
  final String imdbRating;
  final String genre;
  final String director;
  final String runtime;

  MovieDetail({
    required this.imdbId,
    required this.title,
    required this.year,
    required this.poster,
    required this.plot,
    required this.actors,
    required this.imdbRating,
    required this.genre,
    required this.director,
    required this.runtime,
  });

  factory MovieDetail.fromJson(Map<String, dynamic> json) {
    return MovieDetail(
      imdbId: json['imdbID'] ?? '',
      title: json['Title'] ?? '',
      year: json['Year'] ?? '',
      poster: json['Poster'] == 'N/A' ? '' : (json['Poster'] ?? ''),
      plot: json['Plot'] == 'N/A' ? 'No description available.' : (json['Plot'] ?? ''),
      actors: json['Actors'] == 'N/A' ? 'Unknown' : (json['Actors'] ?? ''),
      imdbRating: json['imdbRating'] == 'N/A' ? '-' : (json['imdbRating'] ?? '-'),
      genre: json['Genre'] == 'N/A' ? '' : (json['Genre'] ?? ''),
      director: json['Director'] == 'N/A' ? 'Unknown' : (json['Director'] ?? ''),
      runtime: json['Runtime'] == 'N/A' ? '' : (json['Runtime'] ?? ''),
    );
  }
}
