import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../utils/section_scroll.dart';
import '../utils/responsive.dart';
import '../theme/index.dart';
import 'fretix_logo.dart';

class TopNav extends StatelessWidget {
  const TopNav({super.key, required this.currentPath});

  final String currentPath;

  static const _links = [
    ('Beranda', HomeSection.top),
    ('Sedang Tayang', HomeSection.nowShowing),
    ('Segera Tayang', HomeSection.comingSoon),
  ];

  void _goTo(BuildContext context, HomeSection section) {
    sectionScroll.request(section);
    if (currentPath != '/') context.go('/');
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.theme.colors;
    final mobile = Breakpoints.isMobile(context);

    return Container(
      decoration: BoxDecoration(
        color: colors.background,
        border: Border(bottom: BorderSide(color: colors.border)),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1200),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: mobile ? 16 : 32),
            child: SizedBox(
              height: mobile ? 56 : 64,
              child: ListenableBuilder(
                listenable: sectionScroll,
                builder: (context, _) => Row(
                  children: [
                    GestureDetector(
                      onTap: () => _goTo(context, HomeSection.top),
                      child: const FretixLogo(height: 32),
                    ),
                    if (!mobile) ...[
                      const SizedBox(width: 24),
                      for (final (label, section) in _links)
                        _NavLink(
                          label: label,
                          active: currentPath == '/' &&
                              sectionScroll.current == section,
                          onTap: () => _goTo(context, section),
                        ),
                    ],
                    const Spacer(),
                    _TicketButton(onTap: () => context.go('/cek-tiket')),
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
    required this.active,
    required this.onTap,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.theme.colors;
    return Padding(
      padding: const EdgeInsets.only(right: 4),
      child: Material(
        color: active ? colors.secondary : const Color(0x00000000),
        borderRadius: BorderRadius.circular(8),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Text(
              label,
              style: AppText.bodyMd.copyWith(
                fontWeight: active ? FontWeight.w600 : FontWeight.w500,
                color: active ? colors.foreground : colors.mutedForeground,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TicketButton extends StatelessWidget {
  const _TicketButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.theme.colors;
    return Material(
      color: colors.secondary,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: colors.border),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: SizedBox(
            height: 40,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(FLucideIcons.ticket, size: 18, color: colors.foreground),
                const SizedBox(width: 6),
                Text(
                  'Cek Tiket',
                  style: AppText.labelSm.copyWith(color: colors.foreground),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}