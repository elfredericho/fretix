import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';

import '../utils/responsive.dart';
import '../theme/app_text.dart';
import '../utils/format.dart';
import 'age_badge.dart';
import '../models/movie.dart';

class HeroBanner extends StatelessWidget {
  const HeroBanner({super.key, required this.movie, this.onTap});

  final Movie movie;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.theme.colors;
    final wide = !Breakpoints.isMobile(context);
    const white = Color(0xFFFFFFFF);

    return ClipRRect(
      borderRadius: BorderRadius.circular(wide ? 20 : 16),
      child: Container(
        height: wide ? 380 : 320,
        padding: EdgeInsets.all(wide ? 40 : 20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.bottomLeft,
            end: Alignment.topRight,
            colors: [
              const Color(0xFF020B2D),
              colors.primary,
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
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 2,
                    ),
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
                          decoration: const BoxDecoration(
                            color: Color(0xFF16A34A),
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Tayang Hari Ini',
                          style: AppText.labelSm.copyWith(
                            fontSize: 11,
                            color: white,
                          ),
                        ),
                      ],
                    ),
                  ),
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
                      style: (wide ? AppText.displayLg : AppText.headlineMd)
                          .copyWith(
                            fontSize: wide ? 32 : 22,
                            fontWeight: FontWeight.w700,
                            color: white,
                          ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${movie.genre}  ·  ${formatDurasi(movie.durationMin)}',
                      style: AppText.bodyMd.copyWith(
                        color: const Color(0xE6FFFFFF),
                      ),
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      width: wide ? null : double.infinity,
                      height: 44,
                      child: Material(
                        color: colors.primary,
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
                                  style: AppText.titleSm.copyWith(
                                    fontSize: 14,
                                    color: white,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                const Icon(
                                  FLucideIcons.arrowRight,
                                  size: 18,
                                  color: white,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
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
