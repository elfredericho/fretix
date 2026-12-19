import 'package:forui/forui.dart';
import 'package:fretix/core/theme/index.dart';
import 'package:fretix/core/utils/index.dart';
import 'package:material_ui/material_ui.dart';

import 'order_widgets.dart';

/// Membuka panel form: drawer kanan di desktop, bottom sheet di layar sempit.
/// Mengembalikan true kalau form menutup dengan hasil tersimpan.
Future<bool?> showFormPanel(
  BuildContext context, {
  required Widget Function(BuildContext context, bool isDrawer) builder,
}) {
  final isDesktop = MediaQuery.sizeOf(context).width >= Breakpoints.desktop;

  if (isDesktop) {
    return showGeneralDialog<bool>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Tutup',
      barrierColor: const Color(0x330F172A),
      transitionDuration: const Duration(milliseconds: 220),
      pageBuilder: (dialogContext, animation, secondaryAnimation) => Align(
        alignment: Alignment.centerRight,
        child: SizedBox(
          width: 400,
          height: double.infinity,
          child: builder(dialogContext, true),
        ),
      ),
      transitionBuilder: (context, animation, secondaryAnimation, child) =>
          SlideTransition(
            position: Tween<Offset>(begin: const Offset(1, 0), end: Offset.zero)
                .animate(
                  CurvedAnimation(
                    parent: animation,
                    curve: Curves.easeOutCubic,
                  ),
                ),
            child: child,
          ),
    );
  }

  return showModalBottomSheet<bool>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    backgroundColor: const Color(0x00000000),
    barrierColor: const Color(0x660F172A),
    builder: (sheetContext) => builder(sheetContext, false),
  );
}

void closeFormPanel(BuildContext context, {bool? result}) =>
    Navigator.of(context, rootNavigator: true).pop(result);

/// Bingkai panel: header berjudul, isi yang bisa di-scroll, dan footer.
class FormPanelFrame extends StatelessWidget {
  const FormPanelFrame({
    super.key,
    required this.isDrawer,
    required this.title,
    required this.body,
    required this.footer,
  });

  final bool isDrawer;
  final String title;
  final Widget body;
  final Widget footer;

  @override
  Widget build(BuildContext context) {
    return isDrawer ? _buildDrawer(context) : _buildSheet(context);
  }

  Widget _buildDrawer(BuildContext context) {
    final fColors = context.fColors;

    return Material(
      color: fColors.background,
      child: Container(
        decoration: BoxDecoration(
          border: Border(left: BorderSide(color: fColors.border)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _PanelHeader(title: title, horizontalPadding: 24),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: body,
              ),
            ),
            footer,
          ],
        ),
      ),
    );
  }

  Widget _buildSheet(BuildContext context) {
    final fColors = context.fColors;
    final maxHeight = MediaQuery.sizeOf(context).height * 0.9;

    return AnimatedPadding(
      duration: const Duration(milliseconds: 150),
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Material(
        color: fColors.background,
        clipBehavior: Clip.antiAlias,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: maxHeight),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 10, bottom: 4),
                child: Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: fColors.border,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
              ),
              _PanelHeader(title: title, horizontalPadding: 16),
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: body,
                ),
              ),
              footer,
            ],
          ),
        ),
      ),
    );
  }
}

class _PanelHeader extends StatelessWidget {
  const _PanelHeader({required this.title, required this.horizontalPadding});

  final String title;
  final double horizontalPadding;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fTypography = context.fTypography;

    return Container(
      height: 56,
      padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: fColors.border)),
      ),
      child: Row(
        children: [
          Expanded(child: Text(title, style: fTypography.display.sm)),
          Semantics(
            label: 'Tutup',
            button: true,
            child: GestureDetector(
              onTap: () => closeFormPanel(context),
              behavior: HitTestBehavior.opaque,
              child: SizedBox(
                width: 36,
                height: 36,
                child: Icon(
                  FLucideIcons.x,
                  size: 20,
                  color: fColors.mutedForeground,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Footer panel: pesan gagal (kalau ada), tombol Batal dan Simpan.
class FormPanelFooter extends StatelessWidget {
  const FormPanelFooter({
    super.key,
    required this.isSaving,
    required this.submitError,
    required this.onSave,
    this.horizontalPadding = 24,
  });

  final bool isSaving;
  final String? submitError;
  final VoidCallback onSave;
  final double horizontalPadding;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final error = submitError;

    return Container(
      padding: EdgeInsets.fromLTRB(
        horizontalPadding,
        14,
        horizontalPadding,
        14,
      ),
      decoration: BoxDecoration(
        color: fColors.background,
        border: Border(top: BorderSide(color: fColors.border)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (error != null) NoticeText(error),
            Row(
              children: [
                Expanded(
                  child: _FooterButton(
                    label: 'Batal',
                    isFilled: false,
                    onTap: () => closeFormPanel(context),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _FooterButton(
                    label: isSaving ? 'Menyimpan...' : 'Simpan',
                    isFilled: true,
                    onTap: isSaving ? null : onSave,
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

class _FooterButton extends StatelessWidget {
  const _FooterButton({
    required this.label,
    required this.isFilled,
    required this.onTap,
  });

  final String label;
  final bool isFilled;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fTypography = context.fTypography;
    final isDisabled = onTap == null;

    return SizedBox(
      height: 48,
      child: Material(
        color: isFilled
            ? (isDisabled ? fColors.muted : fColors.primary)
            : fColors.background,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: isFilled ? BorderSide.none : BorderSide(color: fColors.primary),
        ),
        child: InkWell(
          onTap: onTap,
          child: Center(
            child: Text(
              label,
              style: fTypography.body.xs.copyWith(
                fontWeight: FontWeight.w600,
                color: isFilled
                    ? (isDisabled
                          ? fColors.mutedForeground
                          : fColors.primaryForeground)
                    : fColors.primary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
