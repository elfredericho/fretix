import 'package:fretix/core/theme/index.dart';
import 'package:fretix/core/utils/index.dart';
import 'package:material_ui/material_ui.dart';

class DateStrip extends StatelessWidget {
  const DateStrip({
    super.key,
    required this.dates,
    required this.selectedIndex,
    required this.onDateSelected,
  });

  final List<DateTime> dates;
  final int selectedIndex;
  final ValueChanged<int> onDateSelected;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= Breakpoints.mobile;

        Widget buildChip(int index) => _DateChip(
          date: dates[index],
          isToday: index == 0,
          isSelected: index == selectedIndex,
          onTap: () => onDateSelected(index),
        );

        if (isWide) {
          return Row(
            children: [
              for (var index = 0; index < dates.length; index++) ...[
                if (index > 0) const SizedBox(width: 8),
                Expanded(child: buildChip(index)),
              ],
            ],
          );
        }
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (var index = 0; index < dates.length; index++) ...[
                if (index > 0) const SizedBox(width: 8),
                SizedBox(width: 56, child: buildChip(index)),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _DateChip extends StatelessWidget {
  const _DateChip({
    required this.date,
    required this.isToday,
    required this.isSelected,
    required this.onTap,
  });

  final DateTime date;
  final bool isToday;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fCustomColors = context.fCustomColors;
    final fTypography = context.fTypography;

    final mutedTextColor = isSelected
        ? fCustomColors.onAccent
        : fColors.mutedForeground;
    final strongTextColor = isSelected
        ? fCustomColors.onAccent
        : fColors.foreground;

    return Material(
      color: isSelected ? fCustomColors.accent : fColors.secondary,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: isSelected ? fCustomColors.accent : fColors.border,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          height: 80,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                isToday ? 'Hari Ini' : hariSingkat(date),
                style: fTypography.body.xs2.copyWith(
                  fontSize: 11,
                  color: mutedTextColor,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '${date.day}',
                style: fTypography.display.lg.copyWith(
                  fontWeight: FontWeight.w700,
                  color: strongTextColor,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                bulanSingkat(date).toUpperCase(),
                style: fTypography.body.xs2.copyWith(
                  fontSize: 11,
                  color: mutedTextColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
