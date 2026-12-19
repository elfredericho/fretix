import 'package:forui/forui.dart';
import 'package:fretix/core/models/index.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import 'package:fretix/core/components/index.dart';
import 'package:fretix/core/theme/index.dart';
import 'package:fretix/core/utils/index.dart';

import 'home_controller.dart';
import 'movie_detail_sheet.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final isMobile = Breakpoints.isMobile(context);
    final horizontalPadding = isMobile ? 16.0 : 32.0;

    return GetBuilder<HomeController>(
      init: HomeController(),
      builder: (controller) => Obx(() {
        if (controller.errorMessage.value != null) {
          return Center(child: Text('Error: ${controller.errorMessage.value}'));
        }
        if (controller.isLoading.value) {
          return const Center(child: FCircularProgress());
        }

        final nowShowingMovies = controller.nowShowingMovies;
        final comingSoonMovies = controller.comingSoonMovies;

        void openDetail(Movie movie) => showMovieDetail(
          context,
          movie: movie,
          date: controller.selectedDate,
        );

        return SingleChildScrollView(
          controller: controller.scrollController,
          padding: EdgeInsets.symmetric(
            horizontal: horizontalPadding,
            vertical: 16,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1200),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Obx(() {
                    final heroMovies = controller.heroMovies;
                    if (heroMovies.isEmpty) return const SizedBox.shrink();

                    return HeroCarousel(
                      movies: heroMovies,
                      activeIndex:
                          controller.heroIndex.value % heroMovies.length,
                      onIndexChanged: controller.goToHero,
                      onMovieTap: openDetail,
                    );
                  }),
                  const SizedBox(height: 24),
                  _SectionHeader(
                    title: 'Pilih Tanggal',
                    trailingText: controller.selectedMonthLabel,
                  ),
                  const SizedBox(height: 10),
                  DateStrip(
                    dates: controller.availableDates,
                    selectedIndex: controller.selectedDateIndex.value,
                    onDateSelected: controller.selectDate,
                  ),
                  const SizedBox(height: 28),
                  Column(
                    key: controller.nowShowingKey,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _SectionHeader(
                        title: 'Sedang Tayang',
                        countLabel: '${nowShowingMovies.length} Film',
                      ),
                      const SizedBox(height: 14),
                      if (nowShowingMovies.isEmpty)
                        const Text('Belum ada film yang tayang.')
                      else
                        MovieGrid(
                          movies: nowShowingMovies.toList(),
                          onMovieTap: openDetail,
                        ),
                    ],
                  ),
                  const SizedBox(height: 28),
                  Column(
                    key: controller.comingSoonKey,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const _SectionHeader(title: 'Segera Tayang'),
                      const SizedBox(height: 14),
                      if (comingSoonMovies.isEmpty)
                        const Text('Belum ada film yang akan tayang.')
                      else if (isMobile)
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              for (final movie in comingSoonMovies)
                                Padding(
                                  padding: const EdgeInsets.only(right: 14),
                                  child: SizedBox(
                                    width: 144,
                                    // daftar horizontal "Segera Tayang" di mobile
                                    child: MovieCard(
                                      movie: movie,
                                      upcoming: true,
                                      onTap: () => openDetail(movie),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        )
                      else
                        MovieGrid(
                          movies: comingSoonMovies.toList(),
                          upcoming: true,
                          onMovieTap: openDetail,
                        ),
                    ],
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        );
      }),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    this.countLabel,
    this.trailingText,
  });

  final String title;
  final String? countLabel;
  final String? trailingText;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fTypography = context.fTypography;
    return Row(
      children: [
        Text(title, style: fTypography.display.lg),
        if (countLabel != null) ...[
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: fColors.secondary,
              border: Border.all(color: fColors.border),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              countLabel!,
              style: fTypography.body.xs2.copyWith(fontSize: 11),
            ),
          ),
        ],
        const Spacer(),
        if (trailingText != null)
          Text(
            trailingText!,
            style: fTypography.body.xs2.copyWith(
              color: fColors.mutedForeground,
            ),
          ),
      ],
    );
  }
}
