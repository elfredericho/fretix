import 'package:forui/forui.dart';
import 'package:fretix/core/components/index.dart';
import 'package:fretix/core/models/index.dart';
import 'package:fretix/core/theme/index.dart';
import 'package:fretix/core/utils/index.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'schedule_controller.dart';

class SchedulePage extends StatelessWidget {
  const SchedulePage({
    super.key,
    required this.movieId,
    this.initialDate,
    this.initialShowtimeId,
  });

  final int movieId;
  final DateTime? initialDate;
  final int? initialShowtimeId;

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ScheduleController>(
      init: ScheduleController(
        movieId: movieId,
        initialDate: initialDate,
        initialShowtimeId: initialShowtimeId,
      ),
      tag: 'schedule_$movieId',
      builder: (controller) => Obx(() {
        final errorMessage = controller.errorMessage.value;
        final isLoading = controller.isLoading.value;
        final movie = controller.movie.value;

        if (errorMessage != null) {
          return _ErrorState(message: errorMessage, onRetry: controller.load);
        }
        if (isLoading || movie == null) {
          return const Center(child: FCircularProgress());
        }
        return Breakpoints.isTwoColumn(context)
            ? _TwoColumnLayout(controller: controller, movie: movie)
            : _SingleColumnLayout(controller: controller, movie: movie);
      }),
    );
  }
}

// ── Tata letak ───────────────────────────────────────────────────────

class _SingleColumnLayout extends StatelessWidget {
  const _SingleColumnLayout({required this.controller, required this.movie});

  final ScheduleController controller;
  final Movie movie;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        PageTitleBar(title: 'Pilih Jadwal', onBack: () => context.go('/')),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _MovieSummaryCompact(movie: movie),
                const SizedBox(height: 20),
                _DateSection(controller: controller),
                const SizedBox(height: 12),
                const _Legend(isBoxed: true),
                const SizedBox(height: 12),
                _StudioSections(controller: controller),
              ],
            ),
          ),
        ),
        _BottomBar(controller: controller),
      ],
    );
  }
}

class _TwoColumnLayout extends StatelessWidget {
  const _TwoColumnLayout({required this.controller, required this.movie});

  final ScheduleController controller;
  final Movie movie;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fTypography = context.fTypography;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1100),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(32, 24, 32, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GestureDetector(
                onTap: () =>
                    navigateWithLeaveGuard(context, () => context.go('/')),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      FLucideIcons.arrowLeft,
                      size: 16,
                      color: fColors.mutedForeground,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Kembali',
                      style: fTypography.body.xs2.copyWith(
                        color: fColors.mutedForeground,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 4),
              Text('Pilih Jadwal', style: fTypography.display.lg),
              const SizedBox(height: 20),
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 300,
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.only(bottom: 24),
                        child: _SummaryAside(
                          controller: controller,
                          movie: movie,
                        ),
                      ),
                    ),
                    const SizedBox(width: 24),
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.only(bottom: 24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _DateSection(controller: controller),
                            const SizedBox(height: 16),
                            const _Legend(isBoxed: false),
                            const SizedBox(height: 16),
                            _StudioSections(controller: controller),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Ringkasan film ───────────────────────────────────────────────────

/// Ringkasan film untuk layar sempit: poster kecil, judul, genre dan durasi.
class _MovieSummaryCompact extends StatelessWidget {
  const _MovieSummaryCompact({required this.movie});

  final Movie movie;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fTypography = context.fTypography;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: fColors.secondary,
        border: Border.all(color: fColors.border),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 64,
            height: 96,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  PosterArt(movie),
                  Positioned(top: 4, left: 4, child: AgeBadge(movie.ageRating)),
                ],
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  movie.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: fTypography.display.lg.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${movie.genre} · ${formatDurasi(movie.durationMin)}',
                  style: fTypography.body.xs2.copyWith(
                    color: fColors.mutedForeground,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Kartu kiri di layar lebar: poster besar, jadwal terpilih, tombol lanjut.
class _SummaryAside extends StatelessWidget {
  const _SummaryAside({required this.controller, required this.movie});

  final ScheduleController controller;
  final Movie movie;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fTypography = context.fTypography;
    const whiteColor = Color(0xFFFFFFFF);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: fColors.secondary,
        border: Border.all(color: fColors.border),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AspectRatio(
            aspectRatio: 2 / 3,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  PosterArt(movie),
                  const Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.bottomCenter,
                          end: Alignment.center,
                          colors: [Color(0xCC000000), Color(0x00000000)],
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 12,
                    left: 12,
                    child: AgeBadge(movie.ageRating),
                  ),
                  Positioned(
                    left: 16,
                    right: 16,
                    bottom: 16,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          movie.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: fTypography.display.lg.copyWith(
                            fontWeight: FontWeight.w700,
                            color: whiteColor,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${movie.genre} · ${formatDurasi(movie.durationMin)}',
                          style: fTypography.body.xs2.copyWith(
                            color: const Color(0xCCFFFFFF),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Container(height: 1, color: fColors.border),
          const SizedBox(height: 16),
          _SelectionSummary(controller: controller, isCompact: false),
          const SizedBox(height: 16),
          _ContinueButton(
            controller: controller,
            height: 44,
            isFullWidth: true,
          ),
        ],
      ),
    );
  }
}

/// Jadwal yang dipilih + harga. Compact = versi bar bawah di layar sempit.
class _SelectionSummary extends StatelessWidget {
  const _SelectionSummary({required this.controller, required this.isCompact});

  final ScheduleController controller;
  final bool isCompact;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fTypography = context.fTypography;

    return Obx(() {
      final showtime = controller.selectedShowtime;
      final summary = controller.selectionSummary;
      final hasSelection = showtime != null;

      final priceStyle =
          (isCompact ? fTypography.display.lg : fTypography.display.sm)
              .copyWith(fontWeight: FontWeight.w700);
      final priceWidget = Text.rich(
        TextSpan(
          text: hasSelection ? formatRupiah(showtime.price) : '-',
          style: priceStyle,
          children: [
            if (hasSelection)
              TextSpan(
                text: ' / tiket',
                style: fTypography.body.xs2.copyWith(
                  fontWeight: FontWeight.w400,
                  color: fColors.mutedForeground,
                ),
              ),
          ],
        ),
      );

      if (isCompact) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Icon(FLucideIcons.clock4, size: 14, color: fColors.primary),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    summary ?? 'Pilih jam tayang dulu',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: fTypography.body.xs2.copyWith(
                      color: fColors.mutedForeground,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 2),
            priceWidget,
          ],
        );
      }

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'JADWAL DIPILIH',
            style: fTypography.body.xs2.copyWith(
              fontSize: 11,
              letterSpacing: 0.5,
              color: fColors.mutedForeground,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            summary ?? 'Belum ada jam dipilih',
            style: fTypography.body.xs.copyWith(
              fontWeight: FontWeight.w600,
              color: hasSelection
                  ? fColors.foreground
                  : fColors.mutedForeground,
            ),
          ),
          const SizedBox(height: 4),
          priceWidget,
        ],
      );
    });
  }
}

