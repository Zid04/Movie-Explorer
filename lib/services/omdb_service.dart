import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import '../models/movie.dart';
import '../models/movie_detail.dart';

class OmdbService {
  static const String _baseUrl = 'https://www.omdbapi.com/';

  late final Dio _dio;
  late final String _apiKey;

  OmdbService() {
    _apiKey = dotenv.env['OMDB_API_KEY'] ?? '';

    assert(_apiKey.isNotEmpty,
        '⚠️  OMDB_API_KEY est manquante ou vide dans le fichier .env');

    _dio = Dio(BaseOptions(
      baseUrl: _baseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
    ));
  }

  /// Recherche des films par titre
  Future<List<Movie>> searchMovies(String query) async {
    final trimmed = query.trim();
    if (trimmed.length < 3) return [];

    try {
      final response = await _dio.get('/', queryParameters: {
        'apikey': _apiKey,
        's': trimmed,
      });

      final data = response.data as Map<String, dynamic>;

      if (data['Response'] == 'False') {
        final error = data['Error'] ?? 'Aucun résultat.';
        if (error == 'Movie not found!') return [];
        throw Exception(error);
      }

      final List results = data['Search'] ?? [];
      return results.map((json) => Movie.fromJson(json)).toList();
    } on DioException catch (e) {
      _handleDioError(e);
    }

    return [];
  }

  /// Récupère le détail complet d'un film via son ID IMDb
  Future<MovieDetail> getMovieDetail(String imdbId) async {
    try {
      final response = await _dio.get('/', queryParameters: {
        'apikey': _apiKey,
        'i': imdbId,
        'plot': 'full',
      });

      final data = response.data as Map<String, dynamic>;

      if (data['Response'] == 'False') {
        throw Exception(data['Error'] ?? 'Film introuvable.');
      }

      return MovieDetail.fromJson(data);
    } on DioException catch (e) {
      _handleDioError(e);
      rethrow;
    }
  }

  void _handleDioError(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.receiveTimeout:
        throw Exception('Délai de connexion dépassé. Vérifie ta connexion.');
      case DioExceptionType.badResponse:
        final status = e.response?.statusCode;
        if (status == 401) {
          throw Exception('Clé API invalide. Vérifie ton fichier .env');
        }
        throw Exception('Erreur serveur ($status).');
      case DioExceptionType.connectionError:
        throw Exception('Pas de connexion internet.');
      default:
        throw Exception('Erreur réseau : ${e.message}');
    }
  }
}