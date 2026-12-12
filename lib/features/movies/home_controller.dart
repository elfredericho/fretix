import 'package:flutter/widgets.dart';
import 'package:fretix/core/models/index.dart';
import 'package:fretix/core/supabase_client.dart';
import 'package:fretix/core/utils/index.dart';
import 'package:get/get.dart';

class HomeController extends GetxController {
  final RxList<Movie> nowShowingMovies = RxList<Movie>([]);
  final RxList<Movie> comingSoonMovies = RxList<Movie>([]);
  final RxBool isLoading = RxBool(true);
  final RxnString errorMessage = RxnString();

  final List<DateTime> availableDates = () {
    final currentTime = DateTime.now();
    final today = DateTime(
      currentTime.year,
      currentTime.month,
      currentTime.day,
    );
    return List.generate(7, (i) => today.add(Duration(days: i)));
  }();

  final RxInt selectedDateIndex = RxInt(0);

  late final ScrollController scrollController = ScrollController();
  late final GlobalKey nowShowingKey = GlobalKey();
  late final GlobalKey comingSoonKey = GlobalKey();

  /// Permintaan scroll dari navbar yang menunggu data selesai dimuat.
  HomeSection? _pendingSection;

  String get selectedMonthLabel =>
      bulanTahun(availableDates[selectedDateIndex.value]);

  DateTime get selectedDate => availableDates[selectedDateIndex.value];

  Movie? get getHeroMovie {
    final featuredMovie = nowShowingMovies
        .where((movie) => movie.isFeatured)
        .firstOrNull;
    return featuredMovie ?? nowShowingMovies.firstOrNull;
  }

  @override
  void onInit() {
    super.onInit();
    _pendingSection = sectionScroll.consume();
    sectionScroll.addListener(_onSectionRequested);
    loadMovies();
  }

  @override
  void onClose() {
    sectionScroll.removeListener(_onSectionRequested);
    scrollController.dispose();
    super.onClose();
  }

  void selectDate(int index) => selectedDateIndex.value = index;

  Future<void> loadMovies() async {
    isLoading.value = true;
    errorMessage.value = null;
    try {
      final results = await Future.wait([
        supabase.from('movies').select().eq('status', 'now'),
        supabase.from('movies').select().eq('status', 'soon'),
      ]);
      nowShowingMovies.assignAll(results[0].map(Movie.fromMap));
      comingSoonMovies.assignAll(results[1].map(Movie.fromMap));
    } catch (exception) {
      errorMessage.value = exception.toString();
    } finally {
      isLoading.value = false;
      // Setelah frame berikutnya, section sudah ke-render.
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _scrollToPendingSection(),
      );
    }
  }

  void _onSectionRequested() {
    final requestedSection = sectionScroll.consume();
    if (requestedSection != null) _scrollToSection(requestedSection);
  }

  void _scrollToPendingSection() {
    final pendingSection = _pendingSection;
    if (pendingSection == null || isClosed) return;
    _pendingSection = null;
    _scrollToSection(pendingSection);
  }

  void _scrollToSection(HomeSection section) {
    if (section == HomeSection.top) {
      if (scrollController.hasClients) {
        scrollController.animateTo(
          0,
          duration: const Duration(milliseconds: 450),
          curve: Curves.easeOutCubic,
        );
      }
      return;
    }

    final sectionKey = section == HomeSection.nowShowing
        ? nowShowingKey
        : comingSoonKey;
    final sectionContext = sectionKey.currentContext;
    if (sectionContext == null) {
      _pendingSection = section;
      return;
    }
    Scrollable.ensureVisible(
      sectionContext,
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeOutCubic,
    );
  }
}
