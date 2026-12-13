import 'package:forui/forui.dart';
import 'package:fretix/core/components/index.dart';
import 'package:fretix/core/theme/index.dart';
import 'package:fretix/core/utils/index.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class TopBar extends StatelessWidget {
  const TopBar({super.key, required this.currentPath});

  final String currentPath;

  static const _navLinks = [
    ('Beranda', HomeSection.top),
    ('Sedang Tayang', HomeSection.nowShowing),
    ('Segera Tayang', HomeSection.comingSoon),
  ];

  void _openSection(BuildContext context, HomeSection section) {
    navigateWithLeaveGuard(context, () {
      sectionScroll.request(section);
      if (currentPath != '/') context.go('/');
    });
  }

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final isMobile = Breakpoints.isMobile(context);

    return Container(
      decoration: BoxDecoration(
        color: fColors.background,
        border: Border(bottom: BorderSide(color: fColors.border)),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1200),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: isMobile ? 16 : 32),
            child: SizedBox(
              height: isMobile ? 56 : 64,
              child: ListenableBuilder(
                listenable: sectionScroll,
                builder: (context, _) => Row(
                  children: [
                    GestureDetector(
                      onTap: () => _openSection(context, HomeSection.top),
                      child: const FretixLogo(height: 32),
                    ),
                    if (!isMobile) ...[
                      const SizedBox(width: 24),
                      for (final (label, section) in _navLinks)
                        _NavLink(
                          label: label,
                          isActive:
                              currentPath == '/' &&
                              sectionScroll.current == section,
                          onTap: () => _openSection(context, section),
                        ),
                    ],
                    const Spacer(),
                    _CheckTicketButton(
                      onTap: () => navigateWithLeaveGuard(
                        context,
                        () => context.go('/cek-tiket'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavLink extends StatelessWidget {
  const _NavLink({
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  final String label;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fTypography = context.fTypography;
    return Padding(
      padding: const EdgeInsets.only(right: 4),
      child: Material(
        color: isActive ? fColors.secondary : const Color(0x00000000),
        borderRadius: BorderRadius.circular(8),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Text(
              label,
              style: fTypography.body.xs.copyWith(
                fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
                color: isActive ? fColors.foreground : fColors.mutedForeground,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CheckTicketButton extends StatelessWidget {
  const _CheckTicketButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fTypography = context.fTypography;

    return Material(
      color: const Color(0x00000000),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: fColors.primary.withValues(alpha: 0.5)),
      ),
      child: InkWell(
        onTap: onTap,
        hoverColor: fColors.primary.withValues(alpha: 0.06),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: SizedBox(
            height: 40,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(FLucideIcons.ticket, size: 18, color: fColors.primary),
                const SizedBox(width: 6),
                Text(
                  'Cek Tiket',
                  style: fTypography.body.xs2.copyWith(
                    fontWeight: FontWeight.w600,
                    color: fColors.primary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
