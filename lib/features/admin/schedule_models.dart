/// Satu jadwal tayang di daftar admin, lengkap dengan kursi terisi.
class AdminShowtime {
  const AdminShowtime({
    required this.id,
    required this.movieId,
    required this.movieTitle,
    required this.durationMin,
    required this.studioId,
    required this.startsAt,
    required this.endsAt,
    required this.price,
    required this.sold,
    required this.capacity,
  });

  final int id;
  final int movieId;
  final String movieTitle;
  final int durationMin;
  final int studioId;
  final DateTime startsAt;
  final DateTime endsAt;
  final int price;
  final int sold;
  final int capacity;

  /// Kursi terisi > 0 berarti ada pesanan aktif (lunas atau menunggu bayar).
  bool get isLocked => sold > 0;

  double get ratio => capacity == 0 ? 0 : sold / capacity;
}

/// Pilihan film di form jadwal.
class MovieOption {
  const MovieOption({
    required this.id,
    required this.title,
    required this.durationMin,
  });

  final int id;
  final String title;
  final int durationMin;

  factory MovieOption.fromMap(Map<String, dynamic> map) => MovieOption(
    id: map['id'] as int,
    title: map['title'] as String,
    durationMin: (map['duration_min'] as num).toInt(),
  );
}
