import 'package:forui/forui.dart';
import 'package:fretix/core/theme/index.dart';
import 'package:material_ui/material_ui.dart';

class PageTitleBar extends StatelessWidget {
  const PageTitleBar({super.key, required this.title, required this.onBack});

  final String title;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final fColors = context.fColors;
    final fTypography = context.fTypography;

    return Container(
      height: 56,
      padding: const EdgeInsets.only(left: 4, right: 16),
      decoration: BoxDecoration(
        color: fColors.background,
        border: Border(bottom: BorderSide(color: fColors.border)),
      ),
      child: Row(
        children: [
          Semantics(
            label: 'Kembali',
            button: true,
            child: Material(
              color: const Color(0x00000000),
              shape: const CircleBorder(),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: onBack,
                child: SizedBox(
                  width: 44,
                  height: 44,
                  child: Icon(
                    FLucideIcons.arrowLeft,
                    size: 22,
                    color: fColors.foreground,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: fTypography.display.sm,
            ),
          ),
        ],
      ),
    );
  }
}
