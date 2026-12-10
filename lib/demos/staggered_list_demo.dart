import 'package:flutter/material.dart';

class StaggeredListDemo extends StatefulWidget {
  const StaggeredListDemo({super.key});

  @override
  State<StaggeredListDemo> createState() => _StaggeredListDemoState();
}

class _StaggeredListDemoState extends State<StaggeredListDemo>
    with SingleTickerProviderStateMixin {
  static const _itemCount = 5;

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  );

  late final List<CurvedAnimation> _curves = List.generate(
    _itemCount,
    (i) => CurvedAnimation(
      parent: _controller,
      curve: Interval(i * 0.1, i * 0.1 + 0.5, curve: Curves.easeOut),
    ),
  );

  late final List<Animation<Offset>> _slides = [
    for (final curve in _curves)
      Tween<Offset>(begin: const Offset(-1, 0), end: Offset.zero).animate(curve),
  ];

  @override
  void initState() {
    super.initState();
    _controller.forward();
  }

  @override
  void dispose() {
    for (final curve in _curves) {
      curve.dispose();
    }
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Staggered list entrance')),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _itemCount,
        itemBuilder: (context, i) => SlideTransition(
          position: _slides[i],
          child: Card(
            child: ListTile(
              leading: CircleAvatar(child: Text('${i + 1}')),
              title: Text('List item ${i + 1}'),
              subtitle: Text(
                'Interval(${(i * 0.1).toStringAsFixed(1)}, ${(i * 0.1 + 0.5).toStringAsFixed(1)})',
              ),
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _controller.forward(from: 0),
        tooltip: 'Replay',
        child: const Icon(Icons.replay),
      ),
    );
  }
}
