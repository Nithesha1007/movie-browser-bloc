// lib/services/movie_service.dart
//
// This service provides movie data.
//
// ── Why local mock data? ──────────────────────────────────────────────────────
// TMDB requires an API key. To keep this project "run immediately out of the
// box" for beginners, we ship rich local mock data that mirrors the exact JSON
// shape of TMDB responses. To switch to the real API later, just replace the
// three methods below with HTTP calls (the repository layer above doesn't need
// to change at all — that's the beauty of the repository pattern).
// ─────────────────────────────────────────────────────────────────────────────
import 'dart:convert';
import '../models/movie.dart';

class MovieService {
  // ── Fetch popular movies ──────────────────────────────────────────────────
  Future<List<Movie>> fetchPopularMovies() async {
    // Simulate network latency
    await Future.delayed(const Duration(milliseconds: 800));
    return _mockMovies();
  }

  // ── Search movies by query ────────────────────────────────────────────────
  Future<List<Movie>> searchMovies(String query) async {
    await Future.delayed(const Duration(milliseconds: 500));
    final q = query.toLowerCase();
    return _mockMovies()
        .where((m) => m.title.toLowerCase().contains(q))
        .toList();
  }

  // ── Fetch single movie detail ─────────────────────────────────────────────
  Future<Movie> fetchMovieDetail(int id) async {
    await Future.delayed(const Duration(milliseconds: 300));
    return _mockMovies().firstWhere(
      (m) => m.id == id,
      orElse: () => throw Exception('Movie not found'),
    );
  }

