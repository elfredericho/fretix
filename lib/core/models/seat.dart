/// Satu kursi di denah, lengkap dengan status terambil atau belum.
class Seat {
  const Seat({
    required this.id,
    required this.rowLabel,
    required this.seatNumber,
    required this.seatType,
    required this.isTaken,
  });

  final int id;
  final String rowLabel;
  final int seatNumber;

  /// 'regular' atau 'bed'.
  final String seatType;
  final bool isTaken;

  bool get isBed => seatType == 'bed';

  /// A1, B4, dan seterusnya.
  String get label => '$rowLabel$seatNumber';

  /// Dari hasil fungsi get_seat_map.
  factory Seat.fromMap(Map<String, dynamic> map) => Seat(
    id: map['seat_id'] as int,
    rowLabel: map['row_label'] as String,
    seatNumber: map['seat_number'] as int,
    seatType: map['seat_type'] as String,
    isTaken: map['taken'] as bool,
  );
}