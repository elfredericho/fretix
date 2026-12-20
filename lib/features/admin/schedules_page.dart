import 'package:forui/forui.dart';
import 'package:fretix/core/components/index.dart';
import 'package:fretix/core/models/index.dart';
import 'package:fretix/core/theme/index.dart';
import 'package:fretix/core/utils/index.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import 'schedule_form.dart';
import 'schedule_models.dart';
import 'schedules_controller.dart';

Future<void> _openForm(
  BuildContext context,
  SchedulesController controller, {
  AdminShowtime? showtime,
}) async {
  final isSaved = await showScheduleForm(
    context,
    showtime: showtime,
    initialDate: controller.selectedDate.value,
    studios: controller.studios.toList(),
    defaultStudioId: controller.selectedStudioId.value,
  );
  if (isSaved == true) await controller.loadShowtimes(showLoading: false);
}

Future<void> _confirmDelete(
  BuildContext context,
  SchedulesController controller,
  AdminShowtime showtime,
) async {
  final isConfirmed = await showConfirmDialog(
    context,
    title: 'Hapus jadwal ini?',
    message:
        '${showtime.movieTitle} ${formatJam(showtime.startsAt)} - '
        '${formatJam(showtime.endsAt)} akan dihapus.',
    confirmLabel: 'Hapus',
    isDestructive: true,
  );
  if (isConfirmed) await controller.deleteShowtime(showtime);
}

String _studioTypeLabel(Studio studio) =>
    studio.isPremium ? 'Premium Lounge' : 'Reguler';

class SchedulesPage extends StatelessWidget {
  const SchedulesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final isCompact = MediaQuery.sizeOf(context).width < Breakpoints.desktop;

    return GetBuilder<SchedulesController>(
      init: SchedulesController(),
      builder: (controller) => Obx(() {
        final errorMessage = controller.errorMessage.value;
        final isInitializing = controller.isInitializing.value;

        if (errorMessage != null) {
          return ErrorState(message: errorMessage, onRetry: controller.load);
        }
        if (isInitializing) return const Center(child: FCircularProgress());
        return _SchedulesContent(controller: controller, isCompact: isCompact);
      }),
    );
  }
}

class _SchedulesContent extends StatelessWidget {
  const _SchedulesContent({required this.controller, required this.isCompact});

  final SchedulesController controller;
  final bool isCompact;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final notice = controller.noticeMessage.value;
      final isLoading = controller.isLoadingShowtimes.value;
      final studios = controller.studios.reversed.toList();
      final selectedStudioId = controller.selectedStudioId.value;

      void edit(AdminShowtime showtime) =>
          _openForm(context, controller, showtime: showtime);
      void delete(AdminShowtime showtime) =>
          _confirmDelete(context, controller, showtime);

      final Widget list;
      if (isLoading) {
        list = const Padding(
          padding: EdgeInsets.symmetric(vertical: 48),
          child: Center(child: FCircularProgress()),
        );
      } else if (isCompact) {
        final selectedStudio = studios
            .where((studio) => studio.id == selectedStudioId)
            .firstOrNull;
        list = Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _StudioTabs(
              studios: studios,
              selectedStudioId: selectedStudioId,
              onSelected: controller.selectStudio,
            ),
            const SizedBox(height: 16),
            if (selectedStudio != null)
              _ShowtimeCards(
                showtimes: controller.showtimesOf(selectedStudio.id),
                onEdit: edit,
                onDelete: delete,
              ),
          ],
        );
      } else {
        list = Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final studio in studios) ...[
              _StudioCard(
                studio: studio,
                showtimes: controller.showtimesOf(studio.id),
                onEdit: edit,
                onDelete: delete,
              ),
              const SizedBox(height: 20),
            ],
          ],
        );
      }

      return SingleChildScrollView(
        padding: EdgeInsets.all(isCompact ? 16 : 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (notice != null) ...[
              AdminNoticeBanner(
                message: notice,
                onDismiss: controller.dismissNotice,
              ),
              const SizedBox(height: 16),
            ],
            _Toolbar(
              controller: controller,
              isCompact: isCompact,
              onAdd: () => _openForm(context, controller),
            ),
            SizedBox(height: isCompact ? 16 : 24),
            list,
          ],
        ),
      );
    });
  }
}

// ── Toolbar dan tanggal ──────────────────────────────────────────────

class _Toolbar extends StatelessWidget {
  const _Toolbar({
    required this.controller,
    required this.isCompact,
    required this.onAdd,
  });

  final SchedulesController controller;
  final bool isCompact;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final dateSelector = _DateSelector(
      controller: controller,
      isCompact: isCompact,
    );

