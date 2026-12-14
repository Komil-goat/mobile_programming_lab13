import 'package:flutter/material.dart';

import '../widgets/loading_dots_painter.dart';
import '../widgets/ring_painter.dart';
import '../widgets/wave_painter.dart';

class CustomDemo extends StatefulWidget {
  const CustomDemo({super.key});

  @override
  State<CustomDemo> createState() => _CustomDemoState();
}

class _CustomDemoState extends State<CustomDemo>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 2),
  )..repeat();

  double _ringTarget = 0.75;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _toggleRing() {
    setState(() {
      _ringTarget = _ringTarget == 0.75 ? 0.25 : 0.75;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Custom animation')),
      body: Column(
        children: [
          const SizedBox(height: 24),
          TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0, end: _ringTarget),
            duration: const Duration(milliseconds: 1200),
            curve: Curves.easeOutCubic,
            builder: (context, value, child) => SizedBox(
              width: 140,
              height: 140,
              child: CustomPaint(
                painter: RingPainter(value),
                child: Center(
                  child: Text(
                    '${(value * 100).round()}%',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          FilledButton.tonal(
            onPressed: _toggleRing,
            child: Text(_ringTarget == 0.75 ? 'Set to 25%' : 'Animate to 75%'),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: 120,
            height: 40,
            child: CustomPaint(
              painter: LoadingDotsPainter(_controller),
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: CustomPaint(
              painter: WavePainter(_controller, Colors.teal),
              child: const SizedBox.expand(),
            ),
          ),
        ],
      ),
    );
  }
}
