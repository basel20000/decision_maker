import 'package:flutter/material.dart';
import '../widgets/common.dart';
import '../theme/app_theme.dart';
import '../models/decision.dart';

class Dashboard extends StatelessWidget {
  const Dashboard({super.key});
  @override
  Widget build(BuildContext context) {
    final s = context.store;
    final all =
        s.decisions.toList()
          ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return PageFrame(
      'Decision Maker',
      [
        Panel(
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'YOUR WORKSPACE',
                style: context.type.labelSmall!.copyWith(color: InkColors.mint),
              ),
              small,
              Text(
                'Hi, ${s.user.displayName.split(' ').first}',
                style: context.type.headlineLarge!.copyWith(
                  color: InkColors.white,
                ),
              ),
              small,
              Text(
                'What would you like to decide?',
                style: context.type.bodyLarge!.copyWith(color: InkColors.white),
              ),
              gap,
              FilledButton.tonalIcon(
                onPressed: () => context.open('/create'),
                icon: const Icon(Icons.add),
                label: const Text('New decision'),
              ),
            ],
          ),
          hero: true,
          pad: 22,
        ),
        gap,
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: 4,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisExtent: 94,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
          ),
          itemBuilder:
              (_, i) => Panel(
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      [
                        Icons.folder_open,
                        Icons.dashboard_customize_outlined,
                        Icons.insights,
                        Icons.favorite_outline,
                      ][i],
                      color: InkColors.accents[i],
                    ),
                    small,
                    Flexible(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          [
                            'My decisions',
                            'Templates',
                            'Statistics',
                            'Favorites',
                          ][i],
                          style: context.type.titleMedium,
                        ),
                      ),
                    ),
                  ],
                ),
                tap:
                    () => context.open(
                      [
                        '/decisions',
                        '/templates',
                        '/statistics',
                        '/favorites',
                      ][i],
                    ),
              ),
        ),
        Section(
          'Recent decisions',
          link: 'View all',
          tap: () => context.open('/decisions'),
        ),
        if (all.isEmpty) const Empty('Start your first comparison.'),
        for (final d in all.take(3)) DecisionTile(d),
      ],
      tab: 0,
      actions: [
        IconButton(
          tooltip: 'Notifications',
          onPressed: () => context.open('/notifications'),
          icon: Badge(
            isLabelVisible: s.alerts && s.unread.isNotEmpty,
            child: const Icon(Icons.notifications_outlined),
          ),
        ),
        IconButton(
          tooltip: 'My profile',
          onPressed: () => context.open('/profile'),
          icon: CircleAvatar(backgroundImage: AssetImage(s.user.avatarAsset!)),
        ),
      ],
    );
  }
}

class Statistics extends StatelessWidget {
  const Statistics({super.key});
  @override
  Widget build(BuildContext context) {
    final all = context.store.decisions;
    final done = all.where((d) => d.status == DecisionStatus.completed).length;
    final categories = all.map((d) => d.category).toSet();
    return PageFrame('Statistics', [
      if (all.isEmpty)
        const Empty('Save a decision to see your progress.')
      else ...[
        Panel(
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'COMPLETION RATE',
                style: context.type.labelSmall!.copyWith(color: InkColors.mint),
              ),
              small,
              Text(
                '${(100 * done / all.length).round()}%',
                style: context.type.headlineLarge!.copyWith(
                  color: InkColors.white,
                ),
              ),
              small,
              Text(
                '$done of ${all.length} decisions completed',
                style: context.type.bodyLarge!.copyWith(color: InkColors.white),
              ),
              gap,
              LinearProgressIndicator(
                value: done / all.length,
                color: InkColors.mint,
                minHeight: 8,
                borderRadius: BorderRadius.circular(12),
              ),
            ],
          ),
          hero: true,
          pad: 22,
        ),
        const Section('By category'),
        Panel(
          Column(
            children: [
              for (final c in categories)
                Meter(
                  c,
                  all.where((d) => d.category == c).length / all.length,
                  index: categories.toList().indexOf(c),
                ),
            ],
          ),
        ),
        const Section('By status'),
        Panel(
          Column(
            children: [
              for (final status in DecisionStatus.values)
                ListTile(
                  title: Text(status.name.toUpperCase()),
                  trailing: Text(
                    all.where((d) => d.status == status).length.toString(),
                    style: context.type.titleLarge,
                  ),
                ),
            ],
          ),
        ),
      ],
    ]);
  }
}