    if (isCompact) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Align(
            alignment: Alignment.centerRight,
            child: _AddButton(onTap: onAdd, isCompact: true),
          ),
          const SizedBox(height: 12),
          dateSelector,
        ],
      );
    }
    return Row(
      children: [
        Flexible(child: dateSelector),
        const SizedBox(width: 16),
        const Spacer(),
        _AddButton(onTap: onAdd),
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
      height: 40,
      child: Material(
        color: fColors.primary,
        borderRadius: BorderRadius.circular(12),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: isCompact ? 14 : 16),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.add, size: 18, color: fColors.primaryForeground),
                const SizedBox(width: 6),
                Text(
                  'Tambah Jadwal',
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

/// Tujuh tombol tanggal dengan panah untuk menggeser seminggu.
class _DateSelector extends StatelessWidget {
  const _DateSelector({required this.controller, required this.isCompact});

  final SchedulesController controller;
  final bool isCompact;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;

    return Obx(() {
      final dates = controller.visibleDates;
      final selected = controller.selectedDate.value;

      final pills = Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var index = 0; index < dates.length; index++) ...[
            if (index > 0) SizedBox(width: isCompact ? 8 : 6),
            _DatePill(
              label: tanggalSingkat(dates[index]),
              isSelected: isSameDay(dates[index], selected),
              isCompact: isCompact,
              onTap: () => controller.selectDate(dates[index]),
            ),
          ],
        ],
      );

      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _ChevronButton(
            icon: FLucideIcons.chevronLeft,
            label: 'Minggu sebelumnya',
            onTap: () => controller.shiftWindow(-7),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: isCompact
                  ? pills
                  : Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: fColors.secondary,
                        border: Border.all(color: fColors.border),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: pills,
                    ),
            ),
          ),
          const SizedBox(width: 8),
          _ChevronButton(
            icon: FLucideIcons.chevronRight,
            label: 'Minggu berikutnya',
            onTap: () => controller.shiftWindow(7),
          ),
        ],
      );
    });
  }
}

class _ChevronButton extends StatelessWidget {
  const _ChevronButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;

    return Semantics(
      label: label,
      button: true,
      child: Material(
        color: fColors.background,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: fColors.border),
        ),
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            width: 36,
            height: 36,
            child: Icon(icon, size: 18, color: fColors.mutedForeground),
          ),
        ),
      ),
    );
  }
}

class _DatePill extends StatelessWidget {
  const _DatePill({
    required this.label,
    required this.isSelected,
    required this.isCompact,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final bool isCompact;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fCustomColors = context.fCustomColors;
    final fTypography = context.fTypography;

    return Material(
      color: isSelected
          ? fCustomColors.accent
          : (isCompact ? fColors.secondary : const Color(0x00000000)),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(isCompact ? 12 : 8),
        side: isCompact && !isSelected
            ? BorderSide(color: fColors.border)
            : BorderSide.none,
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: 14,
            vertical: isCompact ? 8 : 6,
          ),
          child: Text(
            label,
            style: fTypography.body.xs2.copyWith(
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
              color: isSelected
                  ? fCustomColors.onAccent
                  : (isCompact ? fColors.foreground : fColors.mutedForeground),
            ),
          ),
        ),
      ),
    );
  }
}

// ── Desktop: kartu per studio ────────────────────────────────────────

class _StudioCard extends StatelessWidget {
  const _StudioCard({
    required this.studio,
    required this.showtimes,
    required this.onEdit,
    required this.onDelete,
  });

  final Studio studio;
  final List<AdminShowtime> showtimes;
  final ValueChanged<AdminShowtime> onEdit;
  final ValueChanged<AdminShowtime> onDelete;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fTypography = context.fTypography;

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: fColors.background,
        border: Border.all(color: fColors.border),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            color: fColors.secondary,
            child: Text(
              '${studio.name} · ${_studioTypeLabel(studio)} · '
              '${studio.capacity} ${studio.seatNoun}',
              style: fTypography.display.sm,
            ),
          ),
          if (showtimes.isEmpty) ...[
            Container(height: 1, color: fColors.border),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Text(
                'Belum ada jadwal di studio ini.',
                style: fTypography.body.xs.copyWith(
                  color: fColors.mutedForeground,
                ),
              ),
            ),
          ] else
            for (final showtime in showtimes) ...[
              Container(height: 1, color: fColors.border),
              _ShowtimeRow(
                showtime: showtime,
                onEdit: () => onEdit(showtime),
                onDelete: () => onDelete(showtime),
              ),
            ],
        ],
      ),
    );
  }
}

class _ShowtimeRow extends StatelessWidget {
  const _ShowtimeRow({
    required this.showtime,
    required this.onEdit,
    required this.onDelete,
  });

