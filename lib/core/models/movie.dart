class Movie {
  const Movie({
    required this.id,
    required this.title,
    required this.genre,
    required this.durationMin,
    required this.ageRating,
    required this.status,
    this.synopsis,
    this.posterUrl,
    this.releaseDate,
    this.director,
    this.castMembers = const [],
    this.score,
    this.trailerUrl,
    this.isFeatured = false,
  });

  final int id;
  final String title;
  final String genre;
  final int durationMin;
  final String ageRating;
  final String status;
  final String? synopsis;
  final String? posterUrl;
  final DateTime? releaseDate;
  final String? director;
  final List<String> castMembers;
  final double? score;
  final String? trailerUrl;
  final bool isFeatured;

  factory Movie.fromMap(Map<String, dynamic> map) => Movie(
    id: map['id'] as int,
    title: map['title'] as String,
    genre: map['genre'] as String? ?? '',
    durationMin: (map['duration_min'] as num?)?.toInt() ?? 0,
    ageRating: map['age_rating'] as String? ?? '',
    status: map['status'] as String? ?? '',
    synopsis: map['synopsis'] as String?,
    posterUrl: map['poster_url'] as String?,
    releaseDate: map['release_date'] == null
        ? null
        : DateTime.tryParse(map['release_date'] as String),
    director: map['director'] as String?,
    castMembers: (map['cast_members'] as List?)?.cast<String>() ?? const [],
    score: (map['score'] as num?)?.toDouble(),
    trailerUrl: map['trailer_url'] as String?,
    isFeatured: map['is_featured'] as bool? ?? false,
  );
}
