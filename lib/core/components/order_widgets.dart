import 'package:fretix/core/theme/index.dart';
import 'package:material_ui/material_ui.dart';

import 'badges.dart';

/// Baris "label ... nilai [badge]" untuk ringkasan pesanan.
class InfoRow extends StatelessWidget {
  const InfoRow({
    super.key,
    required this.label,
    required this.value,
    this.badge,
  });

  final String label;
  final String value;
  final Widget? badge;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fTypography = context.fTypography;

    return Row(
      children: [
        Text(
          label,
          style: fTypography.body.xs2.copyWith(color: fColors.mutedForeground),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Align(
            alignment: Alignment.centerRight,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: Text(
                    value,
                    textAlign: TextAlign.end,
                    style: fTypography.body.xs2.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                if (badge != null) ...[const SizedBox(width: 8), badge!],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Tipe studio: badge Premium, atau tag abu-abu "Reguler".
class StudioTypeTag extends StatelessWidget {
  const StudioTypeTag({super.key, required this.isPremium});

  final bool isPremium;

  @override
  Widget build(BuildContext context) {
    if (isPremium) return const PremiumBadge();

    final fColors = context.fColors;
    final fTypography = context.fTypography;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: fColors.muted,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        'Reguler',
        style: fTypography.body.xs2.copyWith(
          fontSize: 10,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

/// Pesan singkat berwarna merah (gagal, batas, dan sejenisnya).
class NoticeText extends StatelessWidget {
  const NoticeText(this.message, {super.key});

  final String message;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fTypography = context.fTypography;

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        message,
        style: fTypography.body.xs2.copyWith(
          fontWeight: FontWeight.w500,
          color: fColors.destructive,
        ),
      ),
    );
  }
}
