import 'package:material_ui/material_ui.dart';

import '../models/movie.dart';
import 'movie_card.dart';

/// Grid kartu film: 2 kolom (mobile), 3 (tablet), 4 (desktop).
class MovieGrid extends StatelessWidget {
  const MovieGrid({super.key, required this.movies, this.upcoming = false});

  final List<Movie> movies;
  final bool upcoming;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        final cols = c.maxWidth < 600 ? 2 : (c.maxWidth < 1024 ? 3 : 4);
        const gap = 14.0;
        final w = ((c.maxWidth - gap * (cols - 1)) / cols).floorToDouble();
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final m in movies)
              SizedBox(
                width: w,
                child: MovieCard(movie: m, upcoming: upcoming),
              ),
          ],
        );
      },
    );
  }
}
