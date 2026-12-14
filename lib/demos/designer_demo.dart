import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:rive/rive.dart';

class DesignerDemo extends StatefulWidget {
  const DesignerDemo({super.key});

  @override
  State<DesignerDemo> createState() => _DesignerDemoState();
}

class _DesignerDemoState extends State<DesignerDemo>
    with SingleTickerProviderStateMixin {
  late final AnimationController _lottie = AnimationController(vsync: this);
  StateMachineController? _riveController;
  SMITrigger? _bump;
  bool _liked = false;

  @override
  void dispose() {
    _lottie.dispose();
    _riveController?.dispose();
    super.dispose();
  }

  void _toggleLike() {
    if (_lottie.duration == null) return;
    setState(() => _liked = !_liked);
    if (_liked) {
      _lottie.forward();
    } else {
      _lottie.reverse();
    }
  }

  void _onRiveInit(Artboard artboard) {
    final controller = StateMachineController.fromArtboard(artboard, 'bumpy');
    if (controller != null) {
      artboard.addController(controller);
      _riveController = controller;
      _bump = controller.findInput<bool>('bump') as SMITrigger?;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Lottie and Rive')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('Lottie: tap the heart to like / unlike'),
          const SizedBox(height: 8),
          Center(
            child: GestureDetector(
              onTap: _toggleLike,
              child: Lottie.asset(
                'assets/lottie/heart.json',
                controller: _lottie,
                height: 160,
                onLoaded: (composition) {
                  _lottie.duration = composition.duration;
                },
              ),
            ),
          ),
          Center(
            child: FilledButton.icon(
              onPressed: _toggleLike,
              icon: Icon(_liked ? Icons.favorite : Icons.favorite_border),
              label: Text(_liked ? 'Unlike' : 'Like'),
            ),
          ),
          const SizedBox(height: 24),
          const Text('Rive: a .riv file with its own state machine'),
          const SizedBox(height: 8),
          SizedBox(
            height: 240,
            child: RiveAnimation.asset(
              'assets/rive/vehicles.riv',
              fit: BoxFit.contain,
              onInit: _onRiveInit,
            ),
          ),
          const SizedBox(height: 8),
          Center(
            child: FilledButton(
              onPressed: () => _bump?.fire(),
              child: const Text('Hit bump'),
            ),
          ),
        ],
      ),
    );
  }
}
