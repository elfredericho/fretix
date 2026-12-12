import 'package:forui/forui.dart';
import 'package:fretix/core/components/index.dart';
import 'package:fretix/core/theme/index.dart';
import 'package:fretix/features/movies/home_page.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

final appRouter = GoRouter(
  routes: [
    ShellRoute(
      builder: (context, state, child) =>
          AppShell(location: state.uri.path, child: child),
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => const HomePage(),
        ),
        GoRoute(
          path: '/cek-tiket',
          builder: (context, state) => const _Placeholder('Cek Tiket'),
        ),
      ],
    ),
  ],
);

/// Kerangka semua halaman pelanggan: bar di atas, isi halaman di bawah.
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.location, required this.child});

  final String location;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return FScaffold(
      child: SafeArea(
        child: Column(
          children: [
            TopBar(currentPath: location),
            Expanded(child: child),
          ],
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