import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../models/movie.dart';
import '../services/tmdb_service.dart';
import '../services/watchlist_service.dart';

/// Movie Detail screen.
///
/// Shows the backdrop image, title, rating, release date, overview, and
/// provides an 'Add / Remove from Watchlist' button backed by Firestore.
class DetailScreen extends StatefulWidget {
  final Movie movie;
  final TmdbService tmdbService;
  final WatchlistService watchlistService;

  const DetailScreen({
    super.key,
    required this.movie,
    required this.tmdbService,
    required this.watchlistService,
  });

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  bool _isWatchlistLoading = false;

  Movie get _movie => widget.movie;

  Future<void> _toggleWatchlist(bool currentlyIn) async {
    setState(() => _isWatchlistLoading = true);
    try {
      if (currentlyIn) {
        await widget.watchlistService.removeFromWatchlist(_movie);
        _showSnack('Removed from Watchlist');
      } else {
        await widget.watchlistService.addToWatchlist(_movie);
        _showSnack('Added to Watchlist ✓');
      }
    } catch (e) {
      _showSnack('Error: ${e.toString()}');
    } finally {
      if (mounted) setState(() => _isWatchlistLoading = false);
    }
  }

  void _showSnack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // Collapsible backdrop app bar
          SliverAppBar(
            expandedHeight: 260,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                _movie.title,
                style: const TextStyle(
                  shadows: [Shadow(blurRadius: 8, color: Colors.black)],
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              background: _movie.backdropUrl != null
                  ? CachedNetworkImage(
                      imageUrl: _movie.backdropUrl!,
                      fit: BoxFit.cover,
                      placeholder: (_, __) => Container(
                        color: const Color(0xFF1E1E1E),
                      ),
                      errorWidget: (_, __, ___) => Container(
                        color: const Color(0xFF1E1E1E),
                        child: const Icon(Icons.movie,
                            color: Colors.white24, size: 80),
                      ),
                    )
                  : Container(
                      color: const Color(0xFF1E1E1E),
                      child: const Icon(Icons.movie,
                          color: Colors.white24, size: 80),
                    ),
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Rating + release info row
                  Row(
                    children: [
                      const Icon(Icons.star_rounded,
                          color: Colors.amber, size: 20),
                      const SizedBox(width: 6),
                      Text(
                        '${_movie.ratingFormatted} / 10',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '(${_movie.voteCount} votes)',
                        style: const TextStyle(
                            color: Colors.white54, fontSize: 13),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFF2A2A2A),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          _movie.releaseYear,
                          style: const TextStyle(
                              color: Colors.white70, fontSize: 13),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),

                  // Language chip
                  if (_movie.originalLanguage.isNotEmpty) ...[
                    Row(
                      children: [
                        const Icon(Icons.language,
                            size: 16, color: Colors.white54),
                        const SizedBox(width: 4),
                        Text(
                          _movie.originalLanguage.toUpperCase(),
                          style: const TextStyle(
                              color: Colors.white54, fontSize: 12),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                  ],

                  // Divider
                  const Divider(color: Colors.white12),
                  const SizedBox(height: 12),

                  // Overview
                  const Text(
                    'Overview',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _movie.overview.isNotEmpty
                        ? _movie.overview
                        : 'No overview available.',
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 15,
                      height: 1.6,
                    ),
                  ),
                  const SizedBox(height: 32),

                  // Watchlist button — real-time via StreamBuilder
                  StreamBuilder<bool>(
                    stream: widget.watchlistService
                        .isInWatchlistStream(_movie.id),
                    builder: (context, snapshot) {
                      final inWatchlist = snapshot.data ?? false;
                      return ElevatedButton.icon(
                        onPressed: _isWatchlistLoading
                            ? null
                            : () => _toggleWatchlist(inWatchlist),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: inWatchlist
                              ? const Color(0xFF2A2A2A)
                              : const Color(0xFFE50914),
                          side: inWatchlist
                              ? const BorderSide(
                                  color: Color(0xFFE50914))
                              : BorderSide.none,
                        ),
                        icon: _isWatchlistLoading
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                ),
                              )
                            : Icon(
                                inWatchlist
                                    ? Icons.bookmark_remove
                                    : Icons.bookmark_add,
                              ),
                        label: Text(
                          inWatchlist
                              ? 'Remove from Watchlist'
                              : 'Add to Watchlist',
                          style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
