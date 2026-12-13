import 'movie.dart';

class BookingOrder {
  const BookingOrder({
    required this.bookingCode,
    required this.status,
    required this.expiresAt,
    required this.ticketTotal,
    required this.serviceFee,
    required this.totalAmount,
    required this.movieTitle,
    required this.genre,
    required this.ageRating,
    required this.durationMin,
    required this.studioName,
    required this.studioType,
    required this.startsAt,
    required this.seatLabels,
    this.showtimeId,
    this.movieId,
    this.buyerName,
    this.usedAt,
    this.posterUrl,
  });

  final String bookingCode;
  final String status;
  final int? showtimeId;
  final int? movieId;
  final DateTime expiresAt;
  final int ticketTotal;
  final int serviceFee;
  final int totalAmount;
  final String movieTitle;
  final String genre;
  final String ageRating;
  final int durationMin;
  final String studioName;

  /// 'regular' atau 'premium'.
  final String studioType;
  final DateTime startsAt;

  /// ['C4', 'C5']
  final List<String> seatLabels;
  final String? buyerName;
  final DateTime? usedAt;
  final String? posterUrl;

  bool get isPaid => status == 'paid';
  bool get isUsed => usedAt != null;

  bool get isPremium => studioType == 'premium';
  String get seatNoun => isPremium ? 'kasur' : 'kursi';
  String get studioTypeLabel => isPremium ? 'Premium Lounge' : 'Reguler';
  int get seatCount => seatLabels.length;
  int get unitPrice => seatCount == 0 ? 0 : ticketTotal ~/ seatCount;

  /// Untuk menampilkan poster lewat PosterArt.
  Movie toMovie() => Movie(
    id: movieId ?? 0,
    title: movieTitle,
    genre: genre,
    durationMin: durationMin,
    ageRating: ageRating,
    status: 'now',
    posterUrl: posterUrl,
  );

  factory BookingOrder.fromMap(Map<String, dynamic> map) => BookingOrder(
    bookingCode: map['booking_code'] as String,
    status: map['status'] as String,
    showtimeId: (map['showtime_id'] as num?)?.toInt(),
    movieId: (map['movie_id'] as num?)?.toInt(),
    expiresAt: DateTime.parse(map['expires_at'] as String).toLocal(),
    ticketTotal: (map['ticket_total'] as num).toInt(),
    serviceFee: (map['service_fee'] as num).toInt(),
    totalAmount: (map['total_amount'] as num).toInt(),
    movieTitle: map['movie'] as String,
    genre: map['genre'] as String,
    ageRating: map['age_rating'] as String,
    durationMin: (map['duration_min'] as num).toInt(),
    studioName: map['studio'] as String,
    studioType: map['studio_type'] as String,
    startsAt: DateTime.parse(map['starts_at'] as String).toLocal(),
    seatLabels: ((map['seats'] as List?) ?? const []).cast<String>(),
    buyerName: map['buyer_name'] as String?,
    usedAt: map['used_at'] == null
        ? null
        : DateTime.parse(map['used_at'] as String).toLocal(),
    posterUrl: map['poster_url'] as String?,
  );
}
