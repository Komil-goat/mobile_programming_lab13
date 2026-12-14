import 'package:animations/animations.dart';
import 'package:flutter/material.dart';

class PrecannedDemo extends StatefulWidget {
  const PrecannedDemo({super.key});

  @override
  State<PrecannedDemo> createState() => _PrecannedDemoState();
}

class _PrecannedDemoState extends State<PrecannedDemo> {
  int _tab = 0;

  void _openFadeScaleDialog() {
    showModal<void>(
      context: context,
      configuration: const FadeScaleTransitionConfiguration(),
      builder: (context) => AlertDialog(
        title: const Text('Fade scale modal'),
        content: const Text(
          'Opened with showModal and FadeScaleTransitionConfiguration.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final Widget page = switch (_tab) {
      0 => const Inbox(key: ValueKey('inbox')),
      1 => const Starred(key: ValueKey('starred')),
      _ => const _OnboardingSteps(key: ValueKey('onboarding')),
    };

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pre-canned (Material motion)'),
        actions: [
          TextButton.icon(
            onPressed: _openFadeScaleDialog,
            icon: const Icon(Icons.open_in_new),
            label: const Text('Dialog'),
          ),
        ],
      ),
      body: PageTransitionSwitcher(
        transitionBuilder: (child, primary, secondary) => FadeThroughTransition(
          animation: primary,
          secondaryAnimation: secondary,
          child: child,
        ),
        child: page,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.inbox), label: 'Inbox'),
          NavigationDestination(icon: Icon(Icons.star), label: 'Starred'),
          NavigationDestination(
            icon: Icon(Icons.explore),
            label: 'Onboarding',
          ),
        ],
      ),
    );
  }
}

class Inbox extends StatelessWidget {
  const Inbox({super.key});

  @override
  Widget build(BuildContext context) => ListView(
    children: [
      for (var i = 1; i <= 5; i++)
        OpenContainer(
          closedBuilder: (context, open) =>
              ListTile(title: Text('Message $i'), onTap: open),
          openBuilder: (context, close) => Scaffold(
            appBar: AppBar(title: Text('Message $i')),
            body: const Center(child: Text('The tile grew into this page.')),
          ),
        ),
    ],
  );
}

class Starred extends StatelessWidget {
  const Starred({super.key});

  @override
  Widget build(BuildContext context) =>
      const Center(child: Text('No starred messages'));
}

class _OnboardingSteps extends StatefulWidget {
  const _OnboardingSteps({super.key});

  @override
  State<_OnboardingSteps> createState() => _OnboardingStepsState();
}

class _OnboardingStepsState extends State<_OnboardingSteps> {
  static const _steps = <(IconData, String, String)>[
    (
      Icons.touch_app,
      'Step 1 · Pick a motion pattern',
      'Choose FadeThrough for unrelated views or SharedAxis for sequential steps.',
    ),
    (
      Icons.layers,
      'Step 2 · Container transform',
      'Use OpenContainer to expand a list card directly into its detail screen.',
    ),
    (
      Icons.check_circle_outline,
      'Step 3 · Modal transitions',
      'Use showModal with FadeScaleTransitionConfiguration for dialogs.',
    ),
  ];

  int _step = 0;
  bool _reverse = false;

  void _go(int delta) {
    setState(() {
      _reverse = delta < 0;
      _step = (_step + delta).clamp(0, _steps.length - 1);
    });
  }

  @override
  Widget build(BuildContext context) {
    final (icon, title, body) = _steps[_step];
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          Expanded(
            child: PageTransitionSwitcher(
              reverse: _reverse,
              transitionBuilder: (child, primary, secondary) =>
                  SharedAxisTransition(
                    animation: primary,
                    secondaryAnimation: secondary,
                    transitionType: SharedAxisTransitionType.horizontal,
                    child: child,
                  ),
              child: Center(
                key: ValueKey(_step),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      icon,
                      size: 72,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      title,
                      style: Theme.of(context).textTheme.headlineSmall,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(body, textAlign: TextAlign.center),
                  ],
                ),
              ),
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              OutlinedButton(
                onPressed: _step > 0 ? () => _go(-1) : null,
                child: const Text('Back'),
              ),
              Text('${_step + 1} / ${_steps.length}'),
              FilledButton(
                onPressed: _step < _steps.length - 1 ? () => _go(1) : null,
                child: const Text('Next'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
