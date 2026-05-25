import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/movie.dart';
import '../models/movie_detail.dart';
import '../providers/favorites_provider.dart';
import '../services/omdb_service.dart';
import '../widgets/movie_poster.dart';

class DetailScreen extends StatefulWidget {
  final Movie movie;

  const DetailScreen({super.key, required this.movie});

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  final _omdbService = OmdbService();
  MovieDetail? _detail;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadDetail();
  }

  Future<void> _loadDetail() async {
    try {
      final detail = await _omdbService.getMovieDetail(widget.movie.imdbId);
      setState(() {
        _detail = detail;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString().replaceAll('Exception: ', '');
        _isLoading = false;
      });
    }
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: Color(0xFFFFD60A)),
      );
    }

    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline_rounded,
                  color: Color(0xFFFF453A), size: 48),
              const SizedBox(height: 16),
              Text(
                _error!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Color(0xFF8E8E93)),
              ),
              const SizedBox(height: 24),
              TextButton(
                onPressed: () {
                  setState(() {
                    _isLoading = true;
                    _error = null;
                  });
                  _loadDetail();
                },
                child: const Text('Réessayer',
                    style: TextStyle(color: Color(0xFFFFD60A))),
              ),
            ],
          ),
        ),
      );
    }

    final d = _detail!;

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Container(
            width: double.infinity,
            color: const Color(0xFF1C1C1E),
            padding: const EdgeInsets.all(20),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                MoviePoster(
                  posterUrl: d.poster,
                  width: 110,
                  height: 165,
                  borderRadius: BorderRadius.circular(10),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        d.title,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          height: 1.3,
                        ),
                      ),
                      const SizedBox(height: 8),
                      if (d.year.isNotEmpty)
                        _chip(d.year, Icons.calendar_today_outlined),
                      if (d.genre.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        _chip(d.genre, Icons.label_outline_rounded),
                      ],
                      if (d.runtime.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        _chip(d.runtime, Icons.timer_outlined),
                      ],
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          const Icon(Icons.star_rounded,
                              color: Color(0xFFFFD60A), size: 20),
                          const SizedBox(width: 4),
                          Text(
                            '${d.imdbRating} / 10',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const Text(
                            ' IMDb',
                            style: TextStyle(
                              color: Color(0xFF8E8E93),
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          _section(
            title: 'Synopsis',
            child: Text(
              d.plot,
              style: const TextStyle(
                color: Color(0xFFAEAEB2),
                fontSize: 15,
                height: 1.6,
              ),
            ),
          ),

          _section(
            title: 'Acteurs',
            child: Text(
              d.actors,
              style: const TextStyle(
                color: Color(0xFFAEAEB2),
                fontSize: 15,
                height: 1.6,
              ),
            ),
          ),

          _section(
            title: 'Réalisateur',
            child: Text(
              d.director,
              style: const TextStyle(
                color: Color(0xFFAEAEB2),
                fontSize: 15,
              ),
            ),
          ),

          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _chip(String label, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 13, color: const Color(0xFF636366)),
        const SizedBox(width: 4),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(color: Color(0xFF8E8E93), fontSize: 13),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _section({required String title, required Widget child}) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title.toUpperCase(),
            style: const TextStyle(
              color: Color(0xFF636366),
              fontSize: 11,
              fontWeight: FontWeight.w600,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 8),
          child,
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<FavoritesProvider>(
      builder: (context, favProvider, _) {
        final isFav = favProvider.isFavorite(widget.movie.imdbId);

        return Scaffold(
          backgroundColor: const Color(0xFF000000),
          appBar: AppBar(
            backgroundColor: const Color(0xFF1C1C1E),
            foregroundColor: Colors.white,
            title: Text(
              widget.movie.title,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
            ),
            actions: [
              IconButton(
                onPressed: () => favProvider.toggleFavorite(widget.movie),
                icon: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 250),
                  transitionBuilder: (child, anim) =>
                      ScaleTransition(scale: anim, child: child),
                  child: Icon(
                    isFav ? Icons.favorite : Icons.favorite_border,
                    key: ValueKey(isFav),
                    color: isFav ? Colors.red : const Color(0xFF8E8E93),
                  ),
                ),
              ),
            ],
          ),
          body: _buildBody(),
        );
      },
    );
  }
}
