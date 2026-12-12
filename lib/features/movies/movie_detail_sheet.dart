import 'package:forui/forui.dart';
import 'package:fretix/core/components/index.dart';
import 'package:fretix/core/models/index.dart';
import 'package:fretix/core/theme/index.dart';
import 'package:fretix/core/utils/index.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'movie_detail_controller.dart';

/// Buka detail film: bottom sheet di mobile, dialog di tablet/desktop.
Future<void> showMovieDetail(
  BuildContext context, {
  required Movie movie,
  required DateTime date,
}) {
  const scrimColor = Color(0x990F172A);

  if (Breakpoints.isMobile(context)) {
    return showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: const Color(0x00000000),
      barrierColor: scrimColor,
      builder: (_) =>
          MovieDetailView(movie: movie, date: date, isDialog: false),
    );
  }
  return showDialog<void>(
    context: context,
    useRootNavigator: true,
    barrierColor: scrimColor,
    builder: (_) => MovieDetailView(movie: movie, date: date, isDialog: true),
  );
}

void _closeDetail(BuildContext context) =>
    Navigator.of(context, rootNavigator: true).pop();

void _openSchedule(BuildContext context, MovieDetailController controller) {
  final router = GoRouter.of(context);
  _closeDetail(context);
  router.go(controller.scheduleLocation);
}

class MovieDetailView extends StatelessWidget {
  const MovieDetailView({
    super.key,
    required this.movie,
    required this.date,
    required this.isDialog,
  });

  final Movie movie;
  final DateTime date;
  final bool isDialog;

  @override
  Widget build(BuildContext context) {
    return GetBuilder<MovieDetailController>(
      init: MovieDetailController(movie: movie, selectedDate: date),
      tag: 'movie_detail_${movie.id}',
      builder: (controller) => isDialog
          ? _DialogLayout(controller: controller)
          : _SheetLayout(controller: controller),
    );
  }
}

// ── Layout ───────────────────────────────────────────────────────────

class _SheetLayout extends StatelessWidget {
  const _SheetLayout({required this.controller});

  final MovieDetailController controller;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final sheetHeight = MediaQuery.sizeOf(context).height * 0.85;

    return Container(
      height: sheetHeight,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: fColors.background,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const SizedBox(width: 32),
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: fColors.border,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
                const _CloseButton(),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
            child: _MovieIdentity(movie: controller.movie, isDialog: false),
          ),
          Container(height: 1, color: fColors.border),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: _DetailSections(controller: controller, isDialog: false),
            ),
          ),
          _DetailFooter(controller: controller, isDialog: false),
        ],
      ),
    );
  }
}

class _DialogLayout extends StatelessWidget {
  const _DialogLayout({required this.controller});

  final MovieDetailController controller;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;

    return Dialog(
      backgroundColor: fColors.background,
      insetPadding: const EdgeInsets.all(16),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 640),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(24, 20, 24, 4),
              child: Align(
                alignment: Alignment.centerRight,
                child: _CloseButton(),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 4, 24, 16),
              child: _MovieIdentity(movie: controller.movie, isDialog: true),
            ),
            Container(height: 1, color: fColors.border),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 20),
                child: _DetailSections(controller: controller, isDialog: true),
              ),
            ),
            _DetailFooter(controller: controller, isDialog: true),
          ],
        ),
      ),
    );
  }
}

class _CloseButton extends StatelessWidget {
  const _CloseButton();

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    return Semantics(
      label: 'Tutup',
      button: true,
      child: Material(
        color: fColors.secondary,
        shape: const CircleBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => _closeDetail(context),
          child: SizedBox(
            width: 32,
            height: 32,
            child: Icon(FLucideIcons.x, size: 18, color: fColors.foreground),
          ),
        ),
      ),
    );
  }
}

// ── Isi ──────────────────────────────────────────────────────────────

class _DetailSections extends StatelessWidget {
  const _DetailSections({required this.controller, required this.isDialog});

  final MovieDetailController controller;
  final bool isDialog;

