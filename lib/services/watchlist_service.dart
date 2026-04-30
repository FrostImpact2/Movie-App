import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/movie.dart';
import '../utils/constants.dart';

/// Manages the user's watchlist stored in Firebase Firestore.
///
/// Each movie is stored at:
///   users/{uid}/watchlist/{movieId}
class WatchlistService {
  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  WatchlistService({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  // ---------------------------------------------------------------------------
  // Helpers
  // ---------------------------------------------------------------------------

  String get _uid {
    final user = _auth.currentUser;
    if (user == null) throw StateError('No authenticated user.');
    return user.uid;
  }

  CollectionReference<Map<String, dynamic>> get _watchlistRef => _firestore
      .collection(AppConstants.usersCollection)
      .doc(_uid)
      .collection(AppConstants.watchlistSubcollection);

  // ---------------------------------------------------------------------------
  // Public API
  // ---------------------------------------------------------------------------

  /// Returns a real-time stream of the user's watchlist movies.
  Stream<List<Movie>> watchlistStream() {
    return _watchlistRef
        .orderBy('added_at', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Movie.fromJson(doc.data()))
            .toList());
  }

  /// Returns the user's watchlist as a one-time fetch.
  Future<List<Movie>> fetchWatchlist() async {
    final snapshot =
        await _watchlistRef.orderBy('added_at', descending: true).get();
    return snapshot.docs.map((doc) => Movie.fromJson(doc.data())).toList();
  }

  /// Adds [movie] to the watchlist. No-op if already present.
  Future<void> addToWatchlist(Movie movie) async {
    final data = movie.toJson();
    data['added_at'] = FieldValue.serverTimestamp();
    await _watchlistRef.doc(movie.id.toString()).set(data);
  }

  /// Removes [movie] from the watchlist.
  Future<void> removeFromWatchlist(Movie movie) async {
    await _watchlistRef.doc(movie.id.toString()).delete();
  }

  /// Returns true if [movie] is already in the user's watchlist.
  Future<bool> isInWatchlist(int movieId) async {
    final doc = await _watchlistRef.doc(movieId.toString()).get();
    return doc.exists;
  }

  /// Real-time stream indicating whether [movieId] is in the watchlist.
  Stream<bool> isInWatchlistStream(int movieId) {
    return _watchlistRef
        .doc(movieId.toString())
        .snapshots()
        .map((doc) => doc.exists);
  }
}
