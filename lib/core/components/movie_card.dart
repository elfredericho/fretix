import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_text.dart';
import '../utils/format.dart';
import 'age_badge.dart';
import '../models/movie.dart';

/// Poster: gambar dari poster_url, atau gradien placeholder.
class PosterArt extends StatelessWidget {
  const PosterArt(this.movie, {super.key});

  final Movie movie;

  static const _palettes = <List<Color>>[
    [Color(0xFF020B2D), Color(0xFF042698), Color(0xFF0F172A)],
    [Color(0xFF132A36), Color(0xFF1F3D4A), Color(0xFF0A1821)],
    [Color(0xFF380D0C), Color(0xFF631818), Color(0xFF992215)],
    [Color(0xFF2B1D38), Color(0xFF7A3E48), Color(0xFFC2593F)],
    [Color(0xFF0B1528), Color(0xFF0E2841), Color(0xFF044343)],
    [Color(0xFF193325), Color(0xFF24543C), Color(0xFF427A5B)],
  ];

  @override
  Widget build(BuildContext context) {
    final seed = movie.title.codeUnits.fold<int>(0, (a, b) => a + b);
    final palette = _palettes[seed % _palettes.length];
    final gradient = DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: palette,
        ),
      ),
      child: const SizedBox.expand(),
    );

    final url = movie.posterUrl;
    if (url == null || url.isEmpty) return gradient;
    return Image.network(
      url,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stack) => gradient,
    );
  }
}

class MovieCard extends StatelessWidget {
  const MovieCard({
    super.key,
    required this.movie,
    this.upcoming = false,
    this.onTap,
  });

  final Movie movie;

  /// true = kartu "Segera Tayang" (badge tanggal rilis, tanpa durasi).
  final bool upcoming;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.theme.colors;
    final subtitle = upcoming
        ? movie.genre
        : '${movie.genre} · ${formatDurasi(movie.durationMin)}';

    return Material(
      color: colors.secondary,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: colors.border),
      ),
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            AspectRatio(
              aspectRatio: 2 / 3,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  PosterArt(movie),
                  Positioned(
                    top: 10,
                    left: 10,
                    child: upcoming
                        ? _DateBadge(movie.releaseDate)
                        : AgeBadge(movie.ageRating),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    movie.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.titleSm.copyWith(
                      fontSize: 14,
                      color: colors.foreground,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.labelSm.copyWith(
                      color: colors.mutedForeground,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DateBadge extends StatelessWidget {
  const _DateBadge(this.date);

  final DateTime? date;

  @override
  Widget build(BuildContext context) {
    if (date == null) return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: const Color(0xB30A0A0A),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        tanggalPendek(date!),
        style: AppText.labelSm.copyWith(
          fontSize: 11,
          color: const Color(0xFFFFFFFF),
        ),
      ),
    );
  }
}
