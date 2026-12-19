import 'package:flutter/services.dart';
import 'package:fretix/core/components/index.dart';
import 'package:fretix/core/models/index.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import 'film_form_controller.dart';
import 'films_controller.dart';

Future<bool?> showFilmForm(BuildContext context, {Movie? movie}) {
  return showFormPanel(
    context,
    builder: (context, isDrawer) =>
        FilmFormView(movie: movie, isDrawer: isDrawer),
  );
}

Future<void> _save(BuildContext context, FilmFormController controller) async {
  final isSaved = await controller.save();
  if (isSaved && context.mounted) closeFormPanel(context, result: true);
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
      builder: (controller) => FormPanelFrame(
        isDrawer: isDrawer,
        title: controller.isEditing ? 'Ubah Film' : 'Tambah Film',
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
