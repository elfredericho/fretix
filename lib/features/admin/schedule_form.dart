import 'package:flutter/services.dart';
import 'package:forui/forui.dart';
import 'package:fretix/core/components/index.dart';
import 'package:fretix/core/models/index.dart';
import 'package:fretix/core/theme/index.dart';
import 'package:fretix/core/utils/index.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import 'schedule_form_controller.dart';
import 'schedule_models.dart';

/// Membuka form jadwal. true = tersimpan.
Future<bool?> showScheduleForm(
  BuildContext context, {
  AdminShowtime? showtime,
  required DateTime initialDate,
  required List<Studio> studios,
  required int defaultStudioId,
}) {
  return showFormPanel(
    context,
    builder: (context, isDrawer) => ScheduleFormView(
      showtime: showtime,
      initialDate: initialDate,
      studios: studios,
      defaultStudioId: defaultStudioId,
      isDrawer: isDrawer,
    ),
  );
}

Future<void> _save(
  BuildContext context,
  ScheduleFormController controller,
) async {
  final isSaved = await controller.save();
  if (isSaved && context.mounted) closeFormPanel(context, result: true);
}

class ScheduleFormView extends StatelessWidget {
  const ScheduleFormView({
    super.key,
    this.showtime,
    required this.initialDate,
    required this.studios,
    required this.defaultStudioId,
    required this.isDrawer,
  });

  final AdminShowtime? showtime;
  final DateTime initialDate;
  final List<Studio> studios;
  final int defaultStudioId;
  final bool isDrawer;

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ScheduleFormController>(
      init: ScheduleFormController(
        showtime: showtime,
        initialDate: initialDate,
        studios: studios,
        defaultStudioId: defaultStudioId,
      ),
      tag: 'schedule_form_${showtime?.id ?? 'new'}',
      builder: (controller) => FormPanelFrame(
        isDrawer: isDrawer,
        title: controller.isEditing ? 'Ubah Jadwal' : 'Tambah Jadwal',
        body: _FormFields(controller: controller),
        footer: Obx(
          () => FormPanelFooter(
            horizontalPadding: isDrawer ? 24 : 16,
            isSaving: controller.isSaving.value,
            submitError: controller.submitError.value,
            onSave: () => _save(context, controller),
          ),
        ),
      ),
    );
  }
}

class _FormFields extends StatelessWidget {
  const _FormFields({required this.controller});

  final ScheduleFormController controller;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fTypography = context.fTypography;

    return Obx(() {
      final errors = controller.errors;
      final conflict = controller.conflictMessage.value;
      final movieOptions = controller.movieOptions.toList();
      final isLocked = controller.isLocked;

      final studioOptions = [
        for (final studio in controller.studios)
          DropdownOption<int>(
            value: studio.id,
            label:
                '${studio.name} · ${studio.isPremium ? 'Premium Lounge' : 'Reguler'}',
          ),
      ];

      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (isLocked) ...[
            const _InfoBanner(
              message:
                  'Jadwal ini sudah punya pesanan. Film, studio, dan waktunya '
                  'dikunci, hanya harga yang bisa diubah.',
            ),
            const SizedBox(height: 16),
          ],
          if (conflict != null && !isLocked) ...[
            _WarningBanner(message: conflict),
            const SizedBox(height: 16),
          ],
          if (controller.isLoadingOptions.value)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Center(child: FCircularProgress()),
            )
          else if (movieOptions.isEmpty)
            Text(
              'Belum ada film berstatus Sedang Tayang. Ubah status film di menu Film dulu.',
              style: fTypography.body.xs.copyWith(
                color: fColors.mutedForeground,
              ),
            )
          else
            LabeledDropdown<int>(
              label: 'Film',
              value: controller.movieId.value ?? movieOptions.first.id,
              isEnabled: !isLocked,
              helperText: 'Hanya film Sedang Tayang yang bisa dijadwalkan',
              errorText: errors['movie'],
              options: [
                for (final option in movieOptions)
                  DropdownOption<int>(value: option.id, label: option.title),
              ],
              onChanged: (id) {
                controller.movieId.value = id;
                controller.clearError('movie');
              },
            ),
          const SizedBox(height: 16),
          LabeledDropdown<int>(
            label: 'Studio',
            value: controller.studioId.value ?? controller.defaultStudioId,
            isEnabled: !isLocked,
            errorText: errors['studio'],
            options: studioOptions,
            onChanged: controller.setStudio,
          ),
          const SizedBox(height: 16),
          LabeledDateField(
            label: 'Tanggal',
            value: controller.date.value,
            isEnabled: !isLocked,
            isClearable: false,
            onChanged: (picked) {
              if (picked != null) controller.date.value = picked;
            },
          ),
          const SizedBox(height: 16),
          LabeledTimeField(
            label: 'Jam mulai',
            minutesOfDay: controller.startMinutes.value,
            isEnabled: !isLocked,
            helperText: controller.endHelper,
            errorText: errors['time'],
            onChanged: (minutes) {
              controller.startMinutes.value = minutes;
              controller.clearError('time');
            },
          ),
          const SizedBox(height: 16),
          LabeledTextField(
            label: 'Harga',
            hintText: '40000',
            helperText: 'Otomatis: Rp40.000 Reguler, Rp90.000 Premium Lounge',
            textController: controller.priceController,
            errorText: errors['price'],
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            prefix: Padding(
              padding: const EdgeInsets.only(left: 16, right: 8),
              child: Text(
                'Rp',
                style: fTypography.body.xs.copyWith(
                  fontWeight: FontWeight.w600,
                  color: fColors.mutedForeground,
                ),
              ),
            ),
            onChanged: (_) => controller.clearError('price'),
          ),
        ],
      );
    });
  }
}

/// Peringatan bentrok (oranye).
class _WarningBanner extends StatelessWidget {
  const _WarningBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final fCustomColors = context.fCustomColors;
    final fTypography = context.fTypography;
    final color = fCustomColors.warning;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        border: Border.all(color: color),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.warning_amber_rounded, size: 20, color: color),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: fTypography.body.xs2.copyWith(
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Keterangan netral (biru muda), mis. jadwal yang dikunci.
class _InfoBanner extends StatelessWidget {
  const _InfoBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fTypography = context.fTypography;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: fColors.primary.withValues(alpha: 0.06),
        border: Border.all(color: fColors.primary.withValues(alpha: 0.3)),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.lock_outline, size: 18, color: fColors.primary),
          const SizedBox(width: 10),
          Expanded(child: Text(message, style: fTypography.body.xs2)),
        ],
      ),
    );
  }
}
