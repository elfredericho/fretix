import 'package:fretix/core/models/index.dart';
import 'package:fretix/core/theme/index.dart';
import 'package:fretix/core/utils/index.dart';
import 'package:material_ui/material_ui.dart';

import 'badges.dart';

/// Poster: gambar dari posterUrl, atau gradien placeholder kalau kosong.
class PosterArt extends StatelessWidget {
  const PosterArt(this.movie, {super.key});

  final Movie movie;

  static const _placeholderPalettes = <List<Color>>[
    [Color(0xFF020B2D), Color(0xFF042698), Color(0xFF0F172A)],
    [Color(0xFF132A36), Color(0xFF1F3D4A), Color(0xFF0A1821)],
    [Color(0xFF380D0C), Color(0xFF631818), Color(0xFF992215)],
    [Color(0xFF2B1D38), Color(0xFF7A3E48), Color(0xFFC2593F)],
    [Color(0xFF0B1528), Color(0xFF0E2841), Color(0xFF044343)],
    [Color(0xFF193325), Color(0xFF24543C), Color(0xFF427A5B)],
  ];

  @override
  Widget build(BuildContext context) {
    final titleSeed = movie.title.codeUnits.fold<int>(
      0,
      (sum, codeUnit) => sum + codeUnit,
    );
    final palette =
        _placeholderPalettes[titleSeed % _placeholderPalettes.length];
    final placeholder = DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: palette,
        ),
      ),
      child: const SizedBox.expand(),
    );

    final posterUrl = movie.posterUrl;
    if (posterUrl == null || posterUrl.isEmpty) return placeholder;
    return Image.network(
      posterUrl,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) => placeholder,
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
    final fColors = context.fColors;
    final fTypography = context.fTypography;
    final subtitle = upcoming
        ? movie.genre
        : '${movie.genre} · ${formatDurasi(movie.durationMin)}';

    return Material(
      color: fColors.secondary,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: fColors.border),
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
                        ? ReleaseDateBadge(movie.releaseDate)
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
                    style: fTypography.display.sm.copyWith(
                      fontSize: 14,
                      color: fColors.foreground,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: fTypography.body.xs2.copyWith(
                      color: fColors.mutedForeground,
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

class MovieGrid extends StatelessWidget {
  const MovieGrid({
    super.key,
    required this.movies,
    this.upcoming = false,
    this.onMovieTap,
  });

  final List<Movie> movies;
  final bool upcoming;
  final ValueChanged<Movie>? onMovieTap;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columnCount = constraints.maxWidth < Breakpoints.mobile
            ? 2
            : (constraints.maxWidth < Breakpoints.desktop ? 3 : 4);
        const spacing = 14.0;
        final cardWidth =
            ((constraints.maxWidth - spacing * (columnCount - 1)) / columnCount)
                .floorToDouble();
        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: [
            for (final movie in movies)
              SizedBox(
                width: cardWidth,
                child: MovieCard(
                  movie: movie,
                  upcoming: upcoming,
                  onTap: onMovieTap == null ? null : () => onMovieTap!(movie),
                ),
              ),
          ],
        );
      },
    );
  }
}
