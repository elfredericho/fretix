import 'package:flutter/services.dart';
import 'package:forui/forui.dart';
import 'package:fretix/core/components/index.dart';
import 'package:fretix/core/models/index.dart';
import 'package:fretix/core/theme/index.dart';
import 'package:fretix/core/utils/index.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import 'film_form_controller.dart';
import 'films_controller.dart';

/// Membuka form: drawer kanan di desktop, bottom sheet di layar sempit.
/// Mengembalikan true kalau film tersimpan.
Future<bool?> showFilmForm(BuildContext context, {Movie? movie}) {
  final isDesktop = MediaQuery.sizeOf(context).width >= Breakpoints.desktop;

  if (isDesktop) {
    return showGeneralDialog<bool>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Tutup',
      barrierColor: const Color(0x330F172A),
      transitionDuration: const Duration(milliseconds: 220),
      pageBuilder: (context, animation, secondaryAnimation) => Align(
        alignment: Alignment.centerRight,
        child: SizedBox(
          width: 400,
          height: double.infinity,
          child: FilmFormView(movie: movie, isDrawer: true),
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
    builder: (context) => FilmFormView(movie: movie, isDrawer: false),
  );
}

void _closeForm(BuildContext context) =>
    Navigator.of(context, rootNavigator: true).pop();

Future<void> _save(BuildContext context, FilmFormController controller) async {
  final isSaved = await controller.save();
  if (isSaved && context.mounted) {
    Navigator.of(context, rootNavigator: true).pop(true);
  }
}

class FilmFormView extends StatelessWidget {
  const FilmFormView({super.key, this.movie, required this.isDrawer});

  final Movie? movie;
  final bool isDrawer;

  @override
  Widget build(BuildContext context) {
    return GetBuilder<FilmFormController>(
      init: FilmFormController(movie: movie),
      tag: 'film_form_${movie?.id ?? 'new'}',
      builder: (controller) => isDrawer
          ? _DrawerFrame(controller: controller)
          : _SheetFrame(controller: controller),
    );
  }
}

// ── Bingkai ──────────────────────────────────────────────────────────

class _DrawerFrame extends StatelessWidget {
  const _DrawerFrame({required this.controller});

  final FilmFormController controller;

  @override
  Widget build(BuildContext context) {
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
            _FormHeader(
              title: controller.isEditing ? 'Ubah Film' : 'Tambah Film',
              horizontalPadding: 24,
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: _FormFields(controller: controller),
              ),
            ),
            _FormFooter(controller: controller, horizontalPadding: 24),
          ],
        ),
      ),
    );
  }
}

class _SheetFrame extends StatelessWidget {
  const _SheetFrame({required this.controller});

  final FilmFormController controller;

  @override
  Widget build(BuildContext context) {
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
              _FormHeader(
                title: controller.isEditing ? 'Ubah Film' : 'Tambah Film',
                horizontalPadding: 16,
              ),
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: _FormFields(controller: controller),
                ),
              ),
              _FormFooter(controller: controller, horizontalPadding: 16),
            ],
          ),
        ),
      ),
    );
  }
}

class _FormHeader extends StatelessWidget {
  const _FormHeader({required this.title, required this.horizontalPadding});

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
              onTap: () => _closeForm(context),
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

class _FormFooter extends StatelessWidget {
  const _FormFooter({
    required this.controller,
    required this.horizontalPadding,
  });

  final FilmFormController controller;
  final double horizontalPadding;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;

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
        child: Obx(() {
          final submitError = controller.submitError.value;
          final isSaving = controller.isSaving.value;

          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (submitError != null) NoticeText(submitError),
              Row(
                children: [
                  Expanded(
                    child: _FooterButton(
                      label: 'Batal',
                      isFilled: false,
                      onTap: () => _closeForm(context),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _FooterButton(
                      label: isSaving ? 'Menyimpan...' : 'Simpan',
                      isFilled: true,
                      onTap: isSaving ? null : () => _save(context, controller),
                    ),
                  ),
                ],
              ),
            ],
          );
        }),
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

// ── Isian ────────────────────────────────────────────────────────────

class _FormFields extends StatelessWidget {
  const _FormFields({required this.controller});

