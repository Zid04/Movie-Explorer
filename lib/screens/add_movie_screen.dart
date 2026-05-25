import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:provider/provider.dart';
import '../providers/catalog_provider.dart';
import '../services/omdb_service.dart';
import '../models/movie.dart';

class AddMovieScreen extends StatefulWidget {
  const AddMovieScreen({super.key});

  @override
  State<AddMovieScreen> createState() => _AddMovieScreenState();
}

class _AddMovieScreenState extends State<AddMovieScreen> {
  final _controller = TextEditingController();
  final _omdb = OmdbService();

  List<Movie> _results = [];
  bool _loading = false;
  String? _error;

  Future<void> _search() async {
    final query = _controller.text.trim();
    if (query.length < 3) return;
    setState(() {
      _loading = true;
      _error = null;
      _results = [];
    });
    try {
      final results = await _omdb.searchMovies(query);
      setState(() => _results = results);
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _add(Movie movie) async {
    final catalog = context.read<CatalogProvider>();
    final exists = await catalog.movieExists(movie.imdbId);

    if (!mounted) return;

    if (exists) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('"${movie.title}" est déjà dans le catalogue.'),
          backgroundColor: Colors.orange,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    await catalog.addMovie(movie);

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('"${movie.title}" ajouté au catalogue !'),
        backgroundColor: const Color(0xFFFFD60A),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold( //  Ajout du Scaffold ici
      backgroundColor: const Color(0xFF000000),
      appBar: AppBar(
        title: const Text('Ajouter un film'),
        backgroundColor: const Color(0xFF1C1C1E),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: TextField(
              controller: _controller,
              onSubmitted: (_) => _search(),
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: 'Rechercher un film à ajouter...',
                hintStyle: const TextStyle(color: Colors.white38),
                filled: true,
                fillColor: const Color(0xFF1C1C1E),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.search, color: Color(0xFFFFD60A)),
                  onPressed: _search,
                ),
              ),
            ),
          ),
          if (_loading)
            const Padding(
              padding: EdgeInsets.all(24),
              child: CircularProgressIndicator(color: Color(0xFFFFD60A)),
            )
          else if (_error != null)
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(_error!, style: const TextStyle(color: Colors.red)),
            )
          else if (_results.isEmpty && _controller.text.isNotEmpty)
            const Padding(
              padding: EdgeInsets.all(24),
              child: Text('Aucun résultat.',
                  style: TextStyle(color: Colors.white54)),
            )
          else
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: _results.length,
                separatorBuilder: (_, __) =>
                    const Divider(color: Colors.white10),
                itemBuilder: (context, index) {
                  final movie = _results[index];
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: movie.poster != 'N/A'
                          ? CachedNetworkImage(
                              imageUrl: movie.poster,
                              width: 44,
                              height: 60,
                              fit: BoxFit.cover,
                            )
                          : Container(
                              width: 44,
                              height: 60,
                              color: const Color(0xFF2C2C2E),
                              child: const Icon(Icons.movie,
                                  color: Colors.white24, size: 20),
                            ),
                    ),
                    title: Text(movie.title,
                        style: const TextStyle(color: Colors.white)),
                    subtitle: Text(movie.year,
                        style: const TextStyle(color: Colors.white54)),
                    trailing: IconButton(
                      icon: const Icon(Icons.add_circle,
                          color: Color(0xFFFFD60A)),
                      onPressed: () => _add(movie),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}
