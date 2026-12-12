import 'package:fretix/core/models/index.dart';
import 'package:fretix/core/showtime_queries.dart';
import 'package:fretix/core/utils/index.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

/// Ringkasan satu tipe studio untuk kartu "Tipe Studio".
class StudioTypeSummary {
  const StudioTypeSummary({
    required this.label,
    required this.isPremium,
    required this.description,
    required this.startingPrice,
  });

  final String label;
  final bool isPremium;
  final String description;
  final int startingPrice;
}

class MovieDetailController extends GetxController {
  MovieDetailController({required this.movie, required this.selectedDate});

  final Movie movie;
  final DateTime selectedDate;

  final RxBool isLoading = RxBool(true);
  final RxnString errorMessage = RxnString();
  final RxList<StudioTypeSummary> studioTypes = RxList<StudioTypeSummary>([]);
  final RxList<Showtime> daySchedule = RxList<Showtime>([]);
  final RxnInt startingPrice = RxnInt();
  final RxnInt selectedShowtimeId = RxnInt();
  final RxBool isSynopsisExpanded = RxBool(false);

  static const int _longSynopsisLength = 130;

  bool get isUpcoming => movie.status != 'now';
  bool get isToday => isSameDay(selectedDate, DateTime.now());
  bool get hasTrailer => (movie.trailerUrl ?? '').isNotEmpty;
  bool get hasLongSynopsis =>
      (movie.synopsis ?? '').length > _longSynopsisLength;

  String get releaseLabel =>
      movie.releaseDate == null ? 'Segera' : tanggalPendek(movie.releaseDate!);

  bool get canOrder {
    final hasStartingPrice = startingPrice.value != null;
    return !isUpcoming && hasStartingPrice;
  }

  String get orderButtonLabel {
    final isStillLoading = isLoading.value;
    final hasStartingPrice = startingPrice.value != null;

    if (isUpcoming) return 'Segera Tayang';
    final hasNoShowtimes = !isStillLoading && !hasStartingPrice;
    return hasNoShowtimes ? 'Belum Ada Jadwal' : 'Pesan Sekarang';
  }

  String get scheduleLocation {
    final showtimeId = selectedShowtimeId.value;
    return Uri(
      path: '/jadwal/${movie.id}',
      queryParameters: {
        'date': formatTanggalIso(selectedDate),
        if (showtimeId != null) 'showtime': '$showtimeId',
      },
    ).toString();
  }

  @override
  void onInit() {
    super.onInit();
    loadShowtimes();
  }

  void toggleSynopsis() => isSynopsisExpanded.value = !isSynopsisExpanded.value;

  /// Pilih atau batal pilih jam tayang.
  void selectShowtime(Showtime showtime) {
    selectedShowtimeId.value = selectedShowtimeId.value == showtime.id
        ? null
        : showtime.id;
  }

  Future<void> openTrailer() async {
    final trailerUrl = movie.trailerUrl;
    if (trailerUrl == null || trailerUrl.isEmpty) return;
    await launchUrl(
      Uri.parse(trailerUrl),
      mode: LaunchMode.externalApplication,
    );
  }

  Future<void> loadShowtimes() async {
    if (isUpcoming) {
      isLoading.value = false;
      return;
    }
    isLoading.value = true;
    errorMessage.value = null;
    try {
      final upcomingShowtimes = await fetchUpcomingShowtimes(movie.id);

      studioTypes.assignAll(_summarizeStudioTypes(upcomingShowtimes));
      startingPrice.value = upcomingShowtimes.isEmpty
          ? null
          : upcomingShowtimes
                .map((showtime) => showtime.price)
                .reduce((lowest, price) => price < lowest ? price : lowest);

      final dayShowtimes = upcomingShowtimes
          .where((showtime) => isSameDay(showtime.startsAt, selectedDate))
          .toList();
      daySchedule.assignAll(await attachSoldSeats(dayShowtimes));
    } catch (exception) {
      errorMessage.value = exception.toString();
    } finally {
      isLoading.value = false;
    }
  }

  List<StudioTypeSummary> _summarizeStudioTypes(List<Showtime> showtimes) {
    final studiosByType = <String, Map<int, Studio>>{};
    final lowestPriceByType = <String, int>{};

    for (final showtime in showtimes) {
      final studio = showtime.studio;
      studiosByType.putIfAbsent(studio.type, () => {})[studio.id] = studio;
      final currentLowest = lowestPriceByType[studio.type];
      if (currentLowest == null || showtime.price < currentLowest) {
        lowestPriceByType[studio.type] = showtime.price;
      }
    }

    final summaries = <StudioTypeSummary>[];
    for (final entry in studiosByType.entries) {
      final studios = entry.value.values.toList()
        ..sort((first, second) => first.id.compareTo(second.id));
      final isPremium = entry.key == 'premium';
      final seatLabel = isPremium ? 'kursi kasur' : 'kursi';
      final perStudioSuffix = studios.length > 1 ? ' per studio' : '';
      final studioNames = _joinStudioNames(
        studios.map((studio) => studio.name).toList(),
      );
      summaries.add(
        StudioTypeSummary(
          label: isPremium ? 'Premium Lounge' : 'Reguler',
          isPremium: isPremium,
          description:
              '$studioNames · ${studios.first.capacity} $seatLabel$perStudioSuffix',
          startingPrice: lowestPriceByType[entry.key]!,
        ),
      );
    }

    // Reguler dulu, baru Premium.
    summaries.sort(
      (first, second) =>
          first.isPremium == second.isPremium ? 0 : (first.isPremium ? 1 : -1),
    );
    return summaries;
  }

  /// ['Studio 1', 'Studio 2'] jadi 'Studio 1 & 2'
  String _joinStudioNames(List<String> names) {
    const prefix = 'Studio ';
    if (names.every((name) => name.startsWith(prefix))) {
      final numbers = names.map((name) => name.substring(prefix.length));
      return '$prefix${numbers.join(' & ')}';
    }
    return names.join(' & ');
  }
}
