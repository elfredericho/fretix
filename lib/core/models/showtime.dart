/// Studio bioskop (Studio 1, 2, 3).
class Studio {
  const Studio({
    required this.id,
    required this.name,
    required this.type,
    required this.rowsCount,
    required this.colsCount,
    this.basePrice = 0,
  });

  final int id;
  final String name;
  final String type;
  final int rowsCount;
  final int colsCount;
  final int basePrice;

  bool get isPremium => type == 'premium';
  int get capacity => rowsCount * colsCount;
  String get seatNoun => isPremium ? 'kasur' : 'kursi';
  int get guestsPerSeat => isPremium ? 2 : 1;

  factory Studio.fromMap(Map<String, dynamic> map) => Studio(
    id: map['id'] as int,
    name: map['name'] as String,
    type: map['type'] as String,
    rowsCount: map['rows_count'] as int,
    colsCount: map['cols_count'] as int,
    basePrice: (map['base_price'] as num?)?.toInt() ?? 0,
  );
}

/// Satu jadwal tayang. soldSeats diisi dari view showtime_stats.
class Showtime {
  const Showtime({
    required this.id,
    required this.movieId,
    required this.studio,
    required this.startsAt,
    required this.price,
    this.soldSeats = 0,
  });

  final int id;
  final int movieId;
  final Studio studio;
  final DateTime startsAt;
  final int price;
  final int soldSeats;

  int get remainingSeats => studio.capacity - soldSeats;
  bool get isSoldOut => remainingSeats <= 0;

  /// "Sisa N" muncul kalau kursi tinggal 25% atau kurang.
  bool get isFewSeats => !isSoldOut && remainingSeats <= studio.capacity * 0.25;

  factory Showtime.fromMap(Map<String, dynamic> map) => Showtime(
    id: map['id'] as int,
    movieId: map['movie_id'] as int,
    studio: Studio.fromMap(map['studios'] as Map<String, dynamic>),
    startsAt: DateTime.parse(map['starts_at'] as String).toLocal(),
    price: map['price'] as int,
  );

  Showtime copyWith({int? soldSeats}) => Showtime(
    id: id,
    movieId: movieId,
    studio: studio,
    startsAt: startsAt,
    price: price,
    soldSeats: soldSeats ?? this.soldSeats,
  );
}
