import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/movie.dart';
import '../models/genre.dart';
import '../utils/constants.dart';

/// Service that wraps the TMDB REST API.
///
/// All methods throw a [TmdbException] on HTTP or parsing errors.
class TmdbService {
  final http.Client _client;

  TmdbService({http.Client? client}) : _client = client ?? http.Client();

  // ---------------------------------------------------------------------------
  // Public API
  // ---------------------------------------------------------------------------

  /// Returns the current week's trending movies (page 1).
  Future<List<Movie>> fetchTrending() async {
    final uri = _buildUri(AppConstants.trendingEndpoint);
    return _fetchMovieList(uri);
  }

  /// Returns the top-rated movies (page 1).
  Future<List<Movie>> fetchTopRated() async {
    final uri = _buildUri(AppConstants.topRatedEndpoint);
    return _fetchMovieList(uri);
  }

  /// Searches movies by [query] string.
  ///
  /// Returns an empty list when [query] is blank.
  Future<List<Movie>> searchMovies(String query) async {
    if (query.trim().isEmpty) return [];
    final uri = _buildUri(
      AppConstants.searchEndpoint,
      extraParams: {'query': query.trim()},
    );
    return _fetchMovieList(uri);
  }

  /// Returns the full list of TMDB movie genres.
  Future<List<Genre>> fetchGenres() async {
    final uri = _buildUri(AppConstants.genreListEndpoint);
    final body = await _get(uri);
    final list = body['genres'] as List<dynamic>;
    return list.map((e) => Genre.fromJson(e as Map<String, dynamic>)).toList();
  }

  /// Returns full details for a single movie by [movieId].
  Future<Movie> fetchMovieDetail(int movieId) async {
    final uri = _buildUri('/movie/$movieId');
    final body = await _get(uri);
    return Movie.fromJson(body);
  }

  // ---------------------------------------------------------------------------
  // Private helpers
  // ---------------------------------------------------------------------------

  Uri _buildUri(String endpoint, {Map<String, String>? extraParams}) {
    final params = <String, String>{
      'api_key': AppConstants.tmdbApiKey,
      ...?extraParams,
    };
    return Uri.parse('${AppConstants.tmdbBaseUrl}$endpoint')
        .replace(queryParameters: params);
  }

  Future<List<Movie>> _fetchMovieList(Uri uri) async {
    final body = await _get(uri);
    final results = body['results'] as List<dynamic>;
    return results
        .map((e) => Movie.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<Map<String, dynamic>> _get(Uri uri) async {
    final response = await _client.get(uri);
    if (response.statusCode != 200) {
      throw TmdbException(
        'TMDB request failed: ${response.statusCode}',
        statusCode: response.statusCode,
      );
    }
    return json.decode(response.body) as Map<String, dynamic>;
  }
}

/// Exception thrown when a TMDB API request fails.
class TmdbException implements Exception {
  final String message;
  final int? statusCode;

  const TmdbException(this.message, {this.statusCode});

  @override
  String toString() => 'TmdbException: $message';
}
