import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/movie.dart';

class FavoritesProvider extends ChangeNotifier {
  static const _storageKey = 'favorites';

  final List<Movie> _favorites = [];

  List<Movie> get favorites => List.unmodifiable(_favorites);

  FavoritesProvider() {
    _loadFromPrefs();
  }

  bool isFavorite(String imdbId) {
    return _favorites.any((m) => m.imdbId == imdbId);
  }

  void toggleFavorite(Movie movie) {
    if (isFavorite(movie.imdbId)) {
      _favorites.removeWhere((m) => m.imdbId == movie.imdbId);
    } else {
      _favorites.add(movie);
    }
    notifyListeners();
    _saveToPrefs();
  }

  Future<void> _loadFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    if (raw != null) {
      final List decoded = jsonDecode(raw);
      _favorites.clear();
      _favorites.addAll(decoded.map((e) => Movie.fromJson(e)));
      notifyListeners();
    }
  }

  Future<void> _saveToPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(_favorites.map((m) => m.toJson()).toList());
    await prefs.setString(_storageKey, encoded);
  }
}
