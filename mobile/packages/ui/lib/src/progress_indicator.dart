import 'package:flutter/material.dart';

class AppProgressIndicator extends StatelessWidget {
  final double? size;
  final double? strokeWidth;
  final Color? valueColor;

  const AppProgressIndicator({super.key, this.size, this.valueColor, this.strokeWidth});

  @override
  Widget build(BuildContext context) {
    final AppProgressIndicator(:valueColor, :size, :strokeWidth) = this;

    Widget child = CircularProgressIndicator.adaptive(
      valueColor: valueColor == null ? null : AlwaysStoppedAnimation(valueColor),
      strokeWidth: strokeWidth,
    );

    if (size != null) {
      child = SizedBox(width: size, height: size, child: child);
    }

    return child;
  }
}