  // ── Mock data ─────────────────────────────────────────────────────────────
  List<Movie> _mockMovies() {
    return [
      const Movie(
        id: 1,
        title: 'Dune: Part Two',
        overview:
            'Paul Atreides unites with Chani and the Fremen while seeking revenge against the conspirators who destroyed his family. Facing a choice between the love of his life and the fate of the universe, he endeavors to prevent a terrible future only he can foresee.',
        posterPath: '/1pdfLvkbY9ohJlCjQH2CZjjYVvJ.jpg',
        backdropPath: '/xOMo8BRK7PfcJv9JCnx7s5hj0PX.jpg',
        rating: 8.3,
        releaseDate: '2024-03-01',
        genres: ['Science Fiction', 'Action'],
        runtime: 166,
      ),
      const Movie(
        id: 2,
        title: 'Oppenheimer',
        overview:
            'The story of American scientist J. Robert Oppenheimer and his role in the development of the atomic bomb during World War II. He led the Manhattan Project which forever changed the course of history.',
        posterPath: '/8Gxv8gSFCU0XGDykEGv7zR1n2ua.jpg',
        backdropPath: '/rLb2cwF3Pazuxaj0sRXQ037tGI1.jpg',
        rating: 8.1,
        releaseDate: '2023-07-21',
        genres: ['Drama', 'Thriller'],
        runtime: 180,
      ),
      const Movie(
        id: 3,
        title: 'Guardians of the Galaxy Vol. 3',
        overview:
            'Peter Quill, still reeling from the loss of Gamora, must rally his team to defend the universe while on a mission to protect Rocket. A mission that, if not completed successfully, could quite possibly lead to the end of the Guardians as we know them.',
        posterPath: '/r2J02Z2OpNTctfOSN1ky2TDivq.jpg',
        backdropPath: '/5YZbUmjbMa3ClvSW1Wj3D6XGkVA.jpg',
        rating: 7.9,
        releaseDate: '2023-05-05',
        genres: ['Action', 'Comedy'],
        runtime: 150,
      ),
      const Movie(
        id: 4,
        title: 'The Batman',
        overview:
            'In his second year of fighting crime, Batman uncovers corruption in Gotham City that connects to his own family while facing a sadistic killer known as the Riddler, who uses murder and mayhem to expose the corrupt elite.',
        posterPath: '/74xTEgt7R36Fpooo50r9T25onhq.jpg',
        backdropPath: '/b0PlSFdDwbyK0cf5RxwDpaOJQvQ.jpg',
        rating: 7.8,
        releaseDate: '2022-03-04',
        genres: ['Action', 'Thriller', 'Drama'],
        runtime: 176,
      ),
      const Movie(
        id: 5,
        title: 'Everything Everywhere All at Once',
        overview:
            'An aging Chinese immigrant is swept up in an insane adventure, in which she alone can save existence by exploring other universes and connecting with the lives she could have led. A mind-bending multiverse comedy-drama.',
        posterPath: '/w3LxiVYdWWRvEVdn5RYq6jIqkb1.jpg',
        backdropPath: '/fFBHh5dBo23FKJF42aNIrchMNlf.jpg',
        rating: 8.0,
        releaseDate: '2022-03-25',
        genres: ['Comedy', 'Drama', 'Science Fiction'],
        runtime: 139,
      ),
      const Movie(
        id: 6,
        title: 'Avatar: The Way of Water',
        overview:
            'Set more than a decade after the events of the first film, Jake Sully and Ney\'tiri have formed a family and are doing everything to stay together. However, they must leave their home and explore the regions of Pandora.',
        posterPath: '/t6HIqrRAclMCA60NsSmeqe9RmNV.jpg',
        backdropPath: '/s16H6tpK2utvwpapmrhpormd7b4.jpg',
        rating: 7.6,
        releaseDate: '2022-12-16',
        genres: ['Science Fiction', 'Action'],
        runtime: 192,
      ),
      const Movie(
        id: 7,
        title: 'Top Gun: Maverick',
        overview:
            'After more than thirty years of service as one of the Navy\'s top aviators, Pete Mitchell is where he belongs, pushing the envelope as a courageous test pilot and dodging the advancement in rank that would ground him.',
        posterPath: '/62HCnUTziyWcpDaBO2i1DX17ljH.jpg',
        backdropPath: '/AkozGCHd7jBOFpDMtGMEHBuHyLc.jpg',
        rating: 8.3,
        releaseDate: '2022-05-27',
        genres: ['Action', 'Drama'],
        runtime: 130,
      ),
      const Movie(
        id: 8,
        title: 'The Menu',
        overview:
            'A young couple travels to a remote island to eat at an exclusive restaurant where the chef has prepared a lavish menu, with some shocking surprises. A darkly comedic thriller about class, obsession, and haute cuisine.',
        posterPath: '/v5HlgKmyeOiWU5n7wRWaFpKGlw0.jpg',
        backdropPath: '/9FABJHtdRLRi7QDDTMFNGfpyp1B.jpg',
        rating: 7.2,
        releaseDate: '2022-11-18',
        genres: ['Thriller', 'Comedy'],
        runtime: 107,
      ),
      const Movie(
        id: 9,
        title: 'Interstellar',
        overview:
            'A team of explorers travel through a wormhole in space in an attempt to ensure humanity\'s survival. In a dystopian future where mankind is struggling to survive, a former NASA pilot leads a team of astronauts through a wormhole in search of a new home for humanity.',
        posterPath: '/gEU2QniE6E77NI6lCU6MxlNBvIx.jpg',
        backdropPath: '/pbrkL804c8yAv3zBZR4QPEafpAR.jpg',
        rating: 8.6,
        releaseDate: '2014-11-07',
        genres: ['Science Fiction', 'Drama'],
        runtime: 169,
      ),
      const Movie(
        id: 10,
        title: 'Parasite',
        overview:
            'All unemployed, Ki-taek\'s family takes a peculiar interest in the affluent and prestigious Park family. With clever conniving, they infiltrate their household and start affecting their lives in unexpected ways. A Palme d\'Or and Oscar winner.',
        posterPath: '/7IiTTgloJzvGI1TAYymCfbfl3vT.jpg',
        backdropPath: '/TU9NIjwzjoKPwQHoHshkFcQUCG.jpg',
        rating: 8.5,
        releaseDate: '2019-05-30',
        genres: ['Drama', 'Thriller', 'Comedy'],
        runtime: 132,
      ),
      const Movie(
        id: 11,
        title: 'The Grand Budapest Hotel',
        overview:
            'The adventures of Gustave H, a legendary concierge at a famous European hotel between the wars, and Zero Moustafa, the lobby boy who becomes his most trusted friend. A whimsical Wes Anderson comedy.',
        posterPath: '/eWdyYQreja6JiPm9VTxBHKCAv2f.jpg',
        backdropPath: '/oAISjx6DvR2yUn9ANy8xcuYSKpd.jpg',
        rating: 8.1,
        releaseDate: '2014-03-28',
        genres: ['Comedy', 'Drama'],
        runtime: 99,
      ),
      const Movie(
        id: 12,
        title: 'Blade Runner 2049',
        overview:
            'Thirty years after the events of the first film, a new blade runner unearths a long-buried secret that has the potential to plunge what\'s left of society into chaos. His discovery leads him on a quest to find Rick Deckard.',
        posterPath: '/gajva2L0rPYkEWjzgFlBXCAVBE5.jpg',
        backdropPath: '/ilRyazdMJwN05exqhwK4tMKBYZs.jpg',
        rating: 7.9,
        releaseDate: '2017-10-06',
        genres: ['Science Fiction', 'Drama'],
        runtime: 164,
      ),
    ];
  }
}