  @override
  Widget build(BuildContext context) {
    final showShowtimes = !controller.isUpcoming;

    final sections = <Widget>[
      if (controller.hasTrailer) _TrailerButton(onTap: controller.openTrailer),
      if (showShowtimes) _StudioTypesSection(controller: controller),
      _SynopsisSection(controller: controller),
      // Jadwal cepat hanya ada di bottom sheet (sesuai desain).
      if (showShowtimes && !isDialog) _ScheduleSection(controller: controller),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var index = 0; index < sections.length; index++) ...[
          if (index > 0) const SizedBox(height: 20),
          sections[index],
        ],
      ],
    );
  }
}

class _MovieIdentity extends StatelessWidget {
  const _MovieIdentity({required this.movie, required this.isDialog});

  final Movie movie;
  final bool isDialog;

  @override
  Widget build(BuildContext context) {
    final fCustomColors = context.fCustomColors;
    final fColors = context.fColors;
    final fTypography = context.fTypography;
    final posterWidth = isDialog ? 120.0 : 96.0;
    final posterHeight = isDialog ? 180.0 : 144.0;
    final director = movie.director;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: posterWidth,
          height: posterHeight,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Stack(
              fit: StackFit.expand,
              children: [
                PosterArt(movie),
                Positioned(top: 8, left: 8, child: AgeBadge(movie.ageRating)),
              ],
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: posterHeight),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  movie.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: isDialog
                      ? fTypography.display.lg
                      : fTypography.display.sm,
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    if (movie.score != null)
                      _InfoChip(
                        icon: Icons.star_rounded,
                        iconColor: fCustomColors.accent,
                        label: movie.score!.toStringAsFixed(1),
                        isBold: true,
                      ),
                    _InfoChip(label: movie.genre),
                    _InfoChip(
                      icon: FLucideIcons.clock4,
                      iconColor: fColors.mutedForeground,
                      label: formatDurasi(movie.durationMin),
                    ),
                  ],
                ),
                if (director != null && director.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  _LabeledValue(label: 'Sutradara', value: director),
                ],
                if (movie.castMembers.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  _LabeledValue(
                    label: 'Pemeran',
                    value: movie.castMembers.join(', '),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({
    required this.label,
    this.icon,
    this.iconColor,
    this.isBold = false,
  });

  final String label;
  final IconData? icon;
  final Color? iconColor;
  final bool isBold;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fTypography = context.fTypography;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: fColors.secondary,
        border: Border.all(color: fColors.border),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: iconColor),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: fTypography.body.xs2.copyWith(
              fontWeight: isBold ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _LabeledValue extends StatelessWidget {
  const _LabeledValue({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fTypography = context.fTypography;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: fTypography.body.xs2.copyWith(
            fontSize: 11,
            color: fColors.mutedForeground,
          ),
        ),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: fTypography.body.xs2,
        ),
      ],
    );
  }
}

class _TrailerButton extends StatelessWidget {
  const _TrailerButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fTypography = context.fTypography;

    return Material(
      color: fColors.background,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: fColors.border),
      ),
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          height: 44,
          width: double.infinity,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(FLucideIcons.circlePlay, size: 18, color: fColors.primary),
              const SizedBox(width: 8),
              Text(
                'Tonton Trailer',
                style: fTypography.body.xs.copyWith(
                  fontWeight: FontWeight.w600,
                  color: fColors.primary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Tipe studio ──────────────────────────────────────────────────────

class _StudioTypesSection extends StatelessWidget {
  const _StudioTypesSection({required this.controller});

  final MovieDetailController controller;

  static const double _cardSpacing = 12;
  static const double _maxCardWidth = 260;

  @override
  Widget build(BuildContext context) {
    final fTypography = context.fTypography;

    return _AsyncSection(
      controller: controller,
      builder: () {
        final summaries = controller.studioTypes.toList();
        if (summaries.isEmpty) return const SizedBox.shrink();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Tipe Studio', style: fTypography.display.sm),
            const SizedBox(height: 10),
            LayoutBuilder(
              builder: (context, constraints) {
                // Maksimal setengah lebar yang tersedia, dan nggak pernah
                // melebihi _maxCardWidth (jadi di desktop nggak melebar).
                final cardWidth = ((constraints.maxWidth - _cardSpacing) / 2)
                    .floorToDouble()
                    .clamp(0.0, _maxCardWidth)
                    .toDouble();
                return IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (
                        var index = 0;
                        index < summaries.length;
                        index++
                      ) ...[
                        if (index > 0) const SizedBox(width: _cardSpacing),
                        SizedBox(
                          width: cardWidth,
                          child: _StudioTypeCard(summary: summaries[index]),
                        ),
                      ],
                    ],
                  ),
                );
              },
            ),
          ],
        );
      },
    );
  }
}

