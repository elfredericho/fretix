import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_text.dart';
import '../theme/theme.dart';

class AgeBadge extends StatelessWidget {
  const AgeBadge(this.rating, {super.key});

  final String rating;

  @override
  Widget build(BuildContext context) {
    final app = context.theme.colors.app;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: app.accent,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        rating,
        style: AppText.titleSm.copyWith(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: app.onAccent,
        ),
      ),
    );
  }
}
