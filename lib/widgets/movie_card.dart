import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import '../models/movie.dart';

/// A card widget that displays a movie poster, title, and rating.
///
/// Tapping the card triggers [onTap].
class MovieCard extends StatelessWidget {
  final Movie movie;
  final VoidCallback onTap;

  /// Width of the card. Defaults to 140.
  final double width;

  /// Height of the poster image. Defaults to 210.
  final double posterHeight;

  const MovieCard({
    super.key,
    required this.movie,
    required this.onTap,
    this.width = 140,
    this.posterHeight = 210,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: width,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Poster image
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: movie.posterUrl != null
                  ? CachedNetworkImage(
                      imageUrl: movie.posterUrl!,
                      width: width,
                      height: posterHeight,
                      fit: BoxFit.cover,
                      placeholder: (_, __) => _shimmerBox(width, posterHeight),
                      errorWidget: (_, __, ___) => _fallbackPoster(
                        width,
                        posterHeight,
                      ),
                    )
                  : _fallbackPoster(width, posterHeight),
            ),
            const SizedBox(height: 8),
            // Title
            Text(
              movie.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            // Rating row
            Row(
              children: [
                const Icon(Icons.star_rounded,
                    color: Colors.amber, size: 14),
                const SizedBox(width: 3),
                Text(
                  movie.ratingFormatted,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  movie.releaseYear,
                  style: const TextStyle(
                    color: Colors.white54,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _shimmerBox(double width, double height) {
    return Shimmer.fromColors(
      baseColor: const Color(0xFF2A2A2A),
      highlightColor: const Color(0xFF3A3A3A),
      child: Container(
        width: width,
        height: height,
        color: const Color(0xFF2A2A2A),
      ),
    );
  }

  Widget _fallbackPoster(double width, double height) {
    return Container(
      width: width,
      height: height,
      color: const Color(0xFF2A2A2A),
      child: const Icon(Icons.movie, color: Colors.white38, size: 48),
    );
  }
}
