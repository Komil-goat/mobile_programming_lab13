import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';

class PhysicsDemo extends StatefulWidget {
  const PhysicsDemo({super.key});

  @override
  State<PhysicsDemo> createState() => _PhysicsDemoState();
}

class _PhysicsDemoState extends State<PhysicsDemo>
    with TickerProviderStateMixin {
  late final AnimationController _springController =
      AnimationController.unbounded(vsync: this);
  late final AnimationController _dropController = AnimationController(
    vsync: this,
  );

  Alignment _dragAlignment = Alignment.center;
  Animation<Alignment> _springAnimation = const AlwaysStoppedAnimation(
    Alignment.center,
  );
  bool _dropping = false;

  @override
  void initState() {
    super.initState();
    _springController.addListener(
      () => setState(() => _dragAlignment = _springAnimation.value),
    );
    _dropController.addStatusListener((status) {
      if (status == AnimationStatus.completed && _dropping) {
        _dropping = false;
        const bounce = SpringDescription(mass: 1, stiffness: 300, damping: 8);
        _dropController.animateWith(
          SpringSimulation(bounce, 1.0, 1.0, -3.5),
        );
      }
    });
  }

  @override
  void dispose() {
    _springController.dispose();
    _dropController.dispose();
    super.dispose();
  }

  void _runSpring(Offset pixelsPerSecond, Size size) {
    _springAnimation = _springController.drive(
      AlignmentTween(begin: _dragAlignment, end: Alignment.center),
    );
    final velocity = Offset(
      pixelsPerSecond.dx / size.width,
      pixelsPerSecond.dy / size.height,
    ).distance;
    const spring = SpringDescription(mass: 1, stiffness: 180, damping: 12);
    _springController.animateWith(SpringSimulation(spring, 0, 1, -velocity));
  }

  void _dropBall() {
    _dropping = true;
    _dropController.value = 0;
    _dropController.animateWith(GravitySimulation(2.0, 0, 1, 0));
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Physics: spring')),
      body: Stack(
        children: [
          AnimatedBuilder(
            animation: _dropController,
            builder: (context, child) {
              final y = -0.85 + _dropController.value * 1.7;
              return Align(
                alignment: Alignment(0.75, y),
                child: child,
              );
            },
            child: Container(
              width: 40,
              height: 40,
              decoration: const BoxDecoration(
                color: Colors.teal,
                shape: BoxShape.circle,
              ),
            ),
          ),
          GestureDetector(
            onPanDown: (_) => _springController.stop(),
            onPanUpdate: (details) => setState(() {
              _dragAlignment += Alignment(
                details.delta.dx / (size.width / 2),
                details.delta.dy / (size.height / 2),
              );
            }),
            onPanEnd: (details) =>
                _runSpring(details.velocity.pixelsPerSecond, size),
            child: Align(
              alignment: _dragAlignment,
              child: const Card(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: FlutterLogo(size: 96),
                ),
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _dropBall,
        icon: const Icon(Icons.arrow_downward),
        label: const Text('Drop'),
      ),
    );
  }
}
