/// Satu pesanan di daftar admin, lengkap dengan data pembeli dan jadwal.
class AdminOrder {
  const AdminOrder({
    required this.bookingCode,
    required this.status,
    required this.movieTitle,
    required this.studioName,
    required this.isPremium,
    required this.startsAt,
    required this.seatLabels,
    required this.ticketTotal,
    required this.serviceFee,
    required this.totalAmount,
    required this.createdAt,
    required this.expiresAt,
    this.buyerName,
    this.buyerWhatsapp,
    this.buyerEmail,
    this.paidAt,
    this.usedAt,
  });

  final String bookingCode;

  /// paid, pending, expired, atau cancelled (pending yang waktunya habis
  /// sudah dihitung sebagai expired).
  final String status;
  final String? buyerName;
  final String? buyerWhatsapp;
  final String? buyerEmail;
  final String movieTitle;
  final String studioName;
  final bool isPremium;
  final DateTime startsAt;
  final List<String> seatLabels;
  final int ticketTotal;
  final int serviceFee;
  final int totalAmount;
  final DateTime createdAt;
  final DateTime expiresAt;
  final DateTime? paidAt;
  final DateTime? usedAt;

  bool get isUsed => status == 'paid' && usedAt != null;
  String get studioLabel =>
      '$studioName · ${isPremium ? 'Premium Lounge' : 'Reguler'}';
  String get seatNoun => isPremium ? 'kasur' : 'kursi';
  int get seatCount => seatLabels.length;
  int get unitPrice => seatCount == 0 ? 0 : ticketTotal ~/ seatCount;

  /// Teks untuk pencarian: kode, nama, film, dan nomor WhatsApp
  /// (format +62 maupun 0).
  String get searchText {
    final digits = (buyerWhatsapp ?? '').replaceAll(RegExp(r'[^0-9]'), '');
    final localDigits = digits.startsWith('62')
        ? '0${digits.substring(2)}'
        : digits;
    return '$bookingCode ${buyerName ?? ''} $movieTitle $digits $localDigits'
        .toLowerCase();
  }

  static DateTime? _parseDate(Object? value) =>
      value == null ? null : DateTime.parse(value as String).toLocal();

  static List<String> _parseSeatLabels(List? orderSeats) {
    final labels = <String>[];
    for (final orderSeat in orderSeats ?? const []) {
      final seat = (orderSeat as Map)['seats'];
      if (seat is Map) labels.add('${seat['row_label']}${seat['seat_number']}');
    }
    return labels..sort();
  }

  factory AdminOrder.fromMap(Map<String, dynamic> map, DateTime now) {
    final showtime = map['showtimes'] as Map?;
    final movie = showtime?['movies'] as Map?;
    final studio = showtime?['studios'] as Map?;
    final expiresAt = DateTime.parse(map['expires_at'] as String).toLocal();

    var status = map['status'] as String;
    if (status == 'pending' && expiresAt.isBefore(now)) status = 'expired';

    return AdminOrder(
      bookingCode: map['booking_code'] as String,
      status: status,
      buyerName: map['buyer_name'] as String?,
      buyerWhatsapp: map['buyer_whatsapp'] as String?,
      buyerEmail: map['buyer_email'] as String?,
      movieTitle: movie?['title'] as String? ?? '-',
      studioName: studio?['name'] as String? ?? '-',
      isPremium: studio?['type'] == 'premium',
      startsAt: _parseDate(showtime?['starts_at']) ?? expiresAt,
      seatLabels: _parseSeatLabels(map['order_seats'] as List?),
      ticketTotal: (map['ticket_total'] as num).toInt(),
      serviceFee: (map['service_fee'] as num).toInt(),
      totalAmount: (map['total_amount'] as num).toInt(),
      createdAt: _parseDate(map['created_at']) ?? expiresAt,
      expiresAt: expiresAt,
      paidAt: _parseDate(map['paid_at']),
      usedAt: _parseDate(map['used_at']),
    );
  }
}
