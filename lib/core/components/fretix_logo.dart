import 'package:flutter/widgets.dart';

class FretixLogo extends StatelessWidget {
  const FretixLogo({super.key, this.height = 32});

  final double height;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/images/logo.png',
      height: height,
      fit: BoxFit.contain,
      semanticLabel: 'FRETIX',
    );
  }
}
