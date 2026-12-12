import 'package:flutter/widgets.dart';

abstract final class Breakpoints {
  static const mobile = 600.0;
  static const desktop = 1024.0;

  static bool isMobile(BuildContext context) =>
      MediaQuery.sizeOf(context).width < mobile;
}