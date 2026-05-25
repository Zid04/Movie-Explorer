import 'package:flutter/material.dart';
import '../models/movie.dart';
import '../services/database_service.dart';
import '../services/omdb_service.dart';

class CatalogProvider extends ChangeNotifier {
  final OmdbService _omdb = OmdbService();

  List<Movie> _movies = [];
  bool _loading = false;
  String? _error;

  List<Movie> get movies => _movies;
  bool get loading => _loading;
  String? get error => _error;

  /// Vérifie si un film existe déjà
  Future<bool> movieExists(String imdbID) async {
    return await DatabaseService.movieExists(imdbID);
  }

  /// Charge des films tendance au démarrage
  Future<void> loadTrending() async {
    _loading = true;
    _error = null;
    notifyListeners();

    // 🔥 Liste de mots-clés qui fonctionnent à 100% avec OMDb
    const trendingQueries = [
      'Marvel',
      'Batman',
      'Avatar',
      'Matrix',
      'Harry Potter'
    ];

    for (final query in trendingQueries) {
      try {
        final results = await _omdb.searchMovies(query);

        print("🔍 Trending : $query → ${results.length} films");

        for (final movie in results) {
          print("💾 Sauvegarde : ${movie.title}");
          await DatabaseService.saveMovie(movie);
        }
      } catch (e) {
        print("⚠️ Erreur OMDb pour '$query' : $e");
        // On continue même si une requête plante
      }
    }

    await refreshCatalog();
  }

  /// Recharge le catalogue depuis SQLite
  Future<void> refreshCatalog() async {
    _movies = await DatabaseService.getAllMovies();
    print("📦 Films en base : ${_movies.length}");
    _loading = false;
    notifyListeners();
  }

  /// Ajoute un film manuellement
  Future<void> addMovie(Movie movie) async {
    await DatabaseService.saveMovie(movie, addedByUser: true);
    await refreshCatalog();
  }

  /// Supprime un film
  Future<void> deleteMovie(String imdbID) async {
    await DatabaseService.deleteMovie(imdbID);
    await refreshCatalog();
  }
}
