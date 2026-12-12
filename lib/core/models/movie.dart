class Movie {
  const Movie({
    required this.id,
    required this.title,
    required this.genre,
    required this.durationMin,
    required this.ageRating,
    required this.status,
    this.posterUrl,
    this.releaseDate,
  });

  final String id;
  final String title;
  final String genre;
  final int durationMin;
  final String ageRating;
  final String status;
  final String? posterUrl;
  final DateTime? releaseDate;

  factory Movie.fromMap(Map<String, dynamic> m) => Movie(
    id: m['id']?.toString() ?? '',
    title: m['title'] as String,
    genre: m['genre'] as String? ?? '',
    durationMin: (m['duration_min'] as num?)?.toInt() ?? 0,
    ageRating: m['age_rating'] as String? ?? '',
    status: m['status'] as String? ?? '',
    posterUrl: m['poster_url'] as String?,
    releaseDate: m['release_date'] == null
        ? null
        : DateTime.tryParse(m['release_date'] as String),
  );
}
