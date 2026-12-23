import 'package:flutter/material.dart';
import '../widgets/common.dart';
import '../data/samples.dart';
import '../models/decision.dart';
import '../utils/date_text.dart';
import '../utils/decision_engine.dart';

class Decisions extends StatefulWidget {
  const Decisions({super.key});
  @override
  State<Decisions> createState() => _DecisionsState();
}

class _DecisionsState extends State<Decisions> {
  String query = '', filter = 'All';
  @override
  Widget build(BuildContext context) {
    final list = context.store.decisions.where(
      (d) =>
          (filter == 'All' || d.status.name == filter.toLowerCase()) &&
          d.title.toLowerCase().contains(query.toLowerCase()),
    );
    return PageFrame(
      'My decisions',
      [
        TextField(
          decoration: const InputDecoration(
            hintText: 'Find a decision',
            prefixIcon: Icon(Icons.search),
          ),
          onChanged: (v) => setState(() => query = v),
        ),
        gap,
        Wrap(
          spacing: 6,
          children: [
            for (final f in ['All', 'Draft', 'Active', 'Completed'])
              ChoiceChip(
                showCheckmark: false,
                label: Text(f),
                selected: filter == f,
                onSelected: (_) => setState(() => filter = f),
              ),
          ],
        ),
        gap,
        if (list.isEmpty)
          const Empty('No matching decisions. Try another filter.'),
        for (final d in list)
          DecisionTile(d, caption: '${d.category}  •  ${d.status.name}'),
      ],
      tab: 1,
      actions: [
        IconButton(
          tooltip: 'Create',
          onPressed: () => context.open('/create'),
          icon: const Icon(Icons.add_circle_outline),
        ),
      ],
    );
  }
}

class CompareHub extends StatelessWidget {
  const CompareHub({super.key});
  @override
  Widget build(BuildContext context) {
    final all = context.store.decisions;
    return PageFrame('Compare', [
      Text('Pick a decision', style: context.type.headlineMedium),
      small,
      const Text(
        'Open a scorecard to rate your options and see the ranking change.',
      ),
      gap,
      Primary(
        'Start a new comparison',
        () => context.open('/create'),
        icon: Icons.add,
      ),
      const Section('Ready to rate'),
      if (all.isEmpty) const Empty('No scorecards yet.'),
      for (final d in all)
        DecisionTile(
          d,
          route: '/rate',
          caption:
              '${d.options.length} options  ×  ${d.criteria.length} criteria',
        ),
    ], tab: 2);
  }
}

class History extends StatefulWidget {
  const History({super.key});
  @override
  State<History> createState() => _HistoryState();
}

class _HistoryState extends State<History> {
  bool newest = true;
  @override
  Widget build(BuildContext context) {
    final list =
        context.store.decisions
            .where((d) => d.status == DecisionStatus.completed)
            .toList()
          ..sort(
            (a, b) => a.updatedAt.compareTo(b.updatedAt) * (newest ? -1 : 1),
          );
    return PageFrame('Decision history', [
      Text('Completed comparisons', style: context.type.headlineMedium),
      small,
      Align(
        alignment: Alignment.centerLeft,
        child: ActionChip(
          avatar: const Icon(Icons.swap_vert),
          label: Text(newest ? 'Newest first' : 'Oldest first'),
          onPressed: () => setState(() => newest = !newest),
        ),
      ),
      gap,
      if (list.isEmpty) const Empty('Complete a comparison to see it here.'),
      for (final d in list)
        DecisionTile(
          d,
          route: '/results',
          caption: '${shortDate(d.updatedAt)}  •  ${bestName(d)}',
        ),
    ], tab: 3);
  }
}

String bestName(Decision d) {
  final ids = DecisionEngine.buildResult(d).winnerIds;
  return d.options
      .where((o) => ids.contains(o.id))
      .map((o) => o.name)
      .join(' + ');
}

