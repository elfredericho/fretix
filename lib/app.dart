import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';

import 'app_router.dart';
import 'core/theme/index.dart';

class FretixApp extends StatelessWidget {
  const FretixApp({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = lightTheme;
    return MaterialApp.router(
      title: "FRETIX",
      debugShowCheckedModeBanner: false,
      routerConfig: appRouter,
      theme: theme.toApproximateMaterialTheme(),
      supportedLocales: FLocalizations.supportedLocales,
      localizationsDelegates: const [...FLocalizations.localizationsDelegates],
      builder: (_, child) => FTheme(
        data: theme,
        child: FToaster(child: FTooltipGroup(child: child!)),
      ),
    );
  }
}
