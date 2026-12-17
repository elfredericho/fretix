import 'package:forui/forui.dart';
import 'package:fretix/core/components/index.dart';
import 'package:fretix/core/models/index.dart';
import 'package:fretix/core/theme/index.dart';
import 'package:fretix/core/utils/index.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import 'film_form.dart';
import 'films_controller.dart';

const _filterOptions = [
  DropdownOption<String>(value: 'all', label: 'Semua Status'),
  DropdownOption<String>(value: 'now', label: 'Sedang Tayang'),
  DropdownOption<String>(value: 'soon', label: 'Segera Tayang'),
  DropdownOption<String>(value: 'archived', label: 'Arsip'),
];

Future<void> _openForm(
  BuildContext context,
  FilmsController controller, {
  Movie? movie,
}) async {
  final isSaved = await showFilmForm(context, movie: movie);
  if (isSaved == true) await controller.load(showLoading: false);
}

Future<void> _confirmDelete(
  BuildContext context,
  FilmsController controller,
  Movie movie,
) async {
  final isConfirmed = await showConfirmDialog(
    context,
    title: 'Hapus film ini?',
    message:
        '"${movie.title}" akan dihapus permanen. Film yang sudah punya jadwal '
        'tidak bisa dihapus, arsipkan saja.',
    confirmLabel: 'Hapus',
    isDestructive: true,
  );
  if (isConfirmed) await controller.deleteMovie(movie);
}

class FilmsPage extends StatelessWidget {
  const FilmsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final isCompact = MediaQuery.sizeOf(context).width < Breakpoints.desktop;

    return GetBuilder<FilmsController>(
      init: FilmsController(),
      builder: (controller) => Obx(() {
        final errorMessage = controller.errorMessage.value;
        final isLoading = controller.isLoading.value;

        if (errorMessage != null) {
          return ErrorState(message: errorMessage, onRetry: controller.load);
        }
        if (isLoading) return const Center(child: FCircularProgress());
        return _FilmsContent(controller: controller, isCompact: isCompact);
      }),
    );
  }
}

class _FilmsContent extends StatelessWidget {
  const _FilmsContent({required this.controller, required this.isCompact});

  final FilmsController controller;
  final bool isCompact;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final films = controller.filteredMovies;
      final hasAnyFilm = controller.movies.isNotEmpty;
      final statusFilter = controller.statusFilter.value;
      final notice = controller.noticeMessage.value;

      void edit(Movie movie) => _openForm(context, controller, movie: movie);
      void delete(Movie movie) => _confirmDelete(context, controller, movie);

      return SingleChildScrollView(
        padding: EdgeInsets.all(isCompact ? 16 : 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (notice != null) ...[
              _NoticeBanner(
                message: notice,
                onDismiss: controller.dismissNotice,
              ),
              const SizedBox(height: 16),
            ],
            if (isCompact)
              _MobileToolbar(
                controller: controller,
                filmCount: films.length,
                statusFilter: statusFilter,
                onAdd: () => _openForm(context, controller),
              )
            else
              _DesktopToolbar(
                controller: controller,
                statusFilter: statusFilter,
                onAdd: () => _openForm(context, controller),
              ),
            SizedBox(height: isCompact ? 16 : 24),
            if (films.isEmpty)
              _EmptyResult(hasAnyFilm: hasAnyFilm)
            else if (isCompact)
              _FilmCards(films: films, onEdit: edit, onDelete: delete)
            else
              _FilmTable(films: films, onEdit: edit, onDelete: delete),
          ],
        ),
      );
    });
  }
}

// ── Toolbar ──────────────────────────────────────────────────────────

class _DesktopToolbar extends StatelessWidget {
  const _DesktopToolbar({
    required this.controller,
    required this.statusFilter,
    required this.onAdd,
  });

  final FilmsController controller;
  final String statusFilter;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Flexible(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 384),
            child: SearchField(
              textController: controller.searchController,
              onChanged: controller.onSearchChanged,
              hintText: 'Cari judul film...',
              height: 40,
            ),
          ),
        ),
        const SizedBox(width: 12),
        SizedBox(
          width: 190,
          child: LabeledDropdown<String>(
            value: statusFilter,
            options: _filterOptions,
            onChanged: controller.setStatusFilter,
            height: 40,
          ),
        ),
        const Spacer(),
        _AddButton(onTap: onAdd),
      ],
    );
  }
}

class _MobileToolbar extends StatelessWidget {
  const _MobileToolbar({
    required this.controller,
    required this.filmCount,
    required this.statusFilter,
    required this.onAdd,
  });

  final FilmsController controller;
  final int filmCount;
  final String statusFilter;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fTypography = context.fTypography;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                '$filmCount film',
                style: fTypography.body.xs.copyWith(
                  color: fColors.mutedForeground,
                ),
              ),
            ),
            _AddButton(onTap: onAdd, isCompact: true),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: SearchField(
                textController: controller.searchController,
                onChanged: controller.onSearchChanged,
                hintText: 'Cari judul film...',
                fillColor: fColors.secondary,
              ),
            ),
            const SizedBox(width: 10),
            _FilterMenuButton(
              statusFilter: statusFilter,
              onSelected: controller.setStatusFilter,
            ),
          ],
        ),
      ],
    );
  }
}

