// lib/models/movie.dart
//
// The Movie model represents a single movie entity throughout the app.
// We use Equatable so BLoC can compare states efficiently (no extra ==overrides).

import 'package:equatable/equatable.dart';

class Movie extends Equatable {
  final int id;
  final String title;
  final String overview;
  final String posterPath;
  final String backdropPath;
  final double rating;
  final String releaseDate;
  final List<String> genres;
  final int runtime; // in minutes
  final bool isFavorite;

  const Movie({
    required this.id,
    required this.title,
    required this.overview,
    required this.posterPath,
    required this.backdropPath,
    required this.rating,
    required this.releaseDate,
    required this.genres,
    required this.runtime,
    this.isFavorite = false,
  });

  // ── Helper getters ──────────────────────────────────────────────────────────

  /// Returns the release year extracted from "YYYY-MM-DD"
  String get releaseYear =>
      releaseDate.isNotEmpty ? releaseDate.split('-').first : 'N/A';

  /// Human-friendly runtime, e.g. "2h 15m"
  String get formattedRuntime {
    if (runtime <= 0) return 'N/A';
    final h = runtime ~/ 60;
    final m = runtime % 60;
    return h > 0 ? '${h}h ${m}m' : '${m}m';
  }

  /// Full URL for poster image
  String get fullPosterUrl =>
      posterPath.isNotEmpty ? 'https://image.tmdb.org/t/p/w500$posterPath' : '';

  /// Full URL for backdrop image
  String get fullBackdropUrl => backdropPath.isNotEmpty
      ? 'https://image.tmdb.org/t/p/w1280$backdropPath'
      : '';

  // ── Copyable (BLoC needs immutable objects with selective overrides) ─────────
  Movie copyWith({bool? isFavorite}) {
    return Movie(
      id: id,
      title: title,
      overview: overview,
      posterPath: posterPath,
      backdropPath: backdropPath,
      rating: rating,
      releaseDate: releaseDate,
      genres: genres,
      runtime: runtime,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }

  // ── JSON deserialization (from TMDB API) ─────────────────────────────────────
  factory Movie.fromJson(Map<String, dynamic> json,
      {List<String> genres = const []}) {
    return Movie(
      id: json['id'] as int,
      title: json['title'] as String? ?? 'Unknown Title',
      overview: json['overview'] as String? ?? '',
      posterPath: json['poster_path'] as String? ?? '',
      backdropPath: json['backdrop_path'] as String? ?? '',
      rating: (json['vote_average'] as num?)?.toDouble() ?? 0.0,
      releaseDate: json['release_date'] as String? ?? '',
      genres: genres,
      runtime: json['runtime'] as int? ?? 0,
    );
  }

  // Equatable compares by id so BLoC skips re-renders when nothing changed
  @override
  List<Object?> get props => [id, isFavorite];
}
