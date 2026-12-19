import 'package:forui/forui.dart';
import 'package:fretix/core/supabase_client.dart';
import 'package:fretix/core/theme/index.dart';
import 'package:fretix/core/utils/index.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'fretix_logo.dart';

class _AdminNavItem {
  const _AdminNavItem({
    required this.label,
    required this.path,
    required this.icon,
    required this.activeIcon,
    this.pageTitle,
  });

  final String label;
  final String path;
  final IconData icon;
  final IconData activeIcon;
  final String? pageTitle;

  String get title => pageTitle ?? label;

  bool isActive(String location) =>
      path == '/admin' ? location == '/admin' : location.startsWith(path);
}

const _adminNavItems = [
  _AdminNavItem(
    label: 'Dashboard',
    path: '/admin',
    icon: Icons.dashboard_outlined,
    activeIcon: Icons.dashboard,
  ),
  _AdminNavItem(
    label: 'Film',
    path: '/admin/film',
    icon: Icons.movie_outlined,
    activeIcon: Icons.movie,
  ),
  _AdminNavItem(
    label: 'Jadwal',
    path: '/admin/jadwal',
    icon: Icons.calendar_month_outlined,
    activeIcon: Icons.calendar_month,
    pageTitle: 'Manajemen Jadwal',
  ),
  _AdminNavItem(
    label: 'Pesanan',
    path: '/admin/pesanan',
    icon: Icons.receipt_long_outlined,
    activeIcon: Icons.receipt_long,
    pageTitle: 'Manajemen Pesanan',
  ),
  _AdminNavItem(
    label: 'Validasi Tiket',
    path: '/admin/validasi',
    icon: Icons.qr_code_scanner,
    activeIcon: Icons.qr_code_scanner,
  ),
];

String _titleFor(String location) {
  for (final item in _adminNavItems) {
    if (item.isActive(location)) return item.title;
  }
  return 'Admin';
}

/// Setelah keluar, penjaga rute otomatis mengarahkan ke halaman login.
Future<void> _signOut() => supabase.auth.signOut();

/// Kerangka semua halaman admin: sidebar (desktop) atau drawer (layar sempit).
class AdminShell extends StatelessWidget {
  const AdminShell({super.key, required this.location, required this.child});

  final String location;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.sizeOf(context).width >= Breakpoints.desktop;

    return Title(
      title: '${_titleFor(location)} · FRETIX Admin',
      color: context.fColors.primary,
      child: FScaffold(
        childPad: false,
        child: Material(
          type: MaterialType.transparency,
          child: isDesktop
              ? Row(
                  children: [
                    _Sidebar(location: location),
                    Expanded(
                      child: Column(
                        children: [
                          _DesktopTopBar(title: _titleFor(location)),
                          Expanded(child: child),
                        ],
                      ),
                    ),
                  ],
                )
              : _MobileLayout(location: location, child: child),
        ),
      ),
    );
  }
}

// ── Desktop ──────────────────────────────────────────────────────────

class _Sidebar extends StatelessWidget {
  const _Sidebar({required this.location});

  final String location;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;

