# CineScope — Flutter Movie Discovery App

A hybrid mobile application built with **Flutter & Dart** that lets authenticated users browse trending and top-rated movies, search by title, filter by genre, view detailed information, and save favourites to a personal watchlist.

---

## Features

| Feature | Implementation |
|---|---|
| **Firebase Authentication** | Email/password sign-in & registration, Google Sign-In, password reset, real-time auth state |
| **Remote Data** | TMDB REST API — trending, top-rated, search, movie detail, genre list |
| **Search & Filtering** | Real-time title search with 500 ms debounce + genre chip filter |
| **Watchlist** | Add/remove movies, persisted in Firestore per-user, real-time stream |
| **Loading States** | Shimmer placeholders while data loads |
| **Error Handling** | User-friendly error banners with retry buttons |
| **Dark Theme** | Custom Material 3 dark theme with CineScope red accent |

---

## Screens

```
LoginScreen → HomeScreen → DetailScreen
                        ↓
                    SearchScreen → DetailScreen
                        ↓
                   WatchlistScreen → DetailScreen
```

| Screen | Description |
|---|---|
| **Login** | Email/password + Google Sign-In with validation and error messaging |
| **Register** | New account creation with password confirmation |
| **Home** | Trending This Week + Top Rated horizontal scroll lists |
| **Search** | Full-text search with genre filter chips |
| **Detail** | Backdrop, title, rating, overview, watchlist toggle |
| **Watchlist** | Saved movies with swipe-to-dismiss removal |

---

## Project Structure

```
lib/
├── main.dart                 # App entry point & auth gate
├── firebase_options.dart     # Firebase config (replace with your own)
├── models/
│   ├── movie.dart            # Movie data model
│   └── genre.dart            # Genre data model
├── services/
│   ├── tmdb_service.dart     # TMDB REST API wrapper
│   ├── auth_service.dart     # Firebase Auth wrapper
│   └── watchlist_service.dart# Firestore watchlist service
├── screens/
│   ├── login_screen.dart
│   ├── register_screen.dart
│   ├── home_screen.dart
│   ├── search_screen.dart
│   ├── detail_screen.dart
│   └── watchlist_screen.dart
├── widgets/
│   ├── movie_card.dart       # Poster card with shimmer loading
│   └── movie_list_section.dart # Horizontal scroll section
└── utils/
    └── constants.dart        # API keys, URLs, collection names
```

---

## Setup Instructions

### 1. TMDB API Key

1. Create a free account at [themoviedb.org](https://www.themoviedb.org/)
2. Go to **Settings → API** and generate an API key
3. Open `lib/utils/constants.dart` and replace:
   ```dart
   static const String tmdbApiKey = 'YOUR_TMDB_API_KEY_HERE';
   ```

### 2. Firebase Setup

1. Create a Firebase project at [console.firebase.google.com](https://console.firebase.google.com)
2. Enable **Authentication** → Email/Password and Google Sign-In
3. Enable **Firestore Database** in test mode
4. Register your Android and iOS apps in the Firebase project
5. Install FlutterFire CLI:
   ```bash
   dart pub global activate flutterfire_cli
   ```
6. Run the configuration command (replaces `lib/firebase_options.dart`):
   ```bash
   flutterfire configure
   ```
7. Download `google-services.json` → place in `android/app/`
8. Download `GoogleService-Info.plist` → place in `ios/Runner/`

### 3. Install Dependencies

```bash
flutter pub get
```

### 4. Run the App

```bash
flutter run
```

---

## Running Tests

```bash
flutter test
```

Tests cover the `Movie` and `Genre` models (JSON parsing, URL construction, equality, edge cases).

---

## Dependencies

| Package | Purpose |
|---|---|
| `firebase_core` | Firebase initialization |
| `firebase_auth` | Email/password & Google authentication |
| `cloud_firestore` | Watchlist persistence per user |
| `google_sign_in` | Google OAuth flow |
| `http` | TMDB API HTTP requests |
| `cached_network_image` | Efficient image loading with cache |
| `shimmer` | Skeleton loading placeholders |
| `flutter_rating_bar` | Star rating display |

---

## Data Flow

```
User authenticates → Firebase Auth validates → UID assigned
         ↓
App loads HomeScreen → TmdbService fetches trending/top-rated
         ↓
User searches → TmdbService.searchMovies() → results rebuild UI
         ↓
User taps movie → DetailScreen → WatchlistService reads/writes Firestore
```

---

## API Endpoints Used

```
GET /trending/movie/week      — Trending movies
GET /movie/top_rated          — Top-rated movies  
GET /search/movie?query=...   — Search by title
GET /movie/{id}               — Full movie details
GET /genre/movie/list         — Genre names for filter chips
```

Image base URL: `https://image.tmdb.org/t/p/w500{poster_path}`