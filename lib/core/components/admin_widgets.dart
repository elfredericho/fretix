import 'package:forui/forui.dart';
import 'package:fretix/core/theme/index.dart';
import 'package:material_ui/material_ui.dart';

/// Tombol ikon di baris tabel atau kartu. onTap kosong = nonaktif.
class AdminIconAction extends StatelessWidget {
  const AdminIconAction({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.isDestructive = false,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onTap;
  final bool isDestructive;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final accentColor = isDestructive ? fColors.destructive : fColors.primary;
    final isDisabled = onTap == null;

    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        customBorder: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        hoverColor: isDisabled
            ? const Color(0x00000000)
            : accentColor.withValues(alpha: 0.08),
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Icon(
            icon,
            size: 20,
            color: isDisabled
                ? fColors.mutedForeground.withValues(alpha: 0.4)
                : fColors.mutedForeground,
          ),
        ),
      ),
    );
  }
}

/// Kotak pesan merah yang bisa ditutup.
class AdminNoticeBanner extends StatelessWidget {
  const AdminNoticeBanner({
    super.key,
    required this.message,
    required this.onDismiss,
  });

  final String message;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fTypography = context.fTypography;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: fColors.destructive.withValues(alpha: 0.06),
        border: Border.all(color: fColors.destructive),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(FLucideIcons.circleAlert, size: 18, color: fColors.destructive),
          const SizedBox(width: 10),
          Expanded(child: Text(message, style: fTypography.body.xs2)),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: onDismiss,
            behavior: HitTestBehavior.opaque,
            child: Icon(
              FLucideIcons.x,
              size: 16,
              color: fColors.mutedForeground,
            ),
          ),
        ],
      ),
    );
  }
}

/// Batang okupansi tipis (terisi dibanding kapasitas).
class OccupancyBar extends StatelessWidget {
  const OccupancyBar({super.key, required this.ratio});

  final double ratio;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;

    return Container(
      height: 6,
      alignment: Alignment.centerLeft,
      decoration: BoxDecoration(
        color: fColors.muted,
        borderRadius: BorderRadius.circular(999),
      ),
      child: FractionallySizedBox(
        widthFactor: ratio.clamp(0.0, 1.0).toDouble(),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: fColors.primary,
            borderRadius: BorderRadius.circular(999),
          ),
          child: const SizedBox(height: 6),
        ),
      ),
    );
  }
}