  final FilmFormController controller;

  static const _ageOptions = [
    DropdownOption<String>(value: 'SU', label: 'SU'),
    DropdownOption<String>(value: '13+', label: '13+'),
    DropdownOption<String>(value: '17+', label: '17+'),
  ];

  @override
  Widget build(BuildContext context) {
    final statusOptions = [
      for (final entry in filmStatusLabels.entries)
        DropdownOption<String>(value: entry.key, label: entry.value),
    ];

    return Obx(() {
      final errors = controller.errors;
      final status = controller.status.value;

      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LabeledTextField(
            label: 'Judul',
            hintText: 'Masukkan judul film',
            textController: controller.titleController,
            errorText: errors['title'],
            onChanged: (_) => controller.clearError('title'),
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: LabeledTextField(
                  label: 'Genre',
                  hintText: 'Contoh: Thriller',
                  textController: controller.genreController,
                  errorText: errors['genre'],
                  onChanged: (_) => controller.clearError('genre'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: LabeledTextField(
                  label: 'Durasi (menit)',
                  hintText: '125',
                  textController: controller.durationController,
                  errorText: errors['duration'],
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  onChanged: (_) => controller.clearError('duration'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: LabeledDropdown<String>(
                  label: 'Rating usia',
                  value: controller.ageRating.value,
                  options: _ageOptions,
                  onChanged: (value) => controller.ageRating.value = value,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: LabeledDropdown<String>(
                  label: 'Status',
                  value: status,
                  options: statusOptions,
                  onChanged: (value) {
                    controller.status.value = value;
                    controller.clearError('release');
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          LabeledDateField(
            label: 'Tanggal Rilis',
            value: controller.releaseDate.value,
            helperText: 'Diisi untuk film Segera Tayang',
            errorText: errors['release'],
            onChanged: (date) {
              controller.releaseDate.value = date;
              controller.clearError('release');
            },
          ),
          const SizedBox(height: 16),
          LabeledTextField(
            label: 'Sutradara',
            hintText: 'Nama sutradara',
            textController: controller.directorController,
          ),
          const SizedBox(height: 16),
          LabeledTextField(
            label: 'Pemeran',
            hintText: 'Dimas Aryaka, Laras Wening',
            helperText: 'Pisahkan dengan koma',
            textController: controller.castController,
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: LabeledTextField(
                  label: 'Skor (0-10)',
                  hintText: '8.2',
                  textController: controller.scoreController,
                  errorText: errors['score'],
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                  ],
                  onChanged: (_) => controller.clearError('score'),
                ),
              ),
              const SizedBox(width: 12),
              const Spacer(),
            ],
          ),
          const SizedBox(height: 16),
          LabeledTextField(
            label: 'URL trailer',
            hintText: 'https://',
            textController: controller.trailerController,
            errorText: errors['trailer'],
            keyboardType: TextInputType.url,
            onChanged: (_) => controller.clearError('trailer'),
          ),
          const SizedBox(height: 16),
          LabeledTextField(
            label: 'URL poster',
            hintText: 'https://',
            textController: controller.posterController,
            errorText: errors['poster'],
            keyboardType: TextInputType.url,
            onChanged: (_) => controller.clearError('poster'),
          ),
          const SizedBox(height: 16),
          LabeledTextField(
            label: 'Sinopsis',
            hintText: 'Tulis ringkasan cerita film...',
            textController: controller.synopsisController,
            keyboardType: TextInputType.multiline,
            maxLines: 5,
            minLines: 3,
          ),
          if (status == 'now') ...[
            const SizedBox(height: 20),
            LabeledSwitch(
              label: 'Tampilkan di banner Beranda',
              description: 'Film ini muncul di bagian atas Beranda.',
              value: controller.isFeatured.value,
              onChanged: (value) => controller.isFeatured.value = value,
            ),
          ],
        ],
      );
    });
  }
}