class _AddButton extends StatelessWidget {
  const _AddButton({required this.onTap, this.isCompact = false});

  final VoidCallback onTap;
  final bool isCompact;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fTypography = context.fTypography;

    return SizedBox(
      height: isCompact ? 40 : 44,
      child: Material(
        color: fColors.primary,
        borderRadius: BorderRadius.circular(14),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: isCompact ? 14 : 20),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.add, size: 18, color: fColors.primaryForeground),
                const SizedBox(width: 6),
                Text(
                  'Tambah Film',
                  style: fTypography.body.xs.copyWith(
                    fontSize: isCompact ? 12 : 14,
                    fontWeight: FontWeight.w600,
                    color: fColors.primaryForeground,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Layar sempit: tombol ikon yang membuka menu pilihan status.
class _FilterMenuButton extends StatelessWidget {
  const _FilterMenuButton({
    required this.statusFilter,
    required this.onSelected,
  });

  final String statusFilter;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;

    return PopupMenuButton<String>(
      tooltip: 'Filter status',
      initialValue: statusFilter,
      onSelected: onSelected,
      color: fColors.background,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      itemBuilder: (context) => [
        for (final option in _filterOptions)
          PopupMenuItem<String>(value: option.value, child: Text(option.label)),
      ],
      child: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: fColors.background,
          border: Border.all(color: fColors.border),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Icon(Icons.tune, size: 20, color: fColors.foreground),
            if (statusFilter != 'all')
              Positioned(
                top: 10,
                right: 10,
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: fColors.primary,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// ── Tabel (desktop) ──────────────────────────────────────────────────

class _FilmTable extends StatelessWidget {
  const _FilmTable({
    required this.films,
    required this.onEdit,
    required this.onDelete,
  });

  final List<Movie> films;
  final ValueChanged<Movie> onEdit;
  final ValueChanged<Movie> onDelete;

  static const double _posterWidth = 72;
  static const double _ageWidth = 72;
  static const double _actionsWidth = 96;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: fColors.secondary,
        border: Border.all(color: fColors.border),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: const [
                _HeaderCell('Poster', width: _posterWidth),
                _HeaderCell('Judul', flex: 4),
                _HeaderCell('Genre', flex: 2),
                _HeaderCell('Durasi', flex: 2),
                _HeaderCell('Usia', width: _ageWidth),
                _HeaderCell('Status', flex: 2),
                _HeaderCell('Rilis', flex: 2),
                _HeaderCell('Aksi', width: _actionsWidth, alignEnd: true),
              ],
            ),
          ),
          Material(
            color: fColors.background,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final film in films) ...[
                  Container(height: 1, color: fColors.border),
                  _FilmTableRow(
                    film: film,
                    onEdit: () => onEdit(film),
                    onDelete: () => onDelete(film),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HeaderCell extends StatelessWidget {
  const _HeaderCell(this.label, {this.flex, this.width, this.alignEnd = false});

  final String label;
  final int? flex;
  final double? width;
  final bool alignEnd;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fTypography = context.fTypography;

    final text = Text(
      label,
      textAlign: alignEnd ? TextAlign.end : TextAlign.start,
      style: fTypography.body.xs2.copyWith(color: fColors.mutedForeground),
    );
    return width != null
        ? SizedBox(width: width, child: text)
        : Expanded(flex: flex ?? 1, child: text);
  }
}

class _FilmTableRow extends StatelessWidget {
  const _FilmTableRow({
    required this.film,
    required this.onEdit,
    required this.onDelete,
  });

  final Movie film;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fTypography = context.fTypography;

    final isArchived = film.status == 'archived';
    final textColor = isArchived ? fColors.mutedForeground : fColors.foreground;
    final releaseDate = film.releaseDate;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          SizedBox(
            width: _FilmTable._posterWidth,
            child: Align(
              alignment: Alignment.centerLeft,
              child: Opacity(
                opacity: isArchived ? 0.6 : 1,
                child: SizedBox(
                  width: 32,
                  height: 48,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: PosterArt(film),
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            flex: 4,
            child: Text(
              film.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: fTypography.display.sm.copyWith(color: textColor),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              film.genre,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: fTypography.body.xs2.copyWith(
                fontSize: 13,
                color: fColors.mutedForeground,
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              '${film.durationMin} mnt',
              style: fTypography.body.xs2.copyWith(
                fontSize: 13,
                color: fColors.mutedForeground,
              ),
            ),
          ),
          SizedBox(
            width: _FilmTable._ageWidth,
            child: Align(
              alignment: Alignment.centerLeft,
              child: AgeBadge(film.ageRating),
            ),
          ),
          Expanded(
            flex: 2,
            child: Align(
              alignment: Alignment.centerLeft,
              child: _StatusPill(status: film.status),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              releaseDate == null ? '-' : tanggalPendek(releaseDate),
              style: fTypography.body.xs2.copyWith(
                fontSize: 13,
                color: fColors.mutedForeground,
              ),
            ),
          ),
          SizedBox(
            width: _FilmTable._actionsWidth,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                _IconAction(
                  icon: Icons.edit_outlined,
                  tooltip: 'Ubah',
                  onTap: onEdit,
                ),
                _IconAction(
                  icon: Icons.delete_outline,
                  tooltip: 'Hapus',
                  onTap: onDelete,
                  isDestructive: true,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fCustomColors = context.fCustomColors;
    final fTypography = context.fTypography;

    final (label, color) = switch (status) {
      'now' => ('Tayang', fCustomColors.success),
      'soon' => ('Segera', fColors.primary),
      _ => ('Arsip', fColors.mutedForeground),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: fTypography.body.xs2.copyWith(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }
}

class _IconAction extends StatelessWidget {
  const _IconAction({
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.isDestructive = false,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  final bool isDestructive;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final accentColor = isDestructive ? fColors.destructive : fColors.primary;

    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        customBorder: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        hoverColor: accentColor.withValues(alpha: 0.08),
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Icon(icon, size: 20, color: fColors.mutedForeground),
        ),
      ),
    );
  }
}

// ── Kartu (layar sempit) ─────────────────────────────────────────────

class _FilmCards extends StatelessWidget {
  const _FilmCards({
    required this.films,
    required this.onEdit,
    required this.onDelete,
  });

  final List<Movie> films;
  final ValueChanged<Movie> onEdit;
  final ValueChanged<Movie> onDelete;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (final film in films)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _FilmCard(
              film: film,
              onEdit: () => onEdit(film),
              onDelete: () => onDelete(film),
            ),
          ),
      ],
    );
  }
}

class _FilmCard extends StatelessWidget {
  const _FilmCard({
    required this.film,
    required this.onEdit,
    required this.onDelete,
  });

  final Movie film;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fTypography = context.fTypography;

    final isArchived = film.status == 'archived';
    final releaseDate = film.releaseDate;

    return Material(
      color: fColors.secondary,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: fColors.border),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Opacity(
              opacity: isArchived ? 0.6 : 1,
              child: SizedBox(
                width: 64,
                height: 96,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: PosterArt(film),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          film.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: fTypography.display.sm.copyWith(
                            color: isArchived
                                ? fColors.mutedForeground
                                : fColors.foreground,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      AgeBadge(film.ageRating),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${film.genre} · ${film.durationMin} mnt',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: fTypography.body.xs2.copyWith(
                      fontSize: 13,
                      color: fColors.mutedForeground,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(height: 1, color: fColors.border),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _StatusPill(status: film.status),
                            if (film.status == 'soon' && releaseDate != null)
                              Padding(
                                padding: const EdgeInsets.only(top: 2),
                                child: Text(
                                  tanggalPendek(releaseDate),
                                  style: fTypography.body.xs2.copyWith(
                                    fontSize: 11,
                                    color: fColors.mutedForeground,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                      _IconAction(
                        icon: Icons.edit_outlined,
                        tooltip: 'Ubah',
                        onTap: onEdit,
                      ),
                      _IconAction(
                        icon: Icons.delete_outline,
                        tooltip: 'Hapus',
                        onTap: onDelete,
                        isDestructive: true,
                      ),
                    ],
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

// ── Keadaan khusus ───────────────────────────────────────────────────

class _EmptyResult extends StatelessWidget {
  const _EmptyResult({required this.hasAnyFilm});

  final bool hasAnyFilm;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fTypography = context.fTypography;

    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: fColors.secondary,
        border: Border.all(color: fColors.border),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          Text(
            hasAnyFilm ? 'Tidak ada film yang cocok' : 'Belum ada film',
            style: fTypography.display.sm,
          ),
          const SizedBox(height: 4),
          Text(
            hasAnyFilm
                ? 'Coba ubah kata kunci atau filter status.'
                : 'Tekan "Tambah Film" untuk menambahkan film pertama.',
            textAlign: TextAlign.center,
            style: fTypography.body.xs2.copyWith(
              color: fColors.mutedForeground,
            ),
          ),
        ],
      ),
    );
  }
}

class _NoticeBanner extends StatelessWidget {
  const _NoticeBanner({required this.message, required this.onDismiss});

  final String message;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fTypography = context.fTypography;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: fColors.destructive.withValues(alpha: 0.06),
        border: Border.all(color: fColors.destructive),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(FLucideIcons.circleAlert, size: 18, color: fColors.destructive),
          const SizedBox(width: 10),
          Expanded(child: Text(message, style: fTypography.body.xs2)),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: onDismiss,
            behavior: HitTestBehavior.opaque,
            child: Icon(
              FLucideIcons.x,
              size: 16,
              color: fColors.mutedForeground,
            ),
          ),
        ],
      ),
    );
  }
}
