import 'package:flutter_test/flutter_test.dart';
import 'package:cinescope/models/movie.dart';
import 'package:cinescope/models/genre.dart';

void main() {
  group('Movie model', () {
    const sampleJson = {
      'id': 550,
      'title': 'Fight Club',
      'overview': 'A depressed man forms an underground fight club...',
      'poster_path': '/pB8BM7pdSp6B6Ih7QZ4DrQ3PmJK.jpg',
      'backdrop_path': '/hZkgoQYus5vegHoetLkCJzVE9aB.jpg',
      'release_date': '1999-10-15',
      'vote_average': 8.4,
      'vote_count': 26280,
      'genre_ids': [18, 53, 10749],
      'popularity': 61.416,
      'adult': false,
      'video': false,
      'original_language': 'en',
      'original_title': 'Fight Club',
    };

    test('fromJson parses all fields correctly', () {
      final movie = Movie.fromJson(sampleJson);

      expect(movie.id, 550);
      expect(movie.title, 'Fight Club');
      expect(movie.overview,
          'A depressed man forms an underground fight club...');
      expect(movie.posterPath, '/pB8BM7pdSp6B6Ih7QZ4DrQ3PmJK.jpg');
      expect(movie.backdropPath, '/hZkgoQYus5vegHoetLkCJzVE9aB.jpg');
      expect(movie.releaseDate, '1999-10-15');
      expect(movie.voteAverage, 8.4);
      expect(movie.voteCount, 26280);
      expect(movie.genreIds, [18, 53, 10749]);
      expect(movie.popularity, 61.416);
      expect(movie.originalLanguage, 'en');
    });

    test('posterUrl constructs full TMDB image URL', () {
      final movie = Movie.fromJson(sampleJson);
      expect(
        movie.posterUrl,
        'https://image.tmdb.org/t/p/w500/pB8BM7pdSp6B6Ih7QZ4DrQ3PmJK.jpg',
      );
    });

    test('backdropUrl constructs full TMDB backdrop URL', () {
      final movie = Movie.fromJson(sampleJson);
      expect(
        movie.backdropUrl,
        'https://image.tmdb.org/t/p/w780/hZkgoQYus5vegHoetLkCJzVE9aB.jpg',
      );
    });

    test('releaseYear extracts year from date string', () {
      final movie = Movie.fromJson(sampleJson);
      expect(movie.releaseYear, '1999');
    });

    test('ratingFormatted returns one decimal place', () {
      final movie = Movie.fromJson(sampleJson);
      expect(movie.ratingFormatted, '8.4');
    });

    test('posterUrl is null when poster_path is null', () {
      final json = Map<String, dynamic>.from(sampleJson);
      json['poster_path'] = null;
      final movie = Movie.fromJson(json);
      expect(movie.posterUrl, isNull);
    });

    test('toJson round-trips correctly', () {
      final movie = Movie.fromJson(sampleJson);
      final json = movie.toJson();

      expect(json['id'], movie.id);
      expect(json['title'], movie.title);
      expect(json['overview'], movie.overview);
      expect(json['vote_average'], movie.voteAverage);
    });

    test('equality is based on id', () {
      final a = Movie.fromJson(sampleJson);
      final b = Movie.fromJson(Map<String, dynamic>.from(sampleJson)
        ..['title'] = 'Different Title');
      expect(a, equals(b));
    });

    test('movies with different ids are not equal', () {
      final a = Movie.fromJson(sampleJson);
      final b = Movie.fromJson(Map<String, dynamic>.from(sampleJson)
        ..['id'] = 999);
      expect(a, isNot(equals(b)));
    });

    test('handles missing optional fields gracefully', () {
      final minimalJson = <String, dynamic>{
        'id': 1,
        'title': 'Minimal Movie',
      };
      final movie = Movie.fromJson(minimalJson);
      expect(movie.id, 1);
      expect(movie.title, 'Minimal Movie');
      expect(movie.overview, '');
      expect(movie.releaseDate, '');
      expect(movie.voteAverage, 0.0);
      expect(movie.genreIds, isEmpty);
      expect(movie.posterUrl, isNull);
      expect(movie.backdropUrl, isNull);
    });
  });

  group('Genre model', () {
    test('fromJson parses correctly', () {
      final genre = Genre.fromJson({'id': 28, 'name': 'Action'});
      expect(genre.id, 28);
      expect(genre.name, 'Action');
    });

    test('equality is based on id', () {
      final a = Genre.fromJson({'id': 28, 'name': 'Action'});
      final b = Genre.fromJson({'id': 28, 'name': 'Other'});
      expect(a, equals(b));
    });
  });
}
