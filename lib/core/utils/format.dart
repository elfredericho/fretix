const _hari = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];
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

String _dua(int n) => n.toString().padLeft(2, '0');

String hariSingkat(DateTime d) => _hari[d.weekday - 1];

String bulanSingkat(DateTime d) {
  final b = _bulanPanjang[d.month - 1];
  return d.month == 8 ? 'Agu' : b.substring(0, 3);
}

/// 40000 -> Rp40.000
String formatRupiah(int amount) =>
    'Rp${amount.toString().replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => '.')}';

/// 125 -> 2j 5m
String formatDurasi(int minutes) {
  final h = minutes ~/ 60, m = minutes % 60;
  return [if (h > 0) '${h}j', if (m > 0 || h == 0) '${m}m'].join(' ');
}

/// Desember 2026
String bulanTahun(DateTime d) => '${_bulanPanjang[d.month - 1]} ${d.year}';

/// 24 Des
String tanggalPendek(DateTime d) => '${d.day} ${bulanSingkat(d)}';

/// Sab, 12 Des
String tanggalSingkat(DateTime d) => '${hariSingkat(d)}, ${tanggalPendek(d)}';

/// 24 Des 2026
String tanggalDenganTahun(DateTime d) => '${tanggalPendek(d)} ${d.year}';

/// 18:45
String formatJam(DateTime t) => '${_dua(t.hour)}:${_dua(t.minute)}';

/// 1050 -> 17:30
String formatJamDariMenit(int m) => '${_dua(m ~/ 60)}:${_dua(m % 60)}';

/// 12 Des 2026 · 14:05
String formatTanggalJam(DateTime t) =>
    '${tanggalDenganTahun(t)} · ${formatJam(t)}';

/// 2026-12-12
String formatTanggalIso(DateTime d) =>
    '${d.year}-${_dua(d.month)}-${_dua(d.day)}';

/// 40000 -> Rp40k (bukan kelipatan 1000 -> format penuh)
String formatRupiahSingkat(int a) =>
    a % 1000 == 0 ? 'Rp${a ~/ 1000}k' : formatRupiah(a);

/// 3240000 -> Rp3,2jt, 850000 -> Rp850rb
String formatRupiahRingkas(int a) {
  if (a >= 1000000) {
    final m = a / 1000000;
    final t = m.toStringAsFixed(m >= 10 ? 0 : 1).replaceAll('.', ',');
    return 'Rp${t.replaceAll(RegExp(r',0$'), '')}jt';
  }
  return a >= 1000 ? 'Rp${(a / 1000).round()}rb' : 'Rp$a';
}

/// kasur -> Kasur
String capitalize(String s) =>
    s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);

/// +628123456789 -> 0812-3456-789
String formatNomorTelepon(String raw) {
  var d = raw.replaceAll(RegExp(r'\D'), '');
  if (d.startsWith('62')) d = '0${d.substring(2)}';
  if (d.length <= 8) return d;
  return '${d.substring(0, 4)}-${d.substring(4, 8)}-${d.substring(8)}';
}

bool isSameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

/// Hari ini, Kemarin, atau Sab, 12 Des
String labelHari(DateTime date) {
  final now = DateTime.now();
  final selisih = DateTime(
    now.year,
    now.month,
    now.day,
  ).difference(DateTime(date.year, date.month, date.day)).inDays;
  return switch (selisih) {
    0 => 'Hari ini',
    1 => 'Kemarin',
    _ => tanggalSingkat(date),
  };
}
