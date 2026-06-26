// lib/bloc/movie_event.dart
//
// ── Events ────────────────────────────────────────────────────────────────────
//
// Events are the "inputs" to a BLoC — things the UI can trigger.
// Think of them as user intents or actions.
//
// Rules:
//   • Events extend MovieEvent (the base class, also extends Equatable)
//   • Keep them as simple data containers — no logic here
//   • Use Equatable so BLoC can de-duplicate identical back-to-back events
// ─────────────────────────────────────────────────────────────────────────────

import 'package:equatable/equatable.dart';
import '../models/movie_category.dart';

/// Base class for all movie-related events
abstract class MovieEvent extends Equatable {
  const MovieEvent();

  @override
  List<Object?> get props => [];
}

// ─────────────────────────────────────────────────────────────────────────────

/// Triggered on app start or pull-to-refresh to load the default movie list.
class LoadMovies extends MovieEvent {
  const LoadMovies();
}

// ─────────────────────────────────────────────────────────────────────────────

/// Triggered when the user types in the search bar.
/// [query] is the current text in the search field.
class SearchMovies extends MovieEvent {
  final String query;

  const SearchMovies(this.query);

  @override
  List<Object?> get props => [query];
}

// ─────────────────────────────────────────────────────────────────────────────

/// Triggered when the user taps a genre filter chip.
/// [category] is the selected MovieCategory enum value.
class FilterMovies extends MovieEvent {
  final MovieCategory category;

  const FilterMovies(this.category);

  @override
  List<Object?> get props => [category];
}

// ─────────────────────────────────────────────────────────────────────────────

/// Triggered when the user taps the ♥ icon on any movie card or detail screen.
/// [movieId] identifies which movie to toggle.
class ToggleFavorite extends MovieEvent {
  final int movieId;

  const ToggleFavorite(this.movieId);

  @override
  List<Object?> get props => [movieId];
}
