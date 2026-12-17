/// Pendapatan satu hari (untuk grafik 7 hari).
class DailySales {
  const DailySales({required this.date, required this.revenue});

  final DateTime date;
  final int revenue;
}

/// Okupansi satu penayangan hari ini.
class ShowingOccupancy {
  const ShowingOccupancy({
    required this.movieTitle,
    required this.studioName,
    required this.startsAt,
    required this.sold,
    required this.capacity,
  });

  final String movieTitle;
  final String studioName;
  final DateTime startsAt;
  final int sold;
  final int capacity;

  double get ratio => capacity == 0 ? 0 : sold / capacity;
  int get percent => (ratio * 100).round();
}

/// Satu baris di daftar pesanan terbaru.
class RecentOrder {
  const RecentOrder({
    required this.bookingCode,
    required this.movieTitle,
    required this.seatLabels,
    required this.totalAmount,
    required this.status,
  });

  final String bookingCode;
  final String movieTitle;
  final List<String> seatLabels;
  final int totalAmount;

  /// paid, pending, expired, atau cancelled (pending yang waktunya habis
  /// sudah dihitung sebagai expired).
  final String status;
}
