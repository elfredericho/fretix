import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_text.dart';
import '../theme/theme.dart';
import '../utils/format.dart';

class DateStrip extends StatelessWidget {
  const DateStrip({
    super.key,
    required this.dates,
    required this.selected,
    required this.onSelected,
  });

  final List<DateTime> dates;
  final int selected;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        final wide = c.maxWidth >= 600;

        Widget chip(int i) => _DateChip(
          date: dates[i],
          isToday: i == 0,
          selected: i == selected,
          onTap: () => onSelected(i),
        );

        if (wide) {
          return Row(
            children: [
              for (var i = 0; i < dates.length; i++) ...[
                if (i > 0) const SizedBox(width: 8),
                Expanded(child: chip(i)),
              ],
            ],
          );
        }
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (var i = 0; i < dates.length; i++) ...[
                if (i > 0) const SizedBox(width: 8),
                SizedBox(width: 56, child: chip(i)),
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
    required this.selected,
    required this.onTap,
  });

  final DateTime date;
  final bool isToday;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.theme.colors;
    final app = colors.app;
    final muted = selected ? app.onAccent : colors.mutedForeground;
    final strong = selected ? app.onAccent : colors.foreground;

    return Material(
      color: selected ? app.accent : colors.secondary,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: selected ? app.accent : colors.border),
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
                style: AppText.labelSm.copyWith(fontSize: 11, color: muted),
              ),
              const SizedBox(height: 2),
              Text(
                '${date.day}',
                style: AppText.headlineMd.copyWith(
                  fontWeight: FontWeight.w700,
                  color: strong,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                bulanSingkat(date).toUpperCase(),
                style: AppText.labelSm.copyWith(fontSize: 11, color: muted),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
