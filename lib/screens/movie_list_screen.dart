// lib/screens/movie_list_screen.dart
//
// ── Screen 1: Movie List ──────────────────────────────────────────────────────
//
// BLoC concepts demonstrated here:
//
//   BlocProvider   — wraps the screen to make MovieBloc available to the tree
//   BlocBuilder    — rebuilds the grid whenever state changes
//   BlocListener   — side-effect only (e.g. snackbars for errors)
//   BlocConsumer   — used for the FAB, which both listens and builds
//
// ─────────────────────────────────────────────────────────────────────────────

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/movie_bloc.dart';
import '../bloc/movie_event.dart';
import '../bloc/movie_state.dart';
import '../models/movie.dart';
import '../repository/movie_repository.dart';
import '../app_theme.dart';
import '../widgets/movie_card.dart';
import '../widgets/category_filter.dart';
import '../widgets/search_bar_widget.dart';
import '../widgets/state_widgets.dart' as state_widgets;
import 'movie_detail_screen.dart';

class MovieListScreen extends StatelessWidget {
  const MovieListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // ── BlocProvider ─────────────────────────────────────────────────────────
    // Creates the MovieBloc and injects the repository.
    // The bloc is automatically closed when this widget leaves the tree.
    return BlocProvider(
      create: (_) => MovieBloc(repository: MovieRepository())
        ..add(const LoadMovies()), // Fire the initial load immediately
      child: const _MovieListView(),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────

class _MovieListView extends StatelessWidget {
  const _MovieListView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,

      // ── AppBar ────────────────────────────────────────────────────────────
      appBar: AppBar(
        backgroundColor: AppTheme.background,
        title: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                gradient: AppTheme.primaryGradient,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.play_arrow_rounded, color: Colors.white, size: 20),
            ),
            const SizedBox(width: 10),
            const Text(
              'Movie Explorer',
              style: TextStyle(
                color: AppTheme.textPrimary,
                fontSize: 20,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.3,
              ),
            ),
          ],
        ),
        actions: [
          // ── BlocConsumer ─────────────────────────────────────────────────
          // BlocConsumer = BlocListener + BlocBuilder combined.
          // Here we use it for the Favorites counter badge in the AppBar.
          // It LISTENS for errors (side-effect: show snackbar)
          // and BUILDS the badge count.
          BlocConsumer<MovieBloc, MovieState>(
            listenWhen: (prev, curr) => curr is MovieError,
            listener: (context, state) {
              if (state is MovieError) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(state.message),
                    backgroundColor: AppTheme.accent,
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                );
              }
            },
            buildWhen: (prev, curr) {
              // Only rebuild badge when favourite count changes
              if (prev is MovieLoaded && curr is MovieLoaded) {
                return prev.allMovies.where((m) => m.isFavorite).length !=
                    curr.allMovies.where((m) => m.isFavorite).length;
              }
              return false;
            },
            builder: (context, state) {
              final count = state is MovieLoaded
                  ? state.allMovies.where((m) => m.isFavorite).length
                  : 0;
              return Padding(
                padding: const EdgeInsets.only(right: 16),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    const Icon(Icons.favorite_rounded, color: AppTheme.textSecondary, size: 26),
                    if (count > 0)
                      Positioned(
                        top: 8,
                        right: 0,
                        child: Container(
                          padding: const EdgeInsets.all(3),
                          decoration: const BoxDecoration(
                            color: AppTheme.accent,
                            shape: BoxShape.circle,
                          ),
                          child: Text(
                            '$count',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 9,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
        ],
      ),

      // ── Body ──────────────────────────────────────────────────────────────
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 8),

          // Search bar (dispatches SearchMovies event)
          const MovieSearchBar(),
          const SizedBox(height: 12),

          // Category filter chips (dispatches FilterMovies event)
          const CategoryFilter(),
          const SizedBox(height: 16),

          // Header row showing result count
          _ResultsHeader(),
          const SizedBox(height: 12),

          // ── BlocBuilder ──────────────────────────────────────────────────
          // Rebuilds the movie grid whenever the BLoC emits a new state.
          Expanded(
            child: BlocBuilder<MovieBloc, MovieState>(
              builder: (context, state) {
                return switch (state) {
                  MovieInitial() => const state_widgets.LoadingWidget(),
                  MovieLoading() => const state_widgets.LoadingWidget(),
                  MovieLoaded() => _MovieGrid(movies: state.displayedMovies),
                  MovieEmpty(:final message) =>
                    state_widgets.EmptyStateWidget(message: message),
                  MovieError(:final message) =>
                    state_widgets.ErrorWidget(message: message),
                  _ => const SizedBox.shrink(),
                };
              },
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────

/// Small header row: "All Movies · 12 results"
class _ResultsHeader extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MovieBloc, MovieState>(
      buildWhen: (prev, curr) => prev.runtimeType != curr.runtimeType ||
          (prev is MovieLoaded && curr is MovieLoaded &&
              prev.displayedMovies.length != curr.displayedMovies.length),
      builder: (context, state) {
        if (state is! MovieLoaded) return const SizedBox.shrink();
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              Text(
                state.selectedCategory.label,
                style: const TextStyle(
                  color: AppTheme.textPrimary,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: AppTheme.primary.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${state.displayedMovies.length} results',
                  style: const TextStyle(
                    color: AppTheme.primaryLight,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────

/// Responsive 2-column grid of movie cards
class _MovieGrid extends StatelessWidget {
  final List<Movie> movies;

  const _MovieGrid({required this.movies});

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.62,
        crossAxisSpacing: 12,
        mainAxisSpacing: 16,
      ),
      itemCount: movies.length,
      itemBuilder: (context, index) {
        final movie = movies[index];
        return MovieCard(
          movie: movie,
          onTap: () => _navigateToDetail(context, movie),
          onFavoriteTap: () => _toggleFavorite(context, movie),
        );
      },
    );
  }

  void _navigateToDetail(BuildContext context, Movie movie) {
    // Pass the current MovieBloc to the detail screen so favorites
    // toggled there are immediately reflected back in the list.
    Navigator.of(context).push(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 350),
        pageBuilder: (_, animation, __) => FadeTransition(
          opacity: animation,
          child: BlocProvider.value(
            // BlocProvider.value shares the SAME BLoC instance (no new BLoC)
            value: context.read<MovieBloc>(),
            child: MovieDetailScreen(movie: movie),
          ),
        ),
      ),
    );
  }

  void _toggleFavorite(BuildContext context, Movie movie) {
    context.read<MovieBloc>().add(ToggleFavorite(movie.id));
  }
}
