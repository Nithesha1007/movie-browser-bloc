// lib/bloc/movie_state.dart
//
// ── States ────────────────────────────────────────────────────────────────────
//
// States are the "outputs" of a BLoC — snapshots of the UI's current data.
// The UI rebuilds whenever the state changes.
//
// We model states as a sealed class hierarchy (one class per state) rather
// than a single class with nullable fields. This makes state handling
// exhaustive — the compiler will warn you if you forget a case in a switch.
// ─────────────────────────────────────────────────────────────────────────────

import 'package:equatable/equatable.dart';
import '../models/movie.dart';
import '../models/movie_category.dart';

/// Base class for all movie states
abstract class MovieState extends Equatable {
  const MovieState();

  @override
  List<Object?> get props => [];
}

// ─────────────────────────────────────────────────────────────────────────────

/// App just launched — no data requested yet.
/// The UI should show nothing or a welcome prompt.
class MovieInitial extends MovieState {
  const MovieInitial();
}

// ─────────────────────────────────────────────────────────────────────────────

/// A network/data request is in progress.
/// The UI should show a loading indicator.
class MovieLoading extends MovieState {
  const MovieLoading();
}

// ─────────────────────────────────────────────────────────────────────────────

/// Movies have been fetched successfully.
///
/// [allMovies]       — full unfiltered list (kept for filter/search operations)
/// [displayedMovies] — the filtered/searched subset shown in the grid
/// [selectedCategory]— which filter chip is active
/// [searchQuery]     — current search text (empty string = no search)
class MovieLoaded extends MovieState {
  final List<Movie> allMovies;
  final List<Movie> displayedMovies;
  final MovieCategory selectedCategory;
  final String searchQuery;

  const MovieLoaded({
    required this.allMovies,
    required this.displayedMovies,
    this.selectedCategory = MovieCategory.all,
    this.searchQuery = '',
  });

  /// Convenience: are we currently filtering or searching?
  bool get isFiltered =>
      selectedCategory != MovieCategory.all || searchQuery.isNotEmpty;

  /// Creates a copy with selective overrides — keeps state immutable
  MovieLoaded copyWith({
    List<Movie>? allMovies,
    List<Movie>? displayedMovies,
    MovieCategory? selectedCategory,
    String? searchQuery,
  }) {
    return MovieLoaded(
      allMovies: allMovies ?? this.allMovies,
      displayedMovies: displayedMovies ?? this.displayedMovies,
      selectedCategory: selectedCategory ?? this.selectedCategory,
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }

  @override
  List<Object?> get props => [allMovies, displayedMovies, selectedCategory, searchQuery];
}

// ─────────────────────────────────────────────────────────────────────────────

/// The API returned successfully but with zero results.
/// Shown when a search or filter produces no matches.
class MovieEmpty extends MovieState {
  final String message;

  const MovieEmpty({this.message = 'No movies found.'});

  @override
  List<Object?> get props => [message];
}

// ─────────────────────────────────────────────────────────────────────────────

/// Something went wrong (network error, parsing failure, etc.)
/// [message] is shown in the UI so the user knows what happened.
class MovieError extends MovieState {
  final String message;

  const MovieError(this.message);

  @override
  List<Object?> get props => [message];
}
