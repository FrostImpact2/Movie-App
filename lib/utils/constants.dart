/// App-wide constants for CineScope.
///
/// IMPORTANT: Replace [tmdbApiKey] with your real TMDB API key from
/// https://developer.themoviedb.org/docs/getting-started
class AppConstants {
  AppConstants._();

  // TMDB API key — replace with your own key
  static const String tmdbApiKey = 'YOUR_TMDB_API_KEY_HERE';

  static const String tmdbBaseUrl = 'https://api.themoviedb.org/3';
  static const String tmdbImageBaseUrl = 'https://image.tmdb.org/t/p/w500';
  static const String tmdbBackdropBaseUrl = 'https://image.tmdb.org/t/p/w780';

  // TMDB endpoints
  static const String trendingEndpoint = '/trending/movie/week';
  static const String topRatedEndpoint = '/movie/top_rated';
  static const String searchEndpoint = '/search/movie';
  static const String genreListEndpoint = '/genre/movie/list';

  // Firestore collection names
  static const String usersCollection = 'users';
  static const String watchlistSubcollection = 'watchlist';
}