class _StudioTypeCard extends StatelessWidget {
  const _StudioTypeCard({required this.summary});

  final StudioTypeSummary summary;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fCustomColors = context.fCustomColors;
    final fTypography = context.fTypography;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: fColors.secondary,
        border: Border.all(color: fColors.border),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Flexible(
                child: Text(
                  summary.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: fTypography.body.xs.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              if (summary.isPremium) ...[
                const SizedBox(width: 4),
                Icon(Icons.star_rounded, size: 16, color: fCustomColors.accent),
              ],
            ],
          ),
          const SizedBox(height: 4),
          Text(
            summary.description,
            style: fTypography.body.xs2.copyWith(
              fontSize: 11,
              color: fColors.mutedForeground,
            ),
          ),
          const Spacer(),
          const SizedBox(height: 8),
          Text(
            formatRupiah(summary.startingPrice),
            style: fTypography.display.sm,
          ),
        ],
      ),
    );
  }
}

// ── Sinopsis ─────────────────────────────────────────────────────────

class _SynopsisSection extends StatelessWidget {
  const _SynopsisSection({required this.controller});

  final MovieDetailController controller;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fTypography = context.fTypography;
    final synopsis = controller.movie.synopsis;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Sinopsis', style: fTypography.display.sm),
        const SizedBox(height: 6),
        if (synopsis == null || synopsis.isEmpty)
          Text(
            'Sinopsis belum tersedia.',
            style: fTypography.body.xs.copyWith(
              fontSize: 13,
              color: fColors.mutedForeground,
            ),
          )
        else
          Obx(() {
            final isExpanded = controller.isSynopsisExpanded.value;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  synopsis,
                  maxLines: isExpanded ? null : 3,
                  overflow: isExpanded ? null : TextOverflow.ellipsis,
                  style: fTypography.body.xs.copyWith(
                    fontSize: 13,
                    height: 1.5,
                    color: fColors.mutedForeground,
                  ),
                ),
                if (controller.hasLongSynopsis)
                  GestureDetector(
                    onTap: controller.toggleSynopsis,
                    child: Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        isExpanded ? 'Sembunyikan' : 'Selengkapnya',
                        style: fTypography.body.xs2.copyWith(
                          fontWeight: FontWeight.w600,
                          color: fColors.primary,
                        ),
                      ),
                    ),
                  ),
              ],
            );
          }),
      ],
    );
  }
}

// ── Jadwal ───────────────────────────────────────────────────────────

class _ScheduleSection extends StatelessWidget {
  const _ScheduleSection({required this.controller});

  final MovieDetailController controller;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fTypography = context.fTypography;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              controller.isToday ? 'Jadwal Hari Ini' : 'Jadwal',
              style: fTypography.display.sm,
            ),
            const Spacer(),
            Text(
              tanggalSingkat(controller.selectedDate),
              style: fTypography.body.xs2.copyWith(
                fontSize: 11,
                color: fColors.mutedForeground,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        _AsyncSection(
          controller: controller,
          showStatus: false,
          builder: () {
            // Baca nilai Rx di sini (bukan di dalam LayoutBuilder),
            // supaya Obx ikut memperbarui tampilan.
            final schedule = controller.daySchedule.toList();
            final selectedShowtimeId = controller.selectedShowtimeId.value;

            if (schedule.isEmpty) {
              return Text(
                'Tidak ada jadwal tersisa untuk tanggal ini.',
                style: fTypography.body.xs.copyWith(
                  fontSize: 13,
                  color: fColors.mutedForeground,
                ),
              );
            }
            return LayoutBuilder(
              builder: (context, constraints) {
                const spacing = 8.0;
                const columnCount = 4;
                final chipWidth =
                    ((constraints.maxWidth - spacing * (columnCount - 1)) /
                            columnCount)
                        .floorToDouble();
                return Wrap(
                  spacing: spacing,
                  runSpacing: spacing,
                  children: [
                    for (final showtime in schedule)
                      SizedBox(
                        width: chipWidth,
                        child: ShowtimeChip(
                          showtime: showtime,
                          isSelected: showtime.id == selectedShowtimeId,
                          onTap: () => controller.selectShowtime(showtime),
                        ),
                      ),
                  ],
                );
              },
            );
          },
        ),
      ],
    );
  }
}

