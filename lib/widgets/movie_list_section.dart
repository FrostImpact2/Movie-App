import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import '../models/movie.dart';
import 'movie_card.dart';

/// A horizontally scrolling section with a title heading and a list of movie cards.
class MovieListSection extends StatelessWidget {
  final String title;
  final List<Movie> movies;
  final bool isLoading;
  final void Function(Movie movie) onMovieTap;

  const MovieListSection({
    super.key,
    required this.title,
    required this.movies,
    required this.onMovieTap,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          child: Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        SizedBox(
          height: 270,
          child: isLoading
              ? _buildShimmerList()
              : movies.isEmpty
                  ? const Center(
                      child: Text(
                        'No movies found.',
                        style: TextStyle(color: Colors.white54),
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      scrollDirection: Axis.horizontal,
                      itemCount: movies.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 12),
                      itemBuilder: (_, index) => MovieCard(
                        movie: movies[index],
                        onTap: () => onMovieTap(movies[index]),
                      ),
                    ),
        ),
      ],
    );
  }

  Widget _buildShimmerList() {
    return Shimmer.fromColors(
      baseColor: const Color(0xFF2A2A2A),
      highlightColor: const Color(0xFF3A3A3A),
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        scrollDirection: Axis.horizontal,
        itemCount: 6,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (_, __) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 140,
              height: 210,
              decoration: BoxDecoration(
                color: const Color(0xFF2A2A2A),
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            const SizedBox(height: 8),
            Container(
              width: 120,
              height: 12,
              color: const Color(0xFF2A2A2A),
            ),
            const SizedBox(height: 6),
            Container(
              width: 80,
              height: 10,
              color: const Color(0xFF2A2A2A),
            ),
          ],
        ),
      ),
    );
  }
}

