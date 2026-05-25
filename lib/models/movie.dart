class Movie {
  final String imdbId;
  final String title;
  final String year;
  final String poster;
  final String type;

  Movie({
    required this.imdbId,
    required this.title,
    required this.year,
    required this.poster,
    required this.type,
  });

  factory Movie.fromJson(Map<String, dynamic> json) {
    return Movie(
      imdbId: json['imdbID'] ?? '',
      title: json['Title'] ?? '',
      year: json['Year'] ?? '',
      poster: json['Poster'] == 'N/A' ? '' : (json['Poster'] ?? ''),
      type: json['Type'] ?? 'movie',
    );
  }

  Map<String, dynamic> toJson() => {
        'imdbID': imdbId,
        'Title': title,
        'Year': year,
        'Poster': poster,
        'Type': type,
      };

  @override
  bool operator ==(Object other) => other is Movie && other.imdbId == imdbId;

  @override
  int get hashCode => imdbId.hashCode;
}
