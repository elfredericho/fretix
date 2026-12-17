import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:fretix/core/models/index.dart';
import 'package:fretix/core/supabase_client.dart';
import 'package:fretix/core/utils/index.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show PostgrestException;

class FilmFormController extends GetxController {
  FilmFormController({this.movie});

  /// Kosong = tambah film baru, terisi = ubah film.
  final Movie? movie;

  bool get isEditing => movie != null;

  final TextEditingController titleController = TextEditingController();
  final TextEditingController genreController = TextEditingController();
  final TextEditingController durationController = TextEditingController();
  final TextEditingController directorController = TextEditingController();
  final TextEditingController castController = TextEditingController();
  final TextEditingController scoreController = TextEditingController();
  final TextEditingController trailerController = TextEditingController();
  final TextEditingController posterController = TextEditingController();
  final TextEditingController synopsisController = TextEditingController();

  final RxString ageRating = RxString('13+');
  final RxString status = RxString('now');
  final Rxn<DateTime> releaseDate = Rxn<DateTime>();
  final RxBool isFeatured = RxBool(false);
  final RxBool isSaving = RxBool(false);

  /// Pesan error per kolom: title, genre, duration, release, score,
  /// poster, trailer.
  final RxMap<String, String> errors = RxMap<String, String>();

  /// Gagal menyimpan ke database.
  final RxnString submitError = RxnString();

  @override
  void onInit() {
    super.onInit();
    final existing = movie;
    if (existing == null) return;

    titleController.text = existing.title;
    genreController.text = existing.genre;
    durationController.text = '${existing.durationMin}';
    directorController.text = existing.director ?? '';
    castController.text = existing.castMembers.join(', ');
    scoreController.text = existing.score?.toString() ?? '';
    trailerController.text = existing.trailerUrl ?? '';
    posterController.text = existing.posterUrl ?? '';
    synopsisController.text = existing.synopsis ?? '';
    ageRating.value = existing.ageRating;
    status.value = existing.status;
    releaseDate.value = existing.releaseDate;
    isFeatured.value = existing.isFeatured;
  }

  @override
  void onClose() {
    for (final textController in [
      titleController,
      genreController,
      durationController,
      directorController,
      castController,
      scoreController,
      trailerController,
      posterController,
      synopsisController,
    ]) {
      textController.dispose();
    }
    super.onClose();
  }

  void clearError(String field) {
    if (errors.containsKey(field)) errors.remove(field);
  }

  bool _validate() {
    errors.clear();

    if (titleController.text.trim().isEmpty) {
      errors['title'] = 'Judul wajib diisi';
    }
    if (genreController.text.trim().isEmpty) {
      errors['genre'] = 'Genre wajib diisi';
    }
    final duration = int.tryParse(durationController.text.trim());
    if (duration == null || duration <= 0) {
      errors['duration'] = 'Isi durasi dalam menit';
    }
    if (status.value == 'soon' && releaseDate.value == null) {
      errors['release'] = 'Wajib diisi untuk film Segera Tayang';
    }

    final scoreText = scoreController.text.trim().replaceAll(',', '.');
    if (scoreText.isNotEmpty) {
      final score = double.tryParse(scoreText);
      if (score == null || score < 0 || score > 10) {
        errors['score'] = 'Skor harus 0 sampai 10';
      }
    }

    for (final (field, textController) in [
      ('poster', posterController),
      ('trailer', trailerController),
    ]) {
      final url = textController.text.trim();
      final isValidUrl =
          url.startsWith('http://') || url.startsWith('https://');
      if (url.isNotEmpty && !isValidUrl) {
        errors[field] = 'Awali dengan https://';
      }
    }
    return errors.isEmpty;
  }

  String? _nullIfEmpty(String text) {
    final trimmed = text.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  List<String> _castList() => castController.text
      .split(',')
      .map((name) => name.trim())
      .where((name) => name.isNotEmpty)
      .toList();

  Map<String, dynamic> _payload() {
    final scoreText = scoreController.text.trim().replaceAll(',', '.');
    final release = releaseDate.value;
    return {
      'title': titleController.text.trim(),
      'genre': genreController.text.trim(),
      'duration_min': int.parse(durationController.text.trim()),
      'age_rating': ageRating.value,
      'status': status.value,
      'synopsis': _nullIfEmpty(synopsisController.text),
      'poster_url': _nullIfEmpty(posterController.text),
      'release_date': release == null ? null : formatTanggalIso(release),
      'director': _nullIfEmpty(directorController.text),
      'cast_members': _castList(),
      'score': scoreText.isEmpty ? null : double.parse(scoreText),
      'trailer_url': _nullIfEmpty(trailerController.text),
      // Banner Beranda hanya berlaku untuk film yang sedang tayang.
      'is_featured': status.value == 'now' && isFeatured.value,
    };
  }

  /// true = tersimpan.
  Future<bool> save() async {
    if (isSaving.value) return false;
    FocusManager.instance.primaryFocus?.unfocus();
    submitError.value = null;
    if (!_validate()) return false;

    isSaving.value = true;
    try {
      final existing = movie;
      if (existing == null) {
        await supabase.from('movies').insert(_payload());
      } else {
        await supabase.from('movies').update(_payload()).eq('id', existing.id);
      }
      return true;
    } on PostgrestException catch (exception) {
      submitError.value = switch (exception.code) {
        '42501' => 'Kamu tidak punya izin. Pastikan sudah masuk sebagai admin.',
        '23514' => 'Ada isian yang tidak valid. Periksa kembali.',
        _ => exception.message,
      };
      return false;
    } catch (exception) {
      debugPrint('FilmFormController.save: $exception');
      submitError.value = 'Gagal menyimpan film. Coba lagi.';
      return false;
    } finally {
      isSaving.value = false;
    }
  }
}
