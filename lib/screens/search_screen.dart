import 'dart:async';
import 'package:flutter/material.dart';
import '../models/genre.dart';
import '../models/movie.dart';
import '../services/tmdb_service.dart';
import '../services/watchlist_service.dart';
import '../widgets/movie_card.dart';
import 'detail_screen.dart';

/// Search screen — full-text search with real-time results and genre filtering.
class SearchScreen extends StatefulWidget {
  final TmdbService tmdbService;
  final WatchlistService watchlistService;

  const SearchScreen({
    super.key,
    required this.tmdbService,
    required this.watchlistService,
  });

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _searchController = TextEditingController();
  Timer? _debounce;

  List<Movie> _results = [];
  List<Genre> _genres = [];
  int? _selectedGenreId;

  bool _isSearching = false;
  bool _loadingGenres = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadGenres();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  Future<void> _loadGenres() async {
    try {
      final genres = await widget.tmdbService.fetchGenres();
      if (mounted) {
        setState(() {
          _genres = genres;
          _loadingGenres = false;
        });
      }
    } on TmdbException {
      if (mounted) setState(() => _loadingGenres = false);
    }
  }

  void _onSearchChanged(String query) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      _performSearch(query);
    });
  }

  Future<void> _performSearch(String query) async {
    if (query.trim().isEmpty) {
      setState(() {
        _results = [];
        _isSearching = false;
        _errorMessage = null;
      });
      return;
    }

    setState(() {
      _isSearching = true;
      _errorMessage = null;
    });

    try {
      final results = await widget.tmdbService.searchMovies(query);
      if (mounted) {
        setState(() => _results = results);
      }
    } on TmdbException catch (e) {
      if (mounted) setState(() => _errorMessage = e.message);
    } finally {
      if (mounted) setState(() => _isSearching = false);
    }
  }

  List<Movie> get _filteredResults {
    if (_selectedGenreId == null) return _results;
    return _results
        .where((m) => m.genreIds.contains(_selectedGenreId))
        .toList();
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

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredResults;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Search Movies'),
      ),
      body: Column(
        children: [
          // Search bar
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              controller: _searchController,
              autofocus: true,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: 'Search movies by title…',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          _onSearchChanged('');
                        },
                      )
                    : null,
              ),
              onChanged: _onSearchChanged,
            ),
          ),

          // Genre filter chips
          if (!_loadingGenres && _genres.isNotEmpty)
            SizedBox(
              height: 40,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                scrollDirection: Axis.horizontal,
                itemCount: _genres.length + 1, // +1 for "All" chip
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (_, index) {
                  if (index == 0) {
                    return _GenreChip(
                      label: 'All',
                      isSelected: _selectedGenreId == null,
                      onTap: () =>
                          setState(() => _selectedGenreId = null),
                    );
                  }
                  final genre = _genres[index - 1];
                  return _GenreChip(
                    label: genre.name,
                    isSelected: _selectedGenreId == genre.id,
                    onTap: () => setState(() {
                      _selectedGenreId =
                          _selectedGenreId == genre.id ? null : genre.id;
                    }),
                  );
                },
              ),
            ),
          const SizedBox(height: 8),

          // Results area
          Expanded(
            child: _buildBody(filtered),
          ),
        ],
      ),
    );
  }

  Widget _buildBody(List<Movie> movies) {
    if (_isSearching) {
      return const Center(
        child: CircularProgressIndicator(color: Color(0xFFE50914)),
      );
    }
    if (_errorMessage != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, color: Colors.red, size: 48),
            const SizedBox(height: 12),
            Text(
              _errorMessage!,
              style: const TextStyle(color: Colors.red),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }
    if (_searchController.text.isEmpty) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.search, color: Colors.white24, size: 64),
            SizedBox(height: 16),
            Text(
              'Search for any movie',
              style: TextStyle(color: Colors.white38, fontSize: 16),
            ),
          ],
        ),
      );
    }
    if (movies.isEmpty) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.movie_outlined, color: Colors.white24, size: 64),
            SizedBox(height: 16),
            Text(
              'No results found',
              style: TextStyle(color: Colors.white38, fontSize: 16),
            ),
          ],
        ),
      );
    }

    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.55,
      ),
      itemCount: movies.length,
      itemBuilder: (_, index) => MovieCard(
        movie: movies[index],
        onTap: () => _openDetail(movies[index]),
        width: double.infinity,
        posterHeight: 200,
      ),
    );
  }
}

class _GenreChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _GenreChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFE50914) : const Color(0xFF2A2A2A),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected
                ? const Color(0xFFE50914)
                : Colors.white24,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.white70,
            fontSize: 13,
            fontWeight:
                isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }
}
