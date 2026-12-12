import 'package:flutter/widgets.dart';

abstract final class Breakpoints {
  static const mobile = 600.0;
  static const desktop = 1024.0;

  static bool isMobile(BuildContext context) =>
      MediaQuery.sizeOf(context).width < mobile;

  static const twoColumn = 840.0;

  static bool isTwoColumn(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= twoColumn;
}