class _ContinueButton extends StatelessWidget {
  const _ContinueButton({
    required this.controller,
    required this.height,
    this.isFullWidth = false,
    this.showArrow = false,
  });

  final ScheduleController controller;
  final double height;
  final bool isFullWidth;
  final bool showArrow;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fTypography = context.fTypography;

    return Obx(() {
      final showtime = controller.selectedShowtime;
      final isEnabled = showtime != null;
      final contentColor = isEnabled
          ? fColors.primaryForeground
          : fColors.mutedForeground;

      return SizedBox(
        height: height,
        width: isFullWidth ? double.infinity : null,
        child: Material(
          color: isEnabled ? fColors.primary : fColors.muted,
          borderRadius: BorderRadius.circular(isFullWidth ? 12 : 14),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: showtime == null
                ? null
                : () => context.go('/kursi/${showtime.id}'),
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Pilih Kursi',
                      style: fTypography.display.sm.copyWith(
                        color: contentColor,
                      ),
                    ),
                    if (showArrow) ...[
                      const SizedBox(width: 8),
                      Icon(
                        FLucideIcons.arrowRight,
                        size: 18,
                        color: contentColor,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    });
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({required this.controller});

  final ScheduleController controller;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: fColors.background,
        border: Border(top: BorderSide(color: fColors.border)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0F0F172A),
            blurRadius: 20,
            offset: Offset(0, -8),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              child: _SelectionSummary(controller: controller, isCompact: true),
            ),
            const SizedBox(width: 12),
            _ContinueButton(
              controller: controller,
              height: 48,
              showArrow: true,
            ),
          ],
        ),
      ),
    );
  }
}

// ── Tanggal dan legenda ──────────────────────────────────────────────

class _DateSection extends StatelessWidget {
  const _DateSection({required this.controller});

