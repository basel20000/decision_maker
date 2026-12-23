import 'package:flutter/material.dart';
import '../models/decision.dart';
import '../models/criterion.dart';
import '../models/decision_option.dart';
import '../widgets/common.dart';
import '../utils/decision_validator.dart';

class Editor extends StatefulWidget {
  const Editor(this.input, {super.key});
  final Object? input;
  @override
  State<Editor> createState() => _EditorState();
}

class _EditorState extends State<Editor> {
  final key = GlobalKey<FormState>();
  String title = '', description = '', category = 'Technology';
  List<DecisionOption> options = [];
  List<Criterion> criteria = [];
  Decision? original;
  int serial = 0;
  bool loaded = false;
  bool saving = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (loaded) return;
    loaded = true;
    // A template is copied, while a stored ID opens edit mode.
    final arg = widget.input;
    if (arg is String) original = context.store.decisionById(arg);
    final seed = arg is Decision ? arg : original;
    title = seed?.title ?? '';
    description = seed?.description ?? '';
    category = seed?.category ?? category;
    if (!context.store.categories.contains(category)) {
      category = context.store.categories.first;
    }
    options =
        seed?.options.toList() ??
        [
          const DecisionOption(id: 'o1', name: ''),
          const DecisionOption(id: 'o2', name: ''),
        ];
    criteria =
        seed?.criteria.toList() ??
        [
          const Criterion(id: 'c1', name: 'Price', weight: 40),
          const Criterion(id: 'c2', name: 'Performance', weight: 60),
        ];
  }

  String newId() => '${DateTime.now().microsecondsSinceEpoch}-${serial++}';

  Future<void> save(bool draft) async {
    if (saving) return;
    if (!key.currentState!.validate()) {
      context.say('Complete the highlighted fields.');
      return;
    }
    if (options.map((o) => o.name.toLowerCase()).toSet().length !=
            options.length ||
        criteria.map((c) => c.name.toLowerCase()).toSet().length !=
            criteria.length) {
      context.say('Use unique option and criterion names.');
      return;
    }
    final now = DateTime.now();
    final d = Decision(
      id: original?.id ?? newId(),
      title: title.trim(),
      description: description.trim(),
      category: category,
      options: options.toList(),
      criteria: criteria.toList(),
      ratings: {
        for (final c in criteria)
          c.id: {
            for (final o in options)
              o.id: original?.ratings[c.id]?[o.id] ?? 5.0,
          },
      },
      status: draft ? DecisionStatus.draft : DecisionStatus.active,
      createdAt: original?.createdAt ?? now,
      updatedAt: now,
    );
    final error = DecisionValidator.validateStructure(d);
    if (error != null) {
      context.say(error);
      return;
    }
    setState(() => saving = true);
    ScaffoldMessenger.of(context).clearSnackBars();
    final ok = await context.store.saveDecision(d);
    if (!mounted) return;
    setState(() => saving = false);
    if (!ok) {
      context.say(context.store.errorMessage ?? 'Could not save decision.');
      return;
    }
    if (draft) {
      context.say('Draft saved in My decisions');
      Navigator.pop(context);
    } else {
      Navigator.pushReplacementNamed(context, '/rate', arguments: d.id);
    }
  }

  @override
  Widget build(
    BuildContext context,
  ) => PageFrame(original == null ? 'New decision' : 'Edit decision', [
    Form(
      key: key,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('01   /   DETAILS', style: context.type.labelSmall),
          gap,
          TextFormField(
            initialValue: title,
            validator: requiredText,
            onChanged: (v) => title = v,
            decoration: const InputDecoration(
              labelText: 'Decision title',
              hintText: 'Which laptop should I buy?',
            ),
          ),
          gap,
          TextFormField(
            initialValue: description,
            maxLines: 2,
            onChanged: (v) => description = v,
            decoration: const InputDecoration(labelText: 'Notes (optional)'),
          ),
          gap,
          DropdownButtonFormField<String>(
            value: category,
            isExpanded: true,
            decoration: const InputDecoration(labelText: 'Category'),
            items: [
              for (final c in context.store.categories)
                DropdownMenuItem(value: c, child: Text(c)),
            ],
            onChanged: (v) => setState(() => category = v!),
          ),
          Section(
            'Options',
            link: '+ Add option',
            tap:
                () => setState(
                  () => options.add(DecisionOption(id: newId(), name: '')),
                ),
          ),
          for (int i = 0; i < options.length; i++)
            Padding(
              key: ValueKey(options[i].id),
              padding: const EdgeInsets.only(bottom: 12),
              child: TextFormField(
                initialValue: options[i].name,
                validator: requiredText,
                onChanged:
                    (v) => options[i] = options[i].copyWith(name: v.trim()),
                decoration: InputDecoration(
                  labelText: 'Option ${i + 1}',
                  suffixIcon:
                      options.length <= 2
                          ? null
                          : IconButton(
                            tooltip: 'Remove option',
                            onPressed:
                                () => setState(() => options.removeAt(i)),
                            icon: const Icon(Icons.close),
                          ),
                ),
              ),
            ),
          Section(
            'Criteria',
            link: '+ Add criterion',
            tap:
                () => setState(
                  () => criteria.add(
                    Criterion(id: newId(), name: '', weight: 20),
                  ),
                ),
          ),
          const Text('Weights are relative. The app divides by their total.'),
          gap,
          for (int i = 0; i < criteria.length; i++)
            Padding(
              key: ValueKey(criteria[i].id),
              padding: const EdgeInsets.only(bottom: 12),
              child: Panel(
                Column(
                  children: [
                    TextFormField(
                      initialValue: criteria[i].name,
                      validator: requiredText,
                      onChanged:
                          (v) =>
                              criteria[i] = criteria[i].copyWith(
                                name: v.trim(),
                              ),
                      decoration: InputDecoration(
                        labelText: 'Criterion ${i + 1}',
                        suffixIcon:
                            criteria.length == 1
                                ? null
                                : IconButton(
                                  tooltip: 'Remove criterion',
                                  onPressed:
                                      () =>
                                          setState(() => criteria.removeAt(i)),
                                  icon: const Icon(Icons.close),
                                ),
                      ),
                    ),
                    Row(
                      children: [
                        const Text('Weight'),
                        Expanded(
                          child: Slider(
                            value: criteria[i].weight,
                            max: 100,
                            divisions: 100,
                            onChanged:
                                (v) => setState(
                                  () =>
                                      criteria[i] = criteria[i].copyWith(
                                        weight: v,
                                      ),
                                ),
                          ),
                        ),
                        Text(criteria[i].weight.toStringAsFixed(0)),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          gap,
          if (saving)
            const Center(child: CircularProgressIndicator())
          else ...[
            Primary('Save & compare', () => save(false)),
            TextButton(
              onPressed: () => save(true),
              child: const Text('Save draft'),
            ),
          ],
        ],
      ),
    ),
  ]);
}
