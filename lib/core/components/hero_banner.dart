import 'package:forui/forui.dart';
import 'package:fretix/core/models/index.dart';
import 'package:fretix/core/theme/index.dart';
import 'package:fretix/core/utils/index.dart';
import 'package:material_ui/material_ui.dart';

import 'badges.dart';

/// Banner film unggulan di bagian atas Beranda.
class HeroBanner extends StatelessWidget {
  const HeroBanner({super.key, required this.movie, this.onTap});

  final Movie movie;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fTypography = context.fTypography;
    final isWide = !Breakpoints.isMobile(context);
    const whiteColor = Color(0xFFFFFFFF);

    return ClipRRect(
      borderRadius: BorderRadius.circular(isWide ? 20 : 16),
      child: Container(
        height: isWide ? 380 : 320,
        padding: EdgeInsets.all(isWide ? 40 : 20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.bottomLeft,
            end: Alignment.topRight,
            colors: [
              const Color(0xFF020B2D),
              fColors.primary,
              const Color(0xFF0B2D82),
            ],
          ),
        ),
        child: Stack(
          children: [
            Positioned(
              top: 0,
              left: 0,
              child: Row(
                children: [
                  AgeBadge(movie.ageRating),
                  const SizedBox(width: 8),
                  const _NowShowingPill(),
                ],
              ),
            ),
            Align(
              alignment: Alignment.bottomLeft,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      movie.title,
                      style:
                          (isWide
                                  ? fTypography.display.xl2
                                  : fTypography.display.lg)
                              .copyWith(
                                fontSize: isWide ? 32 : 22,
                                fontWeight: FontWeight.w700,
                                color: whiteColor,
                              ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${movie.genre}  ·  ${formatDurasi(movie.durationMin)}',
                      style: fTypography.body.xs.copyWith(
                        color: const Color(0xE6FFFFFF),
                      ),
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      width: isWide ? null : double.infinity,
                      height: 44,
                      child: _ScheduleButton(onTap: onTap),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Pil "Tayang Hari Ini" dengan titik hijau.
class _NowShowingPill extends StatelessWidget {
  const _NowShowingPill();

  @override
  Widget build(BuildContext context) {
    final fCustomColors = context.fCustomColors;
    final fTypography = context.fTypography;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
      decoration: BoxDecoration(
        color: const Color(0x26FFFFFF),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: fCustomColors.success,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            'Tayang Hari Ini',
            style: fTypography.body.xs2.copyWith(
              fontSize: 11,
              color: const Color(0xFFFFFFFF),
            ),
          ),
        ],
      ),
    );
  }
}

/// Tombol "Lihat Jadwal" di atas gradien hero.
class _ScheduleButton extends StatelessWidget {
  const _ScheduleButton({this.onTap});

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fTypography = context.fTypography;
    const whiteColor = Color(0xFFFFFFFF);

    return Material(
      color: fColors.primary,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: Color(0x33FFFFFF)),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Lihat Jadwal',
                style: fTypography.display.sm.copyWith(
                  fontSize: 14,
                  color: whiteColor,
                ),
              ),
              const SizedBox(width: 8),
              const Icon(FLucideIcons.arrowRight, size: 18, color: whiteColor),
            ],
          ),
        ),
      ),
    );
  }
}
