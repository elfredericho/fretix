import 'package:fretix/core/theme/index.dart';
import 'package:material_ui/material_ui.dart';

/// Pesan gagal memuat dengan tombol "Coba lagi" (dan satu aksi tambahan).
class ErrorState extends StatelessWidget {
  const ErrorState({
    super.key,
    required this.message,
    required this.onRetry,
    this.secondaryLabel,
    this.onSecondary,
  });

  final String message;
  final VoidCallback onRetry;
  final String? secondaryLabel;
  final VoidCallback? onSecondary;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fTypography = context.fTypography;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              message,
              textAlign: TextAlign.center,
              style: fTypography.body.xs.copyWith(
                color: fColors.mutedForeground,
              ),
            ),
            const SizedBox(height: 12),
            GestureDetector(
              onTap: onRetry,
              child: Text(
                'Coba lagi',
                style: fTypography.body.xs.copyWith(
                  fontWeight: FontWeight.w600,
                  color: fColors.primary,
                ),
              ),
            ),
            if (secondaryLabel != null) ...[
              const SizedBox(height: 8),
              GestureDetector(
                onTap: onSecondary,
                child: Text(
                  secondaryLabel!,
                  style: fTypography.body.xs2.copyWith(
                    color: fColors.mutedForeground,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
