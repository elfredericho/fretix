part of 'theme.dart';

/// Color tokens FRETIX Cobalt.
final FColors lightColors = FColors(
  brightness: .light,
  systemOverlayStyle: .dark,
  barrier: Color(0x33000000),
  background: Color(0xFFFFFFFF),
  foreground: Color(0xFF0F172A),
  primary: Color(0xFF1D3FBB),
  primaryForeground: Color(0xFFFFFFFF),
  secondary: Color(0xFFF4F4F5),
  secondaryForeground: Color(0xFF0F172A),
  muted: Color(0xFFE9E9EC),
  mutedForeground: Color(0xFF71717A),
  destructive: Color(0xFFDC2626),
  destructiveForeground: Color(0xFFFFFFFF),
  error: Color(0xFFDC2626),
  errorForeground: Color(0xFFFFFFFF),
  card: Color(0xFFF4F4F5),
  border: Color(0xFFE4E4E7),
  extensions: const [FCustomColors.light],
);

/// Belum dipakai: dark theme baru dibuat kalau diminta.
final FColors darkColors = FColors(
  brightness: .dark,
  systemOverlayStyle: .light,
  barrier: Color(0x7A000000),
  background: Color(0xFF121316),
  foreground: Color(0xFFF2F3F5),
  primary: Color(0xFF5B7CFF),
  primaryForeground: Color(0xFFFFFFFF),
  secondary: Color(0xFF1C1D21),
  secondaryForeground: Color(0xFFF2F3F5),
  muted: Color(0xFF26272C),
  mutedForeground: Color(0xFF9CA0AB),
  destructive: Color(0xFFF87171),
  destructiveForeground: Color(0xFFFFFFFF),
  error: Color(0xFFF87171),
  errorForeground: Color(0xFFFFFFFF),
  card: Color(0xFF1C1D21),
  border: Color(0xFF2C2E35),
  extensions: const [FCustomColors.dark],
);

/// Akses: context.theme.colors.app.accent
extension FColorsExtensions on FColors {
  FCustomColors get app => extension<FCustomColors>();
}

/// Warna khusus FRETIX yang nggak punya slot di Forui.
class FCustomColors extends ThemeExtension<FCustomColors> {
  /// Kuning: badge usia, chip tanggal terpilih, kursi terpilih.
  final Color accent;
  final Color onAccent;
  final Color success;
  final Color warning;
  final Color seatAvailable;
  final Color seatAvailableBorder;
  final Color seatSelected;
  final Color seatSold;
  final Color seatBooked;

  const FCustomColors({
    required this.accent,
    required this.onAccent,
    required this.success,
    required this.warning,
    required this.seatAvailable,
    required this.seatAvailableBorder,
    required this.seatSelected,
    required this.seatSold,
    required this.seatBooked,
  });

  static const light = FCustomColors(
    accent: Color(0xFFFFC400),
    onAccent: Color(0xFF0F172A),
    success: Color(0xFF16A34A),
    warning: Color(0xFFF97316),
    seatAvailable: Color(0xFFFFFFFF),
    seatAvailableBorder: Color(0xFFC9D0E0),
    seatSelected: Color(0xFFFFC400),
    seatSold: Color(0xFFE6E9F2),
    seatBooked: Color(0xFFF28B8B),
  );

  static const dark = FCustomColors(
    accent: Color(0xFFFFC400),
    onAccent: Color(0xFF0F172A),
    success: Color(0xFF34D399),
    warning: Color(0xFFFB923C),
    seatAvailable: Color(0xFF1C1D21),
    seatAvailableBorder: Color(0xFF3A3D46),
    seatSelected: Color(0xFFFFC400),
    seatSold: Color(0xFF17181B),
    seatBooked: Color(0xFF8F4A4A),
  );

  @override
  FCustomColors copyWith() => this;

  @override
  FCustomColors lerp(covariant FCustomColors? other, double t) => this;
}
