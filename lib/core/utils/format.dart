const _hari = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];
const _bulan = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'Mei',
  'Jun',
  'Jul',
  'Agu',
  'Sep',
  'Okt',
  'Nov',
  'Des',
];
const _bulanPanjang = [
  'Januari',
  'Februari',
  'Maret',
  'April',
  'Mei',
  'Juni',
  'Juli',
  'Agustus',
  'September',
  'Oktober',
  'November',
  'Desember',
];

/// 40000 -> Rp40.000
String formatRupiah(int amount) {
  final s = amount.toString();
  final buf = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) buf.write('.');
    buf.write(s[i]);
  }
  return 'Rp$buf';
}

/// 125 -> 2j 5m
String formatDurasi(int minutes) {
  final h = minutes ~/ 60;
  final m = minutes % 60;
  if (h == 0) return '${m}m';
  if (m == 0) return '${h}j';
  return '${h}j ${m}m';
}

String hariSingkat(DateTime d) => _hari[d.weekday - 1];
String bulanSingkat(DateTime d) => _bulan[d.month - 1];

/// Desember 2026
String bulanTahun(DateTime d) => '${_bulanPanjang[d.month - 1]} ${d.year}';

/// 24 Des
String tanggalPendek(DateTime d) => '${d.day} ${bulanSingkat(d)}';

/// Sab, 12 Des
String tanggalSingkat(DateTime d) => '${hariSingkat(d)}, ${tanggalPendek(d)}';

/// 18:45
String formatJam(DateTime time) =>
    '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';

/// 40000 jadi Rp40k (kalau bukan kelipatan 1000, pakai format penuh).
String formatRupiahSingkat(int amount) =>
    amount % 1000 == 0 ? 'Rp${amount ~/ 1000}k' : formatRupiah(amount);

bool isSameDay(DateTime first, DateTime second) =>
    first.year == second.year &&
    first.month == second.month &&
    first.day == second.day;

/// 2026-12-12 (untuk parameter alamat halaman)
String formatTanggalIso(DateTime date) =>
    '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

/// kasur jadi Kasur
String capitalize(String text) =>
    text.isEmpty ? text : text[0].toUpperCase() + text.substring(1);

/// 3240000 jadi Rp3,2jt, 850000 jadi Rp850rb
String formatRupiahRingkas(int amount) {
  if (amount >= 1000000) {
    final millions = amount / 1000000;
    var text = millions
        .toStringAsFixed(millions >= 10 ? 0 : 1)
        .replaceAll('.', ',');
    if (text.endsWith(',0')) text = text.substring(0, text.length - 2);
    return 'Rp${text}jt';
  }
  if (amount >= 1000) return 'Rp${(amount / 1000).round()}rb';
  return 'Rp$amount';
}

/// 24 Des 2026
String tanggalDenganTahun(DateTime date) =>
    '${date.day} ${bulanSingkat(date)} ${date.year}';

/// 1050 (menit sejak tengah malam) jadi 17:30
String formatJamDariMenit(int minutesOfDay) =>
    '${(minutesOfDay ~/ 60).toString().padLeft(2, '0')}:'
    '${(minutesOfDay % 60).toString().padLeft(2, '0')}';

/// 12 Des 2026 · 14:05
String formatTanggalJam(DateTime time) =>
    '${tanggalDenganTahun(time)} · ${formatJam(time)}';

/// +628123456789 atau 628123456789 jadi 0812-3456-789
String formatNomorTelepon(String raw) {
  var digits = raw.replaceAll(RegExp(r'[^0-9]'), '');
  if (digits.startsWith('62')) digits = '0${digits.substring(2)}';
  if (digits.length <= 8) return digits;
  return '${digits.substring(0, 4)}-${digits.substring(4, 8)}-${digits.substring(8)}';
}

/// Hari ini, Kemarin, atau Sab, 12 Des.
String labelHari(DateTime date) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final day = DateTime(date.year, date.month, date.day);
  final difference = today.difference(day).inDays;
  if (difference == 0) return 'Hari ini';
  if (difference == 1) return 'Kemarin';
  return tanggalSingkat(date);
}
