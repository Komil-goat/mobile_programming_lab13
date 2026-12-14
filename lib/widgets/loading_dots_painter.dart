import 'dart:math' as math;

import 'package:flutter/material.dart';

class LoadingDotsPainter extends CustomPainter {
  LoadingDotsPainter(
    this.progress, {
    this.color = Colors.teal,
  }) : super(repaint: progress);

  final Animation<double> progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    final centerY = size.height / 2;
    final spacing = size.width / 4;

    for (var i = 0; i < 3; i++) {
      final wave = math.sin((progress.value + i / 3) * 2 * math.pi);
      final radius = 8 + 4 * wave;
      final centerX = spacing * (i + 1);
      canvas.drawCircle(Offset(centerX, centerY), radius, paint);
    }
  }

  @override
  bool shouldRepaint(LoadingDotsPainter oldDelegate) =>
      oldDelegate.color != color;
}
