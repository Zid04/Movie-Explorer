import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/favorites_provider.dart';
import '../widgets/movie_tile.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<FavoritesProvider>(
      builder: (context, favProvider, _) {
        final favorites = favProvider.favorites;

        if (favorites.isEmpty) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.star_outline_rounded,
                    color: Color(0xFF3A3A3C), size: 64),
                SizedBox(height: 16),
                Text(
                  'Aucun favori pour le moment',
                  style: TextStyle(color: Color(0xFF8E8E93), fontSize: 16),
                ),
                SizedBox(height: 8),
                Text(
                  'Appuyez sur ❤️ pour ajouter un film',
                  style: TextStyle(color: Color(0xFF48484A), fontSize: 13),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.only(top: 8, bottom: 24),
          itemCount: favorites.length,
          itemBuilder: (context, index) => MovieTile(movie: favorites[index]),
        );
      },
    );
  }
}