  final AdminShowtime showtime;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fTypography = context.fTypography;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Row(
        children: [
          SizedBox(
            width: 144,
            child: Text(
              '${formatJam(showtime.startsAt)} - ${formatJam(showtime.endsAt)}',
              style: fTypography.body.xs.copyWith(fontWeight: FontWeight.w600),
            ),
          ),
          Expanded(
            child: Text(
              showtime.movieTitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: fTypography.body.xs,
            ),
          ),
          SizedBox(
            width: 112,
            child: Text(
              formatRupiah(showtime.price),
              style: fTypography.body.xs.copyWith(fontWeight: FontWeight.w600),
            ),
          ),
          SizedBox(
            width: 176,
            child: Row(
              children: [
                SizedBox(
                  width: 48,
                  child: Text(
                    '${showtime.sold}/${showtime.capacity}',
                    textAlign: TextAlign.end,
                    style: fTypography.body.xs2.copyWith(
                      color: fColors.mutedForeground,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(child: OccupancyBar(ratio: showtime.ratio)),
              ],
            ),
          ),
          const SizedBox(width: 12),
          _RowActions(showtime: showtime, onEdit: onEdit, onDelete: onDelete),
        ],
      ),
    );
  }
}

class _RowActions extends StatelessWidget {
  const _RowActions({
    required this.showtime,
    required this.onEdit,
    required this.onDelete,
  });

  final AdminShowtime showtime;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        AdminIconAction(
          icon: Icons.edit_outlined,
          tooltip: showtime.isLocked
              ? 'Ubah harga (jadwal sudah punya pesanan)'
              : 'Ubah',
          onTap: onEdit,
        ),
        AdminIconAction(
          icon: Icons.delete_outline,
          tooltip: showtime.isLocked
              ? 'Sudah ada pesanan, tidak bisa dihapus'
              : 'Hapus',
          onTap: showtime.isLocked ? null : onDelete,
          isDestructive: true,
        ),
      ],
    );
  }
}

// ── Layar sempit: tab studio dan kartu ───────────────────────────────

class _StudioTabs extends StatelessWidget {
  const _StudioTabs({
    required this.studios,
    required this.selectedStudioId,
    required this.onSelected,
  });

  final List<Studio> studios;
  final int selectedStudioId;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fTypography = context.fTypography;

    return Container(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: fColors.border)),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            for (final studio in studios)
              GestureDetector(
                onTap: () => onSelected(studio.id),
                behavior: HitTestBehavior.opaque,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(
                        color: studio.id == selectedStudioId
                            ? fColors.primary
                            : const Color(0x00000000),
                        width: 2,
                      ),
                    ),
                  ),
                  child: Text(
                    studio.isPremium ? '${studio.name} Premium' : studio.name,
                    style: fTypography.body.xs.copyWith(
                      fontWeight: studio.id == selectedStudioId
                          ? FontWeight.w600
                          : FontWeight.w500,
                      color: studio.id == selectedStudioId
                          ? fColors.primary
                          : fColors.mutedForeground,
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

class _ShowtimeCards extends StatelessWidget {
  const _ShowtimeCards({
    required this.showtimes,
    required this.onEdit,
    required this.onDelete,
  });

  final List<AdminShowtime> showtimes;
  final ValueChanged<AdminShowtime> onEdit;
  final ValueChanged<AdminShowtime> onDelete;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fTypography = context.fTypography;

    if (showtimes.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: fColors.secondary,
          border: Border.all(color: fColors.border),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Center(
          child: Text(
            'Belum ada jadwal di studio ini.',
            style: fTypography.body.xs.copyWith(color: fColors.mutedForeground),
          ),
        ),
      );
    }
    return Column(
      children: [
        for (final showtime in showtimes)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _ShowtimeCard(
              showtime: showtime,
              onEdit: () => onEdit(showtime),
              onDelete: () => onDelete(showtime),
            ),
          ),
      ],
    );
  }
}

class _ShowtimeCard extends StatelessWidget {
  const _ShowtimeCard({
    required this.showtime,
    required this.onEdit,
    required this.onDelete,
  });

  final AdminShowtime showtime;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fTypography = context.fTypography;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: fColors.secondary,
        border: Border.all(color: fColors.border),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${formatJam(showtime.startsAt)} - ${formatJam(showtime.endsAt)}',
                      style: fTypography.body.xs.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      showtime.movieTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: fTypography.display.sm,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  formatRupiah(showtime.price),
                  style: fTypography.body.xs.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 4),
              _RowActions(
                showtime: showtime,
                onEdit: onEdit,
                onDelete: onDelete,
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(child: OccupancyBar(ratio: showtime.ratio)),
              const SizedBox(width: 10),
              Text(
                '${showtime.sold}/${showtime.capacity}',
                style: fTypography.body.xs2.copyWith(
                  fontSize: 11,
                  color: fColors.mutedForeground,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
