enum TicketCheckStatus { valid, used, invalid }

/// Hasil pemeriksaan satu tiket oleh petugas.
class TicketCheck {
  const TicketCheck({
    required this.status,
    required this.bookingCode,
    this.buyerName,
    this.movieTitle,
    this.studioLabel,
    this.isPremium = false,
    this.startsAt,
    this.seatLabels = const [],
    this.usedAt,
  }) : message = null;

  /// Kode atau QR yang tidak dikenali (tanpa memanggil database).
  const TicketCheck.invalid({required this.bookingCode, this.message})
    : status = TicketCheckStatus.invalid,
      buyerName = null,
      movieTitle = null,
      studioLabel = null,
      isPremium = false,
      startsAt = null,
      seatLabels = const [],
      usedAt = null;

  final TicketCheckStatus status;
  final String bookingCode;
  final String? message;
  final String? buyerName;
  final String? movieTitle;
  final String? studioLabel;
  final bool isPremium;
  final DateTime? startsAt;
  final List<String> seatLabels;
  final DateTime? usedAt;

  String get seatNoun => isPremium ? 'Kasur' : 'Kursi';

  factory TicketCheck.fromMap(
    Map<String, dynamic> map, {
    required String code,
  }) {
    final status = switch (map['result']) {
      'valid' => TicketCheckStatus.valid,
      'used' => TicketCheckStatus.used,
      _ => TicketCheckStatus.invalid,
    };
    if (status == TicketCheckStatus.invalid) {
      return TicketCheck.invalid(bookingCode: code);
    }

    final isPremium = map['is_premium'] == true;
    final startsAt = map['starts_at'] as String?;
    final usedAt = map['used_at'] as String?;

    return TicketCheck(
      status: status,
      bookingCode: map['booking_code'] as String? ?? code,
      buyerName: map['buyer_name'] as String?,
      movieTitle: map['movie_title'] as String?,
      studioLabel:
          '${map['studio_name'] ?? '-'} · ${isPremium ? 'Premium Lounge' : 'Reguler'}',
      isPremium: isPremium,
      startsAt: startsAt == null ? null : DateTime.parse(startsAt).toLocal(),
      seatLabels: [
        for (final seat in (map['seats'] as List?) ?? const []) '$seat',
      ],
      usedAt: usedAt == null ? null : DateTime.parse(usedAt).toLocal(),
    );
  }
}