/// Menampilkan loading / error untuk bagian yang bergantung pada data jadwal.
class _AsyncSection extends StatelessWidget {
  const _AsyncSection({
    required this.controller,
    required this.builder,
    this.showStatus = true,
  });

  final MovieDetailController controller;
  final Widget Function() builder;

  /// false = loading dan error tidak digambar di bagian ini.
  final bool showStatus;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final isLoading = controller.isLoading.value;
      final errorMessage = controller.errorMessage.value;

      if (isLoading) {
        return showStatus
            ? const Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: Center(child: FCircularProgress()),
              )
            : const SizedBox.shrink();
      }
      if (errorMessage != null) {
        return showStatus
            ? _SectionError(onRetry: controller.loadShowtimes)
            : const SizedBox.shrink();
      }
      return builder();
    });
  }
}

class _SectionError extends StatelessWidget {
  const _SectionError({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fTypography = context.fTypography;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Gagal memuat jadwal.',
          style: fTypography.body.xs.copyWith(color: fColors.mutedForeground),
        ),
        const SizedBox(height: 4),
        GestureDetector(
          onTap: onRetry,
          child: Text(
            'Coba lagi',
            style: fTypography.body.xs2.copyWith(
              fontWeight: FontWeight.w600,
              color: fColors.primary,
            ),
          ),
        ),
      ],
    );
  }
}

// ── Footer ───────────────────────────────────────────────────────────

class _DetailFooter extends StatelessWidget {
  const _DetailFooter({required this.controller, required this.isDialog});

  final MovieDetailController controller;
  final bool isDialog;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isDialog ? 24 : 16,
        vertical: 12,
      ),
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
            _FooterPrice(controller: controller),
            const SizedBox(width: 16),
            Expanded(
              child: Align(
                alignment: Alignment.centerRight,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 200),
                  child: SizedBox(
                    height: 48,
                    width: double.infinity,
                    child: Obx(
                      () => _PrimaryButton(
                        label: controller.orderButtonLabel,
                        onTap: controller.canOrder
                            ? () => _openSchedule(context, controller)
                            : null,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FooterPrice extends StatelessWidget {
  const _FooterPrice({required this.controller});

  final MovieDetailController controller;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fTypography = context.fTypography;

    final priceStyle = fTypography.display.lg.copyWith(
      fontWeight: FontWeight.w700,
      color: fColors.primary,
    );

    return Obx(() {
      final price = controller.startingPrice.value;
      final isUpcoming = controller.isUpcoming;

      final Widget valueWidget;
      if (isUpcoming) {
        valueWidget = Text(controller.releaseLabel, style: priceStyle);
      } else if (price == null) {
        valueWidget = Text('-', style: priceStyle);
      } else {
        valueWidget = Text.rich(
          TextSpan(
            text: formatRupiah(price),
            style: priceStyle,
            children: [
              TextSpan(
                text: ' / kursi',
                style: fTypography.body.xs2.copyWith(
                  fontSize: 11,
                  fontWeight: FontWeight.w400,
                  color: fColors.mutedForeground,
                ),
              ),
            ],
          ),
        );
      }

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            isUpcoming ? 'Rilis' : 'Mulai dari',
            style: fTypography.body.xs2.copyWith(
              fontSize: 11,
              color: fColors.mutedForeground,
            ),
          ),
          valueWidget,
        ],
      );
    });
  }
}

class _PrimaryButton extends StatelessWidget {
  const _PrimaryButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fTypography = context.fTypography;
    final isEnabled = onTap != null;

    return Material(
      color: isEnabled ? fColors.primary : fColors.muted,
      borderRadius: BorderRadius.circular(14),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Center(
          child: Text(
            label,
            style: fTypography.display.sm.copyWith(
              color: isEnabled
                  ? fColors.primaryForeground
                  : fColors.mutedForeground,
            ),
          ),
        ),
      ),
    );
  }
}