    return Container(
      width: 240,
      decoration: BoxDecoration(
        color: fColors.background,
        border: Border(right: BorderSide(color: fColors.border)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            height: 64,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: fColors.border)),
            ),
            child: const Row(
              children: [FretixLogo(height: 34), SizedBox(width: 10)],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final item in _adminNavItems)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: _NavTile(
                      item: item,
                      isActive: item.isActive(location),
                      onTap: () => context.go(item.path),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _NavTile extends StatelessWidget {
  const _NavTile({
    required this.item,
    required this.isActive,
    required this.onTap,
  });

  final _AdminNavItem item;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fTypography = context.fTypography;
    final contentColor = isActive
        ? fColors.primaryForeground
        : fColors.mutedForeground;

    return Material(
      color: isActive ? fColors.primary : const Color(0x00000000),
      borderRadius: BorderRadius.circular(8),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        hoverColor: isActive ? const Color(0x00000000) : fColors.secondary,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              Icon(
                isActive ? item.activeIcon : item.icon,
                size: 20,
                color: contentColor,
              ),
              const SizedBox(width: 12),
              Text(
                item.label,
                style: fTypography.body.xs.copyWith(
                  fontWeight: FontWeight.w500,
                  color: contentColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DesktopTopBar extends StatelessWidget {
  const _DesktopTopBar({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fTypography = context.fTypography;

    return Container(
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: 32),
      decoration: BoxDecoration(
        color: fColors.background,
        border: Border(bottom: BorderSide(color: fColors.border)),
      ),
      child: Row(
        children: [
          Text(
            title,
            style: fTypography.display.lg.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(width: 12),
          Text('|', style: TextStyle(color: fColors.border)),
          const SizedBox(width: 12),
          Text(
            tanggalSingkat(DateTime.now()),
            style: fTypography.body.xs2.copyWith(
              fontSize: 13,
              color: fColors.mutedForeground,
            ),
          ),
          const Spacer(),
          Text(
            'Admin',
            style: fTypography.body.xs2.copyWith(
              color: fColors.mutedForeground,
            ),
          ),
          const SizedBox(width: 12),
          const _LogoutButton(),
        ],
      ),
    );
  }
}

class _LogoutButton extends StatelessWidget {
  const _LogoutButton();

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fTypography = context.fTypography;

    return Material(
      color: fColors.secondary,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: BorderSide(color: fColors.border),
      ),
      child: InkWell(
        onTap: _signOut,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.logout, size: 16, color: fColors.foreground),
              const SizedBox(width: 6),
              Text(
                'Keluar',
                style: fTypography.body.xs2.copyWith(
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Layar sempit ─────────────────────────────────────────────────────

class _MobileLayout extends StatefulWidget {
  const _MobileLayout({required this.location, required this.child});

  final String location;
  final Widget child;

  @override
  State<_MobileLayout> createState() => _MobileLayoutState();
}

class _MobileLayoutState extends State<_MobileLayout> {
  bool _isDrawerOpen = false;

  void _openDrawer() => setState(() => _isDrawerOpen = true);
  void _closeDrawer() => setState(() => _isDrawerOpen = false);

  @override
  Widget build(BuildContext context) {
    const animationDuration = Duration(milliseconds: 200);

    return Stack(
      children: [
        SafeArea(
          child: Column(
            children: [
              _MobileTopBar(
                title: _titleFor(widget.location),
                onMenuTap: _openDrawer,
              ),
              Expanded(child: widget.child),
            ],
          ),
        ),
        Positioned.fill(
          child: IgnorePointer(
            ignoring: !_isDrawerOpen,
            child: AnimatedOpacity(
              opacity: _isDrawerOpen ? 1 : 0,
              duration: animationDuration,
              child: GestureDetector(
                onTap: _closeDrawer,
                child: const ColoredBox(color: Color(0x4D0F172A)),
              ),
            ),
          ),
        ),
        Positioned(
          top: 0,
          bottom: 0,
          left: 0,
          width: 256,
          child: AnimatedSlide(
            offset: Offset(_isDrawerOpen ? 0 : -1, 0),
            duration: animationDuration,
            curve: Curves.easeOutCubic,
            child: _Drawer(location: widget.location, onClose: _closeDrawer),
          ),
        ),
      ],
    );
  }
}

class _MobileTopBar extends StatelessWidget {
  const _MobileTopBar({required this.title, required this.onMenuTap});

  final String title;
  final VoidCallback onMenuTap;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fTypography = context.fTypography;

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      color: fColors.background,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 40,
            child: Row(
              children: [
                Semantics(
                  label: 'Buka menu navigasi',
                  button: true,
                  child: GestureDetector(
                    onTap: onMenuTap,
                    behavior: HitTestBehavior.opaque,
                    child: SizedBox(
                      width: 40,
                      height: 40,
                      child: Icon(
                        Icons.menu,
                        size: 22,
                        color: fColors.foreground,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                const FretixLogo(height: 32),
                const SizedBox(width: 8),
                const Spacer(),
                const _LogoutButton(),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Text(title, style: fTypography.display.sm),
              const Spacer(),
              Text(
                tanggalSingkat(DateTime.now()),
                style: fTypography.body.xs2.copyWith(
                  color: fColors.mutedForeground,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Drawer extends StatelessWidget {
  const _Drawer({required this.location, required this.onClose});

  final String location;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fTypography = context.fTypography;

    final email = supabase.auth.currentUser?.email ?? '';
    final initial = email.isEmpty ? 'A' : email[0].toUpperCase();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: fColors.background,
        border: Border(right: BorderSide(color: fColors.border)),
      ),
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const FretixLogo(height: 30),
                const SizedBox(width: 8),
                const Spacer(),
                Semantics(
                  label: 'Tutup menu',
                  button: true,
                  child: GestureDetector(
                    onTap: onClose,
                    behavior: HitTestBehavior.opaque,
                    child: SizedBox(
                      width: 36,
                      height: 36,
                      child: Icon(
                        Icons.close,
                        size: 20,
                        color: fColors.mutedForeground,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            for (final item in _adminNavItems)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: _NavTile(
                  item: item,
                  isActive: item.isActive(location),
                  onTap: () {
                    onClose();
                    context.go(item.path);
                  },
                ),
              ),
            const Spacer(),
            Container(height: 1, color: fColors.border),
            const SizedBox(height: 16),
            Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: fColors.primary,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    initial,
                    style: fTypography.body.xs2.copyWith(
                      fontWeight: FontWeight.w600,
                      color: fColors.primaryForeground,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        email.isEmpty ? 'Admin' : email,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: fTypography.body.xs2.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        'Admin',
                        style: fTypography.body.xs2.copyWith(
                          fontSize: 11,
                          color: fColors.mutedForeground,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
