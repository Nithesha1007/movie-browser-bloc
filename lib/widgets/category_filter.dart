// lib/widgets/category_filter.dart
//
// A horizontal scrollable row of filter chips, one per MovieCategory.
// Chips call FilterMovies BLoC event on tap.

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/movie_bloc.dart';
import '../bloc/movie_event.dart';
import '../bloc/movie_state.dart';
import '../models/movie_category.dart';
import '../app_theme.dart';

class CategoryFilter extends StatelessWidget {
  const CategoryFilter({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MovieBloc, MovieState>(
      // Only rebuild when the selected category changes — not on every state
      buildWhen: (prev, curr) {
        if (prev is MovieLoaded && curr is MovieLoaded) {
          return prev.selectedCategory != curr.selectedCategory;
        }
        return false;
      },
      builder: (context, state) {
        final selected =
            state is MovieLoaded ? state.selectedCategory : MovieCategory.all;

        return SizedBox(
          height: 40,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children: MovieCategory.values.map((category) {
              final isSelected = category == selected;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  child: ChoiceChip(
                    label: Text(category.label),
                    selected: isSelected,
                    onSelected: (_) {
                      context.read<MovieBloc>().add(FilterMovies(category));
                    },
                    selectedColor: AppTheme.primary,
                    backgroundColor: AppTheme.chipUnselected,
                    labelStyle: TextStyle(
                      color: isSelected ? Colors.white : AppTheme.textSecondary,
                      fontWeight:
                          isSelected ? FontWeight.w600 : FontWeight.w400,
                      fontSize: 13,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                      side: BorderSide(
                        color: isSelected ? AppTheme.primary : AppTheme.divider,
                      ),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                  ),
                ),
              );
            }).toList(),
          ),
        );
      },
    );
  }
}
