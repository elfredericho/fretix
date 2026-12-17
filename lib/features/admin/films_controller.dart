import 'package:flutter/widgets.dart';
import 'package:fretix/core/models/index.dart';
import 'package:fretix/core/supabase_client.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show PostgrestException;

/// Label status film (status di database: now, soon, archived).
const filmStatusLabels = {
  'now': 'Sedang Tayang',
  'soon': 'Segera Tayang',
  'archived': 'Arsip',
};

class FilmsController extends GetxController {
  final RxList<Movie> movies = RxList<Movie>([]);
  final RxBool isLoading = RxBool(true);

  /// Gagal memuat daftar (menggantikan seluruh isi halaman).
  final RxnString errorMessage = RxnString();

  /// Pesan di atas tabel (mis. film gagal dihapus).
  final RxnString noticeMessage = RxnString();

  final RxString searchQuery = RxString('');

  /// all, now, soon, atau archived.
  final RxString statusFilter = RxString('all');

  final TextEditingController searchController = TextEditingController();

  List<Movie> get filteredMovies {
    final query = searchQuery.value.trim().toLowerCase();
    final filter = statusFilter.value;
    return movies.where((movie) {
      final matchesStatus = filter == 'all' || movie.status == filter;
      final matchesQuery =
          query.isEmpty || movie.title.toLowerCase().contains(query);
      return matchesStatus && matchesQuery;
    }).toList();
  }

  @override
  void onInit() {
    super.onInit();
    load();
  }

  @override
  void onClose() {
    searchController.dispose();
    super.onClose();
  }

  void onSearchChanged(String query) => searchQuery.value = query;

  void setStatusFilter(String status) => statusFilter.value = status;

  void dismissNotice() => noticeMessage.value = null;

  Future<void> load({bool showLoading = true}) async {
    if (showLoading) {
      isLoading.value = true;
      errorMessage.value = null;
    }
    try {
      final rows = await supabase.from('movies').select().order('title');
      final loaded = rows.map(Movie.fromMap).toList()..sort(_compareMovies);
      movies.assignAll(loaded);
    } catch (exception) {
      debugPrint('FilmsController: $exception');
      if (showLoading) {
        errorMessage.value =
            'Gagal memuat daftar film. Periksa koneksi lalu coba lagi.';
      }
    } finally {
      if (showLoading) isLoading.value = false;
    }
  }

  /// Sedang Tayang dulu, lalu Segera Tayang, lalu Arsip; per kelompok A-Z.
  int _compareMovies(Movie first, Movie second) {
    final byStatus = _statusRank(first.status)
        .compareTo(_statusRank(second.status));
    return byStatus != 0 ? byStatus : first.title.compareTo(second.title);
  }

  int _statusRank(String status) => switch (status) {
    'now' => 0,
    'soon' => 1,
    _ => 2,
  };

  Future<void> deleteMovie(Movie movie) async {
    noticeMessage.value = null;
    try {
      await supabase.from('movies').delete().eq('id', movie.id);
      movies.removeWhere((existing) => existing.id == movie.id);
    } on PostgrestException catch (exception) {
      // 23503 = masih dipakai tabel lain (film punya jadwal).
      noticeMessage.value = exception.code == '23503'
          ? '"${movie.title}" sudah punya jadwal sehingga tidak bisa dihapus. '
                'Ubah statusnya menjadi Arsip.'
          : exception.message;
    } catch (exception) {
      debugPrint('FilmsController.delete: $exception');
      noticeMessage.value = 'Gagal menghapus film. Coba lagi.';
    }
  }
}
