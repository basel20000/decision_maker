import 'package:flutter/material.dart';
import '../widgets/common.dart';
import '../theme/app_theme.dart';
import '../data/samples.dart';

class Splash extends StatefulWidget {
  const Splash({super.key});
  @override
  State<Splash> createState() => _SplashState();
}

class _SplashState extends State<Splash> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 1600), () {
      if (!mounted) return;
      final next = context.store.hasPersistedSession ? '/home' : '/organize';
      Navigator.pushReplacementNamed(context, next);
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Container(
      decoration: const BoxDecoration(gradient: InkColors.hero),
      child: Center(
        child: TweenAnimationBuilder<double>(
          duration: const Duration(milliseconds: 700),
          tween: Tween(begin: .72, end: 1),
          curve: Curves.easeOutCubic,
          builder: (_, v, child) => Transform.scale(scale: v, child: child),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(32),
                child: Image.asset(
                  '${art}logo_mark.png',
                  width: 108,
                  height: 108,
                  fit: BoxFit.cover,
                ),
              ),
              gap,
              Text(
                'Decision Maker',
                style: context.type.headlineLarge!.copyWith(
                  color: InkColors.white,
                ),
              ),
              small,
              Text(
                'THINK   /   COMPARE   /   DECIDE',
                style: context.type.labelSmall!.copyWith(color: InkColors.mint),
              ),
              const SizedBox(height: 40),
              const SizedBox(
                width: 100,
                child: LinearProgressIndicator(color: InkColors.mint),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class Walkthrough extends StatefulWidget {
  const Walkthrough(this.step, {super.key});
  final int step;
  @override
  State<Walkthrough> createState() => _WalkthroughState();
}

class _WalkthroughState extends State<Walkthrough> {
  @override
  Widget build(BuildContext context) {
    final s = context.store, i = widget.step;
    final example = samples()[s.example];
    final a = example.options[0], b = example.options[1];
    final first = example.criteria[0], second = example.criteria[1];
    // A two-criterion example makes the trade-off visible.
    double score(String id) =>
        (example.ratingFor(first.id, id) * s.priority +
            example.ratingFor(second.id, id) * (100 - s.priority)) /
        1000;
    final winner =
        (score(a.id) - score(b.id)).abs() < .000001
            ? 'Both options tie'
            : score(a.id) > score(b.id)
            ? a.name
            : b.name;
    return PageFrame(
      'Decision Maker',
      [
        Row(
          children: [
            for (int k = 0; k < 3; k++)
              Expanded(
                child: Container(
                  height: 5,
                  margin: const EdgeInsets.only(right: 5),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    color:
                        k <= i
                            ? context.colors.primary
                            : context.colors.outlineVariant,
                  ),
                ),
              ),
          ],
        ),
        gap,
        Image.asset(
          '${art}onboarding_${['organize', 'compare', 'confidence'][i]}.png',
          height: MediaQuery.sizeOf(context).height * .29,
          fit: BoxFit.contain,
        ),
        gap,
        Text('0${i + 1}   /   03', style: context.type.labelSmall),
        small,
        Text(
          [
            'Organize your decisions',
            'Compare your options',
            'Choose with confidence',
          ][i],
          style: context.type.headlineLarge,
        ),
        small,
        Text(
          [
            'Pick a sample decision to try. You can change your choice later.',
            'Move the slider to tell us which priority matters more.',
            'Your two priorities give this result. Go back to try a different balance.',
          ][i],
        ),
        gap,
        if (i == 0)
          Wrap(
            spacing: 8,
            children: [
              for (int k = 0; k < 3; k++)
                ChoiceChip(
                  label: Text(samples()[k].category),
                  selected: s.example == k,
                  onSelected: (_) => setState(() => s.example = k),
                ),
            ],
          ),
        if (i == 1)
          Panel(
            Column(
              children: [
                Text(example.title, style: context.type.titleMedium),
                gap,
                Text('${first.name}  ${s.priority.round()}%'),
                Slider(
                  value: s.priority,
                  max: 100,
                  divisions: 20,
                  onChanged: (v) => setState(() => s.priority = v),
                ),
                Text('${second.name}  ${100 - s.priority.round()}%'),
              ],
            ),
          ),
        if (i == 2)
          Panel(
            Column(
              children: [
                Text(winner, style: context.type.titleLarge),
                Meter(a.name, score(a.id)),
                Meter(b.name, score(b.id), index: 1),
              ],
            ),
          ),
        gap,
        Primary(
          i == 2 ? 'Get started' : 'Next',
          () => context.open(['/priorities', '/preview', '/login'][i]),
        ),
      ],
      actions: [
        TextButton(
          onPressed: () => context.resetTo('/login'),
          child: const Text('Skip'),
        ),
      ],
    );
  }
}
