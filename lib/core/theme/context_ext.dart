import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';

import 'theme.dart';

extension FThemeContext on BuildContext {
  FColors get fColors => FTheme.of(this).colors;
  FTypography get fTypography => FTheme.of(this).typography;
  FCustomColors get fCustomColors => FTheme.of(this).colors.app;
}
