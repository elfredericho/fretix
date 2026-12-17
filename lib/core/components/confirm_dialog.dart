import 'package:fretix/core/theme/index.dart';
import 'package:fretix/core/utils/index.dart';
import 'package:material_ui/material_ui.dart';

/// Menampilkan dialog "yakin mau keluar?". true = pengguna memilih keluar.
Future<bool> showLeaveDialog(BuildContext context, LeavePrompt prompt) async {
  final shouldLeave = await showDialog<bool>(
    context: context,
    barrierColor: const Color(0x990F172A),
    builder: (_) => _LeaveDialog(prompt: prompt),
  );
  return shouldLeave ?? false;
}

/// Dialog konfirmasi umum (mis. hapus data). true = memilih [confirmLabel].
Future<bool> showConfirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
  String cancelLabel = 'Batal',
  bool isDestructive = false,
}) {
  return showLeaveDialog(
    context,
    LeavePrompt(
      title: title,
      message: message,
      stayLabel: cancelLabel,
      leaveLabel: confirmLabel,
      isDestructive: isDestructive,
    ),
  );
}

/// Menjalankan [navigate]. Kalau ada penjaga aktif, tanya pengguna dulu.
Future<void> navigateWithLeaveGuard(
  BuildContext context,
  VoidCallback navigate,
) async {
  final prompt = leaveGuard.prompt;
  if (prompt == null) {
    navigate();
    return;
  }
  final shouldLeave = await showLeaveDialog(context, prompt);
  if (!shouldLeave) return;
  await prompt.onLeave?.call();
  leaveGuard.clear();
  if (context.mounted) navigate();
}

class _LeaveDialog extends StatelessWidget {
  const _LeaveDialog({required this.prompt});

  final LeavePrompt prompt;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fTypography = context.fTypography;
    final leaveColor = prompt.isDestructive
        ? fColors.destructive
        : fColors.primary;

    return Dialog(
      backgroundColor: fColors.background,
      insetPadding: const EdgeInsets.all(24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 400),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(prompt.title, style: fTypography.display.lg),
              const SizedBox(height: 8),
              Text(
                prompt.message,
                style: fTypography.body.xs.copyWith(
                  height: 1.5,
                  color: fColors.mutedForeground,
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: _DialogButton(
                      label: prompt.leaveLabel,
                      color: leaveColor,
                      onTap: () => Navigator.of(context).pop(true),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _DialogButton(
                      label: prompt.stayLabel,
                      color: fColors.primary,
                      isFilled: true,
                      onTap: () => Navigator.of(context).pop(false),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DialogButton extends StatelessWidget {
  const _DialogButton({
    required this.label,
    required this.color,
    required this.onTap,
    this.isFilled = false,
  });

  final String label;
  final Color color;
  final VoidCallback onTap;
  final bool isFilled;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fTypography = context.fTypography;

    return Material(
      color: isFilled ? color : fColors.background,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: color),
      ),
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          height: 44,
          child: Center(
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: fTypography.body.xs.copyWith(
                fontWeight: FontWeight.w600,
                color: isFilled ? fColors.primaryForeground : color,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
