// lib/repository/movie_repository.dart
//
// ── Repository Pattern ────────────────────────────────────────────────────────
//
// The repository sits between the BLoC and the data source (MovieService).
// This means:
//   • BLoC never touches raw data — it only calls repository methods.
//   • If you swap the data source (mock → TMDB API → local DB), only this
//     file needs to change. The BLoC and UI stay the same.
//   • You can unit-test BLoC by injecting a fake repository.
// ─────────────────────────────────────────────────────────────────────────────

import '../models/movie.dart';
import '../models/movie_category.dart';
import '../services/movie_service.dart';

class MovieRepository {
  final MovieService _service;

  MovieRepository({MovieService? service}) : _service = service ?? MovieService();

  // ── Load popular movies ───────────────────────────────────────────────────
  Future<List<Movie>> getPopularMovies() async {
    return await _service.fetchPopularMovies();
  }

  // ── Search movies by title query ──────────────────────────────────────────
  Future<List<Movie>> searchMovies(String query) async {
    if (query.trim().isEmpty) return getPopularMovies();
    return await _service.searchMovies(query);
  }

  // ── Filter movies by category (genre) ────────────────────────────────────
  //
  // Filtering is done locally on the already-fetched list so we don't make
  // extra network calls. In a production app you'd pass genre_id to the API.
  List<Movie> filterByCategory(List<Movie> movies, MovieCategory category) {
    if (category == MovieCategory.all) return movies;
    return movies
        .where((m) => m.genres.contains(category.genreKey))
        .toList();
  }

  // ── Toggle favorite status ────────────────────────────────────────────────
  //
  // Returns a new list with the target movie's isFavorite flag flipped.
  // We never mutate the original list — immutability is key in BLoC.
  List<Movie> toggleFavorite(List<Movie> movies, int movieId) {
    return movies.map((m) {
      if (m.id == movieId) return m.copyWith(isFavorite: !m.isFavorite);
      return m;
    }).toList();
  }

  // ── Get single movie detail ───────────────────────────────────────────────
  Future<Movie> getMovieDetail(int id) async {
    return await _service.fetchMovieDetail(id);
  }
}
