// lib/bloc/movie_bloc.dart
//
// ── BLoC (Business Logic Component) ──────────────────────────────────────────
//
// This is the brain of the app. It:
//   1. Receives Events from the UI
//   2. Calls the Repository to get/transform data
//   3. Emits a new State for the UI to rebuild from
//
// The UI never talks to the repository directly — everything goes through here.
// ─────────────────────────────────────────────────────────────────────────────

import 'package:flutter_bloc/flutter_bloc.dart';
import '../models/movie.dart';
import '../models/movie_category.dart';
import '../repository/movie_repository.dart';
import 'movie_event.dart';
import 'movie_state.dart';

class MovieBloc extends Bloc<MovieEvent, MovieState> {
  final MovieRepository repository;

  MovieBloc({required this.repository}) : super(const MovieInitial()) {
    // Register event handlers — each event maps to one handler function.
    on<LoadMovies>(_onLoadMovies);
    on<SearchMovies>(_onSearchMovies);
    on<FilterMovies>(_onFilterMovies);
    on<ToggleFavorite>(_onToggleFavorite);
  }

  // ── LoadMovies ──────────────────────────────────────────────────────────────
  //
  // Fetches the full popular-movies list from the repository.
  // Emits: Loading → Loaded (or Error)
  Future<void> _onLoadMovies(
    LoadMovies event,
    Emitter<MovieState> emit,
  ) async {
    emit(const MovieLoading());

    try {
      final movies = await repository.getPopularMovies();

      if (movies.isEmpty) {
        emit(const MovieEmpty(message: 'No popular movies available.'));
      } else {
        emit(MovieLoaded(
          allMovies: movies,
          displayedMovies: movies,
          selectedCategory: MovieCategory.all,
          searchQuery: '',
        ));
      }
    } catch (e) {
      emit(MovieError('Failed to load movies: ${e.toString()}'));
    }
  }

  // ── SearchMovies ────────────────────────────────────────────────────────────
  //
  // Searches titles that match [query].
  // If we already have data loaded, we also re-apply the active filter.
  // Emits: Loading → Loaded / Empty (or Error)
  Future<void> _onSearchMovies(
    SearchMovies event,
    Emitter<MovieState> emit,
  ) async {
    // Keep the existing category selection if we're already in Loaded state
    MovieCategory activeCategory = MovieCategory.all;
    List<Movie> existingAll = [];

    if (state is MovieLoaded) {
      final loaded = state as MovieLoaded;
      activeCategory = loaded.selectedCategory;
      existingAll = loaded.allMovies;
    }

    emit(const MovieLoading());

    try {
      // Fetch search results from repository
      final results = await repository.searchMovies(event.query);

      // Re-apply category filter on top of search results
      final filtered = repository.filterByCategory(results, activeCategory);

      // Restore isFavorite flags from previously loaded data
      final withFavorites = _restoreFavorites(filtered, existingAll);

      if (withFavorites.isEmpty) {
        emit(MovieEmpty(
          message: event.query.isEmpty
              ? 'No movies available.'
              : 'No results for "${event.query}".',
        ));
      } else {
        emit(MovieLoaded(
          allMovies: event.query.isEmpty ? results : existingAll,
          displayedMovies: withFavorites,
          selectedCategory: activeCategory,
          searchQuery: event.query,
        ));
      }
    } catch (e) {
      emit(MovieError('Search failed: ${e.toString()}'));
    }
  }

  // ── FilterMovies ────────────────────────────────────────────────────────────
  //
  // Filters the already-loaded movie list by genre category.
  // No new network call needed — we filter the in-memory list.
  // Emits: Loaded / Empty (synchronous, no Loading state needed)
  void _onFilterMovies(
    FilterMovies event,
    Emitter<MovieState> emit,
  ) {
    // Can only filter if we already have data
    if (state is! MovieLoaded) return;
    final loaded = state as MovieLoaded;

    // Filter allMovies by the new category
    final filtered = repository.filterByCategory(loaded.allMovies, event.category);

    // Also re-apply any active search query on top
    final searched = loaded.searchQuery.isEmpty
        ? filtered
        : filtered
            .where((m) =>
                m.title.toLowerCase().contains(loaded.searchQuery.toLowerCase()))
            .toList();

    if (searched.isEmpty) {
      emit(MovieEmpty(
        message: event.category == MovieCategory.all
            ? 'No movies found.'
            : 'No ${event.category.label} movies found.',
      ));
    } else {
      emit(loaded.copyWith(
        displayedMovies: searched,
        selectedCategory: event.category,
      ));
    }
  }

  // ── ToggleFavorite ──────────────────────────────────────────────────────────
  //
  // Flips the isFavorite flag for one movie.
  // This is purely in-memory — a real app would persist to SharedPreferences
  // or a database. No network call, no Loading state. The UI updates instantly.
  void _onToggleFavorite(
    ToggleFavorite event,
    Emitter<MovieState> emit,
  ) {
    if (state is! MovieLoaded) return;
    final loaded = state as MovieLoaded;

    // Update both lists so favorites survive filter/search changes
    final newAll = repository.toggleFavorite(loaded.allMovies, event.movieId);
    final newDisplayed = repository.toggleFavorite(loaded.displayedMovies, event.movieId);

    emit(loaded.copyWith(
      allMovies: newAll,
      displayedMovies: newDisplayed,
    ));
  }

  // ── Private helpers ─────────────────────────────────────────────────────────

  /// Copies isFavorite flags from [source] into [target] so favorites survive
  /// a search operation (which returns fresh Movie objects).
  List<Movie> _restoreFavorites(List<Movie> target, List<Movie> source) {
    if (source.isEmpty) return target;
    final favoriteIds = source
        .where((m) => m.isFavorite)
        .map((m) => m.id)
        .toSet();
    return target.map((m) {
      if (favoriteIds.contains(m.id)) return m.copyWith(isFavorite: true);
      return m;
    }).toList();
  }
}
