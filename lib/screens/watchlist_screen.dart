import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../models/movie.dart';
import '../services/tmdb_service.dart';
import '../services/watchlist_service.dart';
import 'detail_screen.dart';

/// Watchlist screen — shows the current user's saved movies from Firestore.
///
/// Movies can be removed by swiping or tapping the remove button.
class WatchlistScreen extends StatelessWidget {
  final WatchlistService watchlistService;
  final TmdbService tmdbService;

  const WatchlistScreen({
    super.key,
    required this.watchlistService,
    required this.tmdbService,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Watchlist'),
      ),
      body: StreamBuilder<List<Movie>>(
        stream: watchlistService.watchlistStream(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child:
                  CircularProgressIndicator(color: Color(0xFFE50914)),
            );
          }
          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.error_outline,
                      color: Colors.red, size: 48),
                  const SizedBox(height: 12),
                  Text(
                    'Error loading watchlist:\n${snapshot.error}',
                    style: const TextStyle(color: Colors.red),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            );
          }

          final movies = snapshot.data ?? [];

          if (movies.isEmpty) {
            return const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.bookmark_border,
                      color: Colors.white24, size: 80),
                  SizedBox(height: 16),
                  Text(
                    'Your watchlist is empty',
                    style: TextStyle(
                      color: Colors.white38,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Browse movies and add them to your watchlist.',
                    style: TextStyle(color: Colors.white24),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: movies.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (_, index) {
              final movie = movies[index];
              return _WatchlistTile(
                movie: movie,
                watchlistService: watchlistService,
                tmdbService: tmdbService,
              );
            },
          );
        },
      ),
    );
  }
}

class _WatchlistTile extends StatelessWidget {
  final Movie movie;
  final WatchlistService watchlistService;
  final TmdbService tmdbService;

  const _WatchlistTile({
    required this.movie,
    required this.watchlistService,
    required this.tmdbService,
  });

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: ValueKey(movie.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: Colors.red.shade900,
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Icon(Icons.delete_outline, color: Colors.white),
      ),
      onDismissed: (_) => watchlistService.removeFromWatchlist(movie),
      child: GestureDetector(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => DetailScreen(
              movie: movie,
              tmdbService: tmdbService,
              watchlistService: watchlistService,
            ),
          ),
        ),
        child: Container(
          decoration: BoxDecoration(
            color: const Color(0xFF1E1E1E),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              // Poster
              ClipRRect(
                borderRadius: const BorderRadius.horizontal(
                    left: Radius.circular(12)),
                child: movie.posterUrl != null
                    ? CachedNetworkImage(
                        imageUrl: movie.posterUrl!,
                        width: 80,
                        height: 110,
                        fit: BoxFit.cover,
                        errorWidget: (_, __, ___) => Container(
                          width: 80,
                          height: 110,
                          color: const Color(0xFF2A2A2A),
                          child: const Icon(Icons.movie,
                              color: Colors.white38),
                        ),
                      )
                    : Container(
                        width: 80,
                        height: 110,
                        color: const Color(0xFF2A2A2A),
                        child: const Icon(Icons.movie,
                            color: Colors.white38),
                      ),
              ),

              // Details
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        movie.title,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          const Icon(Icons.star_rounded,
                              color: Colors.amber, size: 14),
                          const SizedBox(width: 4),
                          Text(
                            movie.ratingFormatted,
                            style: const TextStyle(
                                color: Colors.white70, fontSize: 13),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            movie.releaseYear,
                            style: const TextStyle(
                                color: Colors.white54, fontSize: 12),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        movie.overview,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            color: Colors.white54, fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ),

              // Remove button
              IconButton(
                icon: const Icon(Icons.bookmark_remove,
                    color: Color(0xFFE50914)),
                onPressed: () =>
                    watchlistService.removeFromWatchlist(movie),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
