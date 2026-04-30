import 'package:flutter/material.dart';
import '../models/movie.dart';
import '../services/auth_service.dart';
import '../services/tmdb_service.dart';
import '../services/watchlist_service.dart';
import '../widgets/movie_list_section.dart';
import 'detail_screen.dart';
import 'search_screen.dart';
import 'watchlist_screen.dart';

/// Home / Browse screen.
///
/// Displays two horizontally scrollable lists:
///   - Trending This Week
///   - Top Rated
///
/// Also provides navigation to Search and Watchlist screens.
class HomeScreen extends StatefulWidget {
  final TmdbService tmdbService;
  final WatchlistService watchlistService;
  final AuthService authService;

  const HomeScreen({
    super.key,
    required this.tmdbService,
    required this.watchlistService,
    required this.authService,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Movie> _trending = [];
  List<Movie> _topRated = [];
  bool _loadingTrending = true;
  bool _loadingTopRated = true;
  String? _trendingError;
  String? _topRatedError;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    await Future.wait([_loadTrending(), _loadTopRated()]);
  }

  Future<void> _loadTrending() async {
    setState(() {
      _loadingTrending = true;
      _trendingError = null;
    });
    try {
      final movies = await widget.tmdbService.fetchTrending();
      if (mounted) setState(() => _trending = movies);
    } on TmdbException catch (e) {
      if (mounted) setState(() => _trendingError = e.message);
    } finally {
      if (mounted) setState(() => _loadingTrending = false);
    }
  }

  Future<void> _loadTopRated() async {
    setState(() {
      _loadingTopRated = true;
      _topRatedError = null;
    });
    try {
      final movies = await widget.tmdbService.fetchTopRated();
      if (mounted) setState(() => _topRated = movies);
    } on TmdbException catch (e) {
      if (mounted) setState(() => _topRatedError = e.message);
    } finally {
      if (mounted) setState(() => _loadingTopRated = false);
    }
  }

  void _openDetail(Movie movie) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DetailScreen(
          movie: movie,
          tmdbService: widget.tmdbService,
          watchlistService: widget.watchlistService,
        ),
      ),
    );
  }

  Future<void> _signOut() async {
    await widget.authService.signOut();
    // _AuthGate will redirect to LoginScreen automatically.
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'CineScope',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 22,
            letterSpacing: 1.2,
          ),
        ),
        actions: [
          // Search
          IconButton(
            icon: const Icon(Icons.search),
            tooltip: 'Search',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => SearchScreen(
                  tmdbService: widget.tmdbService,
                  watchlistService: widget.watchlistService,
                ),
              ),
            ),
          ),
          // Watchlist
          IconButton(
            icon: const Icon(Icons.bookmark_outline),
            tooltip: 'Watchlist',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => WatchlistScreen(
                  watchlistService: widget.watchlistService,
                  tmdbService: widget.tmdbService,
                ),
              ),
            ),
          ),
          // Sign out
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Sign out',
            onPressed: _signOut,
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadData,
        color: const Color(0xFFE50914),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 16),

              // Trending section
              if (_trendingError != null)
                _ErrorBanner(
                  message: _trendingError!,
                  onRetry: _loadTrending,
                )
              else
                MovieListSection(
                  title: '🔥 Trending This Week',
                  movies: _trending,
                  isLoading: _loadingTrending,
                  onMovieTap: _openDetail,
                ),

              const SizedBox(height: 24),

              // Top rated section
              if (_topRatedError != null)
                _ErrorBanner(
                  message: _topRatedError!,
                  onRetry: _loadTopRated,
                )
              else
                MovieListSection(
                  title: '⭐ Top Rated',
                  movies: _topRated,
                  isLoading: _loadingTopRated,
                  onMovieTap: _openDetail,
                ),

              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorBanner({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.red.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.red.shade700),
        ),
        child: Row(
          children: [
            const Icon(Icons.error_outline, color: Colors.red),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(color: Colors.red),
              ),
            ),
            TextButton(
              onPressed: onRetry,
              child: const Text('Retry',
                  style: TextStyle(color: Color(0xFFE50914))),
            ),
          ],
        ),
      ),
    );
  }
}
