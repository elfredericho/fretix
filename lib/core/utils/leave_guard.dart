/// Isi dialog "yakin mau keluar?" beserta aksi yang dijalankan saat keluar.
class LeavePrompt {
  const LeavePrompt({
    required this.title,
    required this.message,
    this.stayLabel = 'Tetap di Sini',
    this.leaveLabel = 'Ya, Keluar',
    this.isDestructive = false,
    this.onLeave,
  });

  final String title;
  final String message;
  final String stayLabel;
  final String leaveLabel;

  /// true = tombol keluar berwarna merah (ada yang hilang atau dibatalkan).
  final bool isDestructive;

  /// Dijalankan setelah pengguna memilih keluar (mis. batalkan pesanan).
  final Future<void> Function()? onLeave;
}

/// Dipasang oleh halaman alur pemesanan. Navbar bertanya dulu sebelum pindah.
class LeaveGuard {
  LeavePrompt? _prompt;
  Object? _owner;

  LeavePrompt? get prompt => _prompt;

  void enable(LeavePrompt prompt, {required Object owner}) {
    _prompt = prompt;
    _owner = owner;
  }

  /// Hanya melepas kalau penjaganya memang milik [owner], supaya halaman
  /// lama yang ditutup tidak menghapus penjaga milik halaman baru.
  void disable({required Object owner}) {
    if (_owner != owner) return;
    _prompt = null;
    _owner = null;
  }

  void clear() {
    _prompt = null;
    _owner = null;
  }
}

final leaveGuard = LeaveGuard();
