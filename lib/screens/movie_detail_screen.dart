// lib/screens/movie_detail_screen.dart
//
// ── Screen 2: Movie Detail ────────────────────────────────────────────────────
//
// BLoC concepts demonstrated here:
//   BlocProvider.value — shares the existing MovieBloc (from list screen)
//   BlocBuilder        — rebuilds only the favourite button when state changes
//   ToggleFavorite     — event dispatched when FAB is tapped
//
// Because we reuse the same BLoC via BlocProvider.value, any favourite toggle
// here instantly reflects on the list screen (same state, same BLoC).
// ─────────────────────────────────────────────────────────────────────────────

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/movie_bloc.dart';
import '../bloc/movie_event.dart';
import '../bloc/movie_state.dart';
import '../models/movie.dart';
import '../app_theme.dart';

class MovieDetailScreen extends StatelessWidget {
  final Movie movie;

  const MovieDetailScreen({super.key, required this.movie});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: _DetailBody(initialMovie: movie),

      // ── Floating Favourite Button ─────────────────────────────────────────
      floatingActionButton: BlocBuilder<MovieBloc, MovieState>(
        // Only rebuild when THIS movie's favourite status changes
        buildWhen: (prev, curr) {
          if (prev is MovieLoaded && curr is MovieLoaded) {
            final prevMovie = prev.allMovies.firstWhere(
              (m) => m.id == movie.id,
              orElse: () => movie,
            );
            final currMovie = curr.allMovies.firstWhere(
              (m) => m.id == movie.id,
              orElse: () => movie,
            );
            return prevMovie.isFavorite != currMovie.isFavorite;
          }
          return false;
        },
        builder: (context, state) {
          final currentMovie = state is MovieLoaded
              ? state.allMovies.firstWhere(
                  (m) => m.id == movie.id,
                  orElse: () => movie,
                )
              : movie;

          return FloatingActionButton.extended(
            onPressed: () =>
                context.read<MovieBloc>().add(ToggleFavorite(movie.id)),
            backgroundColor:
                currentMovie.isFavorite ? AppTheme.accent : AppTheme.primary,
            foregroundColor: Colors.white,
            icon: Icon(
              currentMovie.isFavorite
                  ? Icons.favorite_rounded
                  : Icons.favorite_border_rounded,
            ),
            label: Text(
              currentMovie.isFavorite ? 'Saved' : 'Save',
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          );
        },
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────

class _DetailBody extends StatelessWidget {
  final Movie initialMovie;

  const _DetailBody({required this.initialMovie});

  // Helper: get the latest version of this movie from BLoC state
  Movie _currentMovie(BuildContext context) {
    final state = context.watch<MovieBloc>().state;
    if (state is MovieLoaded) {
      return state.allMovies.firstWhere(
        (m) => m.id == initialMovie.id,
        orElse: () => initialMovie,
      );
    }
    return initialMovie;
  }

  @override
  Widget build(BuildContext context) {
    final movie = _currentMovie(context);

    return CustomScrollView(
      slivers: [
        // ── Collapsible hero image + AppBar ───────────────────────────────
        SliverAppBar(
          expandedHeight: 380,
          pinned: true,
          backgroundColor: AppTheme.background,
          leading: Padding(
            padding: const EdgeInsets.all(8),
            child: CircleAvatar(
              backgroundColor: AppTheme.surface.withOpacity(0.85),
              child: IconButton(
                icon: const Icon(Icons.arrow_back_ios_new_rounded,
                    color: AppTheme.textPrimary, size: 18),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
          ),
          flexibleSpace: FlexibleSpaceBar(
            background: Stack(
              fit: StackFit.expand,
              children: [
                // Backdrop image
                _NetworkImage(
                  url: movie.fullBackdropUrl.isNotEmpty
                      ? movie.fullBackdropUrl
                      : movie.fullPosterUrl,
                  fit: BoxFit.cover,
                ),
                // Gradient overlay top → bottom
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Colors.transparent, AppTheme.background],
                      stops: [0.5, 1.0],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),

        // ── Movie details ──────────────────────────────────────────────────
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 120),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Title
                Text(
                  movie.title,
                  style: const TextStyle(
                    color: AppTheme.textPrimary,
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 16),

                // Quick stats row
                _StatsRow(movie: movie),
                const SizedBox(height: 20),

                // Genres
                if (movie.genres.isNotEmpty) ...[
                  _GenreChips(genres: movie.genres),
                  const SizedBox(height: 24),
                ],

                // Overview
                _SectionTitle('Overview'),
                const SizedBox(height: 8),
                Text(
                  movie.overview,
                  style: const TextStyle(
                    color: AppTheme.textSecondary,
                    fontSize: 15,
                    height: 1.7,
                  ),
                ),
                const SizedBox(height: 28),

                // Details grid
                _SectionTitle('Details'),
                const SizedBox(height: 12),
                _DetailsGrid(movie: movie),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────

class _StatsRow extends StatelessWidget {
  final Movie movie;
  const _StatsRow({required this.movie});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        // Rating
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: AppTheme.gold.withOpacity(0.15),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            children: [
              const Icon(Icons.star_rounded, color: AppTheme.gold, size: 18),
              const SizedBox(width: 4),
              Text(
                movie.rating.toStringAsFixed(1),
                style: const TextStyle(
                  color: AppTheme.gold,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),

        // Year
        _StatChip(
          icon: Icons.calendar_today_rounded,
          label: movie.releaseYear,
        ),
        const SizedBox(width: 12),

        // Runtime
        _StatChip(
          icon: Icons.schedule_rounded,
          label: movie.formattedRuntime,
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────

class _StatChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _StatChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: AppTheme.surfaceAlt,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.divider),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppTheme.textSecondary, size: 14),
          const SizedBox(width: 4),
          Text(
            label,
            style: const TextStyle(
              color: AppTheme.textSecondary,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────

class _GenreChips extends StatelessWidget {
  final List<String> genres;
  const _GenreChips({required this.genres});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: genres.map((genre) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            gradient: AppTheme.primaryGradient,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            genre,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        );
      }).toList(),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────

class _DetailsGrid extends StatelessWidget {
  final Movie movie;
  const _DetailsGrid({required this.movie});

  @override
  Widget build(BuildContext context) {
    final items = [
      ('Release Date', movie.releaseDate.isNotEmpty ? movie.releaseDate : 'N/A'),
      ('Runtime', movie.formattedRuntime),
      ('Rating', '${movie.rating.toStringAsFixed(1)} / 10'),
      ('Genres', movie.genres.join(', ')),
    ];

    return Container(
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.divider),
      ),
      child: Column(
        children: items.asMap().entries.map((entry) {
          final i = entry.key;
          final item = entry.value;
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 100,
                      child: Text(
                        item.$1,
                        style: const TextStyle(
                          color: AppTheme.textSecondary,
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        item.$2,
                        style: const TextStyle(
                          color: AppTheme.textPrimary,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (i < items.length - 1)
                const Divider(height: 1, color: AppTheme.divider),
            ],
          );
        }).toList(),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────

class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        color: AppTheme.textPrimary,
        fontSize: 18,
        fontWeight: FontWeight.w700,
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────

class _NetworkImage extends StatelessWidget {
  final String url;
  final BoxFit fit;

  const _NetworkImage({required this.url, this.fit = BoxFit.cover});

  @override
  Widget build(BuildContext context) {
    if (url.isEmpty) {
      return Container(
        color: AppTheme.surfaceAlt,
        child: const Center(
          child: Icon(Icons.movie_creation_outlined,
              color: AppTheme.textSecondary, size: 64),
        ),
      );
    }

    return Image.network(
      url,
      fit: fit,
      loadingBuilder: (_, child, progress) {
        if (progress == null) return child;
        return Container(
          color: AppTheme.surfaceAlt,
          child: Center(
            child: CircularProgressIndicator(
              strokeWidth: 2,
              value: progress.expectedTotalBytes != null
                  ? progress.cumulativeBytesLoaded / progress.expectedTotalBytes!
                  : null,
              valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.primary),
            ),
          ),
        );
      },
      errorBuilder: (_, __, ___) => Container(
        color: AppTheme.surfaceAlt,
        child: const Center(
          child: Icon(Icons.broken_image_outlined,
              color: AppTheme.textSecondary, size: 48),
        ),
      ),
    );
  }
}
