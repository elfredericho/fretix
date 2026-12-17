import 'package:forui/forui.dart';
import 'package:fretix/core/auth_refresh.dart';
import 'package:fretix/core/components/index.dart';
import 'package:fretix/core/models/index.dart';
import 'package:fretix/core/supabase_client.dart';
import 'package:fretix/core/theme/index.dart';
import 'package:fretix/core/utils/index.dart';
import 'package:fretix/features/movies/home_page.dart';
import 'package:fretix/features/schedule/schedule_page.dart';
import 'package:fretix/features/seats/seat_page.dart';
import 'package:fretix/features/checkout/checkout_page.dart';
import 'package:fretix/features/payment/payment_controller.dart';
import 'package:fretix/features/payment/payment_page.dart';
import 'package:fretix/features/tickets/ticket_lookup_page.dart';
import 'package:fretix/features/tickets/ticket_page.dart';
import 'package:fretix/features/admin/admin_login_page.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

final appRouter = GoRouter(
  refreshListenable: AuthRefresh(),
  redirect: (context, state) {
    final path = state.uri.path;
    final isLoggedIn = supabase.auth.currentSession != null;

    // Halaman admin (kecuali login) wajib login.
    if (path.startsWith('/admin') && path != '/admin/login' && !isLoggedIn) {
      return '/admin/login';
    }
    // Sudah login, tidak perlu melihat halaman login lagi.
    if (path == '/admin/login' && isLoggedIn) return '/admin';
    return null;
  },
  routes: [
    GoRoute(
      path: '/admin/login',
      builder: (context, state) => const AdminLoginPage(),
    ),
    GoRoute(
      path: '/admin',
      builder: (context, state) => const _AdminPlaceholder(),
    ),
    ShellRoute(
      builder: (context, state, child) =>
          AppShell(location: state.uri.path, child: child),
      routes: [
        GoRoute(path: '/', builder: (context, state) => const HomePage()),
        GoRoute(
          path: '/jadwal/:movieId',
          builder: (context, state) {
            final movieId = int.tryParse(state.pathParameters['movieId'] ?? '');
            if (movieId == null) {
              return const _Placeholder('Film tidak ditemukan');
            }
            return SchedulePage(
              movieId: movieId,
              initialDate: DateTime.tryParse(
                state.uri.queryParameters['date'] ?? '',
              ),
              initialShowtimeId: int.tryParse(
                state.uri.queryParameters['showtime'] ?? '',
              ),
            );
          },
        ),
        GoRoute(
          path: '/kursi/:showtimeId',
          builder: (context, state) {
            final showtimeId = int.tryParse(
              state.pathParameters['showtimeId'] ?? '',
            );
            if (showtimeId == null) {
              return const _Placeholder('Jadwal tidak ditemukan');
            }
            return SeatPage(showtimeId: showtimeId);
          },
        ),
        GoRoute(
          path: '/checkout/:bookingCode',
          builder: (context, state) => CheckoutPage(
            bookingCode: state.pathParameters['bookingCode'] ?? '',
          ),
        ),
        GoRoute(
          path: '/pembayaran/:bookingCode',
          builder: (context, state) => PaymentPage(
            bookingCode: state.pathParameters['bookingCode'] ?? '',
            method: state.uri.queryParameters['method'] == 'qris'
                ? PaymentMethod.qris
                : PaymentMethod.bank,
          ),
        ),
        GoRoute(
          path: '/cek-tiket',
          builder: (context, state) => const TicketLookupPage(),
        ),
        GoRoute(
          path: '/tiket/:bookingCode',
          builder: (context, state) => TicketPage(
            bookingCode: state.pathParameters['bookingCode'] ?? '',
            initialOrder: state.extra is BookingOrder
                ? state.extra as BookingOrder
                : null,
          ),
        ),
      ],
    ),
  ],
);

/// Halaman alur pemesanan punya title bar sendiri di layar sempit,
/// jadi navbar atas disembunyikan di sana.
const _flowRoutePrefixes = [
  '/jadwal',
  '/kursi',
  '/checkout',
  '/pembayaran',
  '/tiket',
  '/cek-tiket',
];

/// Kerangka semua halaman pelanggan: bar di atas, isi halaman di bawah.
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.location, required this.child});

  final String location;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final isFlowRoute = _flowRoutePrefixes.any(location.startsWith);
    final showTopBar = !isFlowRoute || Breakpoints.isTwoColumn(context);

    return FScaffold(
      child: SafeArea(
        child: Material(
          type: MaterialType.transparency,
          child: Column(
            children: [
              if (showTopBar) TopBar(currentPath: location),
              Expanded(child: child),
            ],
          ),
        ),
      ),
    );
  }
}

class _Placeholder extends StatelessWidget {
  const _Placeholder(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    final fTypography = context.fTypography;
    return Center(child: Text(title, style: fTypography.display.lg));
  }
}

/// Sementara, sampai desain dashboard admin dikerjakan.
class _AdminPlaceholder extends StatelessWidget {
  const _AdminPlaceholder();

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fTypography = context.fTypography;

    return FScaffold(
      child: Material(
        type: MaterialType.transparency,
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Dashboard Admin', style: fTypography.display.lg),
              const SizedBox(height: 4),
              Text(
                supabase.auth.currentUser?.email ?? '',
                style: fTypography.body.xs.copyWith(
                  color: fColors.mutedForeground,
                ),
              ),
              const SizedBox(height: 16),
              GestureDetector(
                onTap: () => supabase.auth.signOut(),
                child: Text(
                  'Keluar',
                  style: fTypography.body.xs.copyWith(
                    fontWeight: FontWeight.w600,
                    color: fColors.destructive,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
