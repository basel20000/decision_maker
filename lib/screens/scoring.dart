import 'package:flutter/material.dart';
import '../models/decision.dart';
import '../utils/decision_engine.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import 'library.dart';

class Ratings extends StatefulWidget {
  const Ratings(this.id, {super.key});
  final String id;
  @override
  State<Ratings> createState() => _RatingsState();
}

class _RatingsState extends State<Ratings> {
  int selected = 0;
  Decision? working;
  bool saving = false;

  Future<void> _persist(Decision d, {required bool openResults}) async {
    if (saving) return;
    setState(() => saving = true);
    final ok = await context.store.saveDecision(d);
    if (!mounted) return;
    setState(() => saving = false);
    if (!ok) {
      context.say(context.store.errorMessage ?? 'Could not save ratings.');
      return;
    }
    if (openResults) {
      context.open('/results', d.id);
    } else {
      context.say('Ratings saved');
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = context.store;
    working ??= s.decisionById(widget.id);
    final d = working;
    if (d == null) {
      return const PageFrame('Unavailable', [Empty('Decision not found.')]);
    }
    if (d.options.isEmpty) {
      return const PageFrame('Unavailable', [Empty('No options to rate.')]);
    }
    final safeIndex = selected.clamp(0, d.options.length - 1);
    final option = d.options[safeIndex];
    final scores = DecisionEngine.calculateScores(d);
    return PageFrame(
      'Compare options',
      [
        Text(d.title, style: context.type.headlineMedium),
        small,
        const Text(
          'Rate each option from 0 to 10. Higher is better, including affordability.',
        ),
        gap,
        Wrap(
          spacing: 6,
          children: [
            for (int i = 0; i < d.options.length; i++)
              ChoiceChip(
                showCheckmark: false,
                label: Text(d.options[i].name),
                selected: i == safeIndex,
                onSelected: (_) => setState(() => selected = i),
              ),
          ],
        ),
        gap,
        Panel(
          Column(
            children: [
              for (final c in d.criteria) ...[
                Row(
                  children: [
                    Expanded(
                      child: Text(c.name, style: context.type.titleMedium),
                    ),
                    Text(
                      '${d.ratingFor(c.id, option.id).toStringAsFixed(1)} / 10',
                      style: context.type.titleMedium!.copyWith(
                        color: context.colors.primary,
                      ),
                    ),
                  ],
                ),
                Slider(
                  value: d.ratingFor(c.id, option.id),
                  max: 10,
                  divisions: 20,
                  onChanged: (v) {
                    // Copy only the edited row so Back can discard unsaved changes.
                    final row = {...?d.ratings[c.id], option.id: v};
                    setState(
                      () =>
                          working = d.copyWith(
                            ratings: {...d.ratings, c.id: row},
                          ),
                    );
                  },
                ),
              ],
            ],
          ),
        ),
        const Section('Live scores'),
        Panel(
          Column(
            children: [
              for (final o in d.options)
                Meter(
                  o.name,
                  (scores[o.id] ?? 0) / 10,
                  index: d.options.indexOf(o),
                ),
            ],
          ),
        ),
        gap,
        TextButton(
          onPressed: saving ? null : () => _persist(d, openResults: false),
          child: const Text('Save ratings'),
        ),
      ],
      footer: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
          child: Primary(
            saving ? 'Saving...' : 'View results',
            () {
              if (!saving) _persist(d, openResults: true);
            },
          ),
        ),
      ),
    );
  }
}

class Results extends StatelessWidget {
  const Results(this.id, {super.key});
  final String id;
  @override
  Widget build(BuildContext context) {
    final s = context.store, d = s.decisionById(id);
    if (d == null) {
      return const PageFrame('Unavailable', [Empty('No result found.')]);
    }
    final result = DecisionEngine.buildResult(d);
    final order = result.rankedOptionIds;
    if (order.isEmpty) {
      return const PageFrame('Unavailable', [Empty('No options to rank.')]);
    }
    final first = order.first;
    String label(String key) => d.options.firstWhere((o) => o.id == key).name;
    final lead =
        order.length >= 2
            ? ((result.scores[first] ?? 0) - (result.scores[order[1]] ?? 0)) *
                10
            : 0.0;
    final factors =
        d.criteria.toList()..sort(
          (a, b) => (b.weight * d.ratingFor(b.id, first)).compareTo(
            a.weight * d.ratingFor(a.id, first),
          ),
        );
    final topFactor =
        factors.isNotEmpty ? factors.first.name : 'overall criteria';
    return PageFrame('Comparison results', [
      Panel(
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(
              Icons.emoji_events_rounded,
              size: 42,
              color: InkColors.mint,
            ),
            gap,
            Text(
              result.winnerIds.length == 1 ? 'BEST MATCH' : 'JOINT BEST MATCH',
              style: context.type.labelSmall!.copyWith(color: InkColors.mint),
            ),
            small,
            Text(
              bestName(d),
              style: context.type.headlineMedium!.copyWith(
                color: InkColors.white,
              ),
            ),
            small,
            Text(
              '${((result.scores[first] ?? 0) * 10).toStringAsFixed(1)}%',
              style: context.type.headlineLarge!.copyWith(
                color: InkColors.white,
              ),
            ),
          ],
        ),
        hero: true,
        pad: 22,
      ),
      const Section('Full ranking'),
      Panel(
        Column(
          children: [
            for (final key in order)
              Meter(
                label(key),
                (result.scores[key] ?? 0) / 10,
                index: order.indexOf(key),
              ),
          ],
        ),
      ),
      const Section('What made the difference?'),
      Panel(
        Text(
          result.winnerIds.length > 1
              ? 'Equal weighted scores. Adjust your ratings or weights to explore a different outcome.'
              : order.length < 2
              ? '${label(first)} is the only option in this comparison.'
              : '${label(first)} leads by ${lead.toStringAsFixed(1)} percentage points. Its largest weighted contribution comes from $topFactor.',
        ),
      ),
      const Section('Detailed breakdown'),
      Panel(
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            columnSpacing: 24,
            horizontalMargin: 4,
            columns: [
              const DataColumn(label: Text('Criterion')),
              for (final key in order) DataColumn(label: Text(label(key))),
            ],
            rows: [
              for (final c in d.criteria)
                DataRow(
                  cells: [
                    DataCell(Text(c.name)),
                    for (final key in order)
                      DataCell(Text(d.ratingFor(c.id, key).toStringAsFixed(1))),
                  ],
                ),
            ],
          ),
        ),
      ),
      gap,
      Primary(
        d.status == DecisionStatus.completed
            ? 'Back to home'
            : 'Complete decision',
        () async {
          if (d.status != DecisionStatus.completed) {
            final ok = await s.markCompleted(id);
            if (!context.mounted) return;
            if (!ok) {
              context.say(s.errorMessage ?? 'Could not complete decision.');
              return;
            }
          }
          if (context.mounted) context.resetTo('/home');
        },
        icon: Icons.check_circle_outline,
      ),
    ]);
  }
}