  final ScheduleController controller;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fTypography = context.fTypography;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Icon(FLucideIcons.calendar, size: 18, color: fColors.primary),
            const SizedBox(width: 6),
            Text('Pilih Tanggal', style: fTypography.display.sm),
            const Spacer(),
            Obx(
              () => Text(
                bulanTahun(controller.selectedDate),
                style: fTypography.body.xs2.copyWith(
                  fontSize: 11,
                  color: fColors.mutedForeground,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Obx(
          () => DateStrip(
            dates: controller.availableDates,
            selectedIndex: controller.selectedDateIndex.value,
            onDateSelected: controller.selectDate,
          ),
        ),
      ],
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend({required this.isBoxed});

  final bool isBoxed;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fCustomColors = context.fCustomColors;

    final entries = [
      _LegendItem(
        label: 'Tersedia',
        color: fColors.background,
        borderColor: fColors.border,
      ),
      _LegendItem(label: 'Sisa Sedikit', color: fCustomColors.warning),
      _LegendItem(
        label: 'Habis Terjual',
        color: fCustomColors.seatSold,
        borderColor: fColors.border,
      ),
    ];

    if (!isBoxed) {
      return Wrap(spacing: 16, runSpacing: 8, children: entries);
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      decoration: BoxDecoration(
        color: fColors.secondary,
        border: Border.all(color: fColors.border),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: entries,
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  const _LegendItem({
    required this.label,
    required this.color,
    this.borderColor,
  });

  final String label;
  final Color color;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fTypography = context.fTypography;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            border: borderColor == null
                ? null
                : Border.all(color: borderColor!),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: fTypography.body.xs2.copyWith(
            fontSize: 11,
            color: fColors.mutedForeground,
          ),
        ),
      ],
    );
  }
}

// ── Jadwal per studio ────────────────────────────────────────────────

class _StudioSections extends StatelessWidget {
  const _StudioSections({required this.controller});

  final ScheduleController controller;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final schedules = controller.studioSchedules;
      final selectedShowtimeId = controller.selectedShowtimeId.value;

      if (schedules.isEmpty) return const _EmptySchedule();
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var index = 0; index < schedules.length; index++) ...[
            if (index > 0) const SizedBox(height: 12),
            _StudioCard(
              schedule: schedules[index],
              selectedShowtimeId: selectedShowtimeId,
              onShowtimeTap: controller.selectShowtime,
            ),
          ],
        ],
      );
    });
  }
}

class _StudioCard extends StatelessWidget {
  const _StudioCard({
    required this.schedule,
    required this.selectedShowtimeId,
    required this.onShowtimeTap,
  });

  final StudioSchedule schedule;
  final int? selectedShowtimeId;
  final ValueChanged<Showtime> onShowtimeTap;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fCustomColors = context.fCustomColors;
    final fTypography = context.fTypography;

    final studio = schedule.studio;
    final typeLabel = studio.isPremium ? 'Premium Lounge' : 'Reguler';
    final seatLabel = studio.isPremium ? 'kursi kasur' : 'kursi';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: fColors.secondary,
        border: Border.all(color: fColors.border),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          '${studio.name} · $typeLabel',
                          style: fTypography.display.sm.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        if (studio.isPremium)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: fColors.primary,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.star_rounded,
                                  size: 12,
                                  color: fCustomColors.accent,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  'Premium',
                                  style: fTypography.body.xs2.copyWith(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                    color: fColors.primaryForeground,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                    if (studio.isPremium) ...[
                      const SizedBox(height: 2),
                      Text(
                        'Kursi kasur, bisa rebahan',
                        style: fTypography.body.xs2.copyWith(
                          color: fColors.mutedForeground,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '${studio.capacity} $seatLabel',
                style: fTypography.body.xs2.copyWith(
                  fontSize: 11,
                  color: fColors.mutedForeground,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          LayoutBuilder(
            builder: (context, constraints) {
              const spacing = 10.0;
              final columnCount = constraints.maxWidth >= 440 ? 4 : 2;
              final cardWidth =
                  ((constraints.maxWidth - spacing * (columnCount - 1)) /
                          columnCount)
                      .floorToDouble();
              return Wrap(
                spacing: spacing,
                runSpacing: spacing,
                children: [
                  for (final showtime in schedule.showtimes)
                    SizedBox(
                      width: cardWidth,
                      child: ShowtimeCard(
                        showtime: showtime,
                        isSelected: showtime.id == selectedShowtimeId,
                        onTap: () => onShowtimeTap(showtime),
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _EmptySchedule extends StatelessWidget {
  const _EmptySchedule();

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fTypography = context.fTypography;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: fColors.secondary,
        border: Border.all(color: fColors.border),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(
            'Tidak ada jadwal tersisa untuk tanggal ini.',
            textAlign: TextAlign.center,
            style: fTypography.body.xs.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 4),
          Text(
            'Coba pilih tanggal lain.',
            style: fTypography.body.xs2.copyWith(
              color: fColors.mutedForeground,
            ),
          ),
        ],
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fTypography = context.fTypography;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              message,
              textAlign: TextAlign.center,
              style: fTypography.body.xs.copyWith(
                color: fColors.mutedForeground,
              ),
            ),
            const SizedBox(height: 12),
            GestureDetector(
              onTap: onRetry,
              child: Text(
                'Coba lagi',
                style: fTypography.body.xs.copyWith(
                  fontWeight: FontWeight.w600,
                  color: fColors.primary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
