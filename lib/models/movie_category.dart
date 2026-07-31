// lib/models/movie_category.dart
//
// Simple enum for the filter chip categories shown on the list screen.

enum MovieCategory {
  all,
  action,
  comedy,
  drama,
  thriller,
  sciFi;

  /// Display label shown on each chip
  String get label {
    switch (this) {
      case MovieCategory.all:
        return 'All';
      case MovieCategory.action:
        return 'Action';
      case MovieCategory.comedy:
        return 'Comedy';
      case MovieCategory.drama:
        return 'Drama';
      case MovieCategory.thriller:
        return 'Thriller';
      case MovieCategory.sciFi:
        return 'Sci-Fi';
    }
  }

  /// Genre string used to match against movie.genres list
  String get genreKey {
    switch (this) {
      case MovieCategory.all:
        return '';
      case MovieCategory.action:
        return 'Action';
      case MovieCategory.comedy:
        return 'Comedy';
      case MovieCategory.drama:
        return 'Drama';
      case MovieCategory.thriller:
        return 'Thriller';
      case MovieCategory.sciFi:
        return 'Science Fiction';
    }
  }
}