class Favorites extends StatelessWidget {
  const Favorites({super.key});
  @override
  Widget build(BuildContext context) {
    final s = context.store;
    final list = s.decisions.where((d) => s.favorites.contains(d.id));
    return PageFrame('Favorites', [
      Text('Your shortlist', style: context.type.headlineMedium),
      small,
      const Text('Tap a heart to remove an item from this list.'),
      gap,
      if (list.isEmpty)
        const Empty('Use the heart in decision details to add a favorite.'),
      for (final d in list)
        Row(
          children: [
            Expanded(child: DecisionTile(d)),
            IconButton(
              tooltip: 'Remove favorite',
              onPressed: () => s.toggleStar(d.id),
              icon: Icon(Icons.favorite, color: context.colors.primary),
            ),
          ],
        ),
    ]);
  }
}

class Templates extends StatelessWidget {
  const Templates({super.key});
  @override
  Widget build(BuildContext context) => PageFrame('Templates', [
    Text('Start with a blueprint', style: context.type.headlineMedium),
    small,
    const Text(
      'Adapt the options and weights. Your original decisions stay unchanged.',
    ),
    gap,
    for (final d in samples()) ...[
      Panel(
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                BadgeIcon(categoryIcon(d.category)),
                space,
                Expanded(child: Text(d.title, style: context.type.titleLarge)),
              ],
            ),
            gap,
            Text(d.criteria.map((c) => c.name).join('  •  ')),
            small,
            TextButton.icon(
              onPressed: () => context.open('/create', d),
              icon: const Icon(Icons.add),
              label: const Text('Use template'),
            ),
          ],
        ),
      ),
      gap,
    ],
  ]);
}

class Details extends StatelessWidget {
  const Details(this.id, {super.key});
  final String id;
  @override
  Widget build(BuildContext context) {
    final s = context.store, d = s.decisionById(id);
    if (d == null)
      return const PageFrame('Unavailable', [
        Empty('This decision no longer exists.'),
      ]);
    return PageFrame(
      'Decision details',
      [
        Text(
          '${d.category}  /  ${d.status.name}'.toUpperCase(),
          style: context.type.labelSmall,
        ),
        small,
        Text(d.title, style: context.type.headlineLarge),
        small,
        Text(d.description),
        gap,
        Primary(
          'Compare options',
          () => context.open('/rate', id),
          icon: Icons.tune,
        ),
        small,
        OutlinedButton(
          onPressed: () => context.open('/create', id),
          child: const Text('Edit decision'),
        ),
        const Section('Options'),
        for (final o in d.options)
          ListTile(
            leading: const Icon(Icons.check_circle_outline),
            title: Text(o.name),
          ),
        const Section('Criteria & weights'),
        Panel(
          Column(
            children: [
              for (final c in d.criteria)
                Meter(
                  c.name,
                  () {
                    final total = d.criteria.fold<double>(
                      0,
                      (a, b) => a + b.weight,
                    );
                    return total > 0 ? c.weight / total : 0.0;
                  }(),
                  index: d.criteria.indexOf(c),
                ),
            ],
          ),
        ),
        gap,
        TextButton.icon(
          onPressed: () async {
            final yes = await showDialog<bool>(
              context: context,
              builder:
                  (c) => AlertDialog(
                    title: const Text('Delete this decision?'),
                    content: Text(d.title),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(c, false),
                        child: const Text('Cancel'),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(c, true),
                        child: const Text('Delete'),
                      ),
                    ],
                  ),
            );
            if (yes == true && context.mounted) {
              final ok = await s.deleteDecision(id);
              if (!context.mounted) return;
              if (ok) {
                Navigator.pop(context);
              } else {
                context.say(s.errorMessage ?? 'Could not delete decision.');
              }
            }
          },
          icon: const Icon(Icons.delete_outline),
          label: const Text('Delete decision'),
        ),
      ],
      actions: [
        IconButton(
          tooltip: 'Toggle favorite',
          onPressed: () => s.toggleStar(id),
          icon: Icon(
            s.favorites.contains(id) ? Icons.favorite : Icons.favorite_outline,
            color: context.colors.primary,
          ),
        ),
      ],
    );
  }
}
