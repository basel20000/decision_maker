import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../models/decision.dart';
import '../state/app_state.dart';
import '../utils/date_text.dart';

extension Design on BuildContext {
  TextTheme get type => Theme.of(this).textTheme;
  ColorScheme get colors => Theme.of(this).colorScheme;
  AppState get store => AppStateScope.of(this);
  void open(String name, [Object? data]) =>
      Navigator.pushNamed(this, name, arguments: data);
  void resetTo(String name) =>
      Navigator.pushNamedAndRemoveUntil(this, name, (_) => false);
  void say(String message) =>
      ScaffoldMessenger.of(this)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(message)));
}

const gap = SizedBox(height: 16);
const small = SizedBox(height: 8);
const space = SizedBox(width: 12);
const art = 'assets/illustrations/';
const tabs = ['/home', '/decisions', '/compare', '/history', '/profile'];
const labels = ['Home', 'Decisions', 'Compare', 'History', 'Profile'];
const symbols = [
  Icons.home_rounded,
  Icons.folder_copy_outlined,
  Icons.tune_rounded,
  Icons.history,
  Icons.person_outline,
];

class PageFrame extends StatelessWidget {
  const PageFrame(
    this.title,
    this.children, {
    super.key,
    this.tab,
    this.actions = const [],
    this.footer,
  });
  final String title;
  final List<Widget> children, actions;
  final int? tab;
  final Widget? footer;
  @override
  Widget build(BuildContext context) {
    final nav = Navigator.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(title), actions: actions),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
              itemCount: children.length,
              itemBuilder: (_, i) => children[i],
            ),
          ),
        ),
      ),
      bottomNavigationBar:
          tab == null
              ? footer
              : NavigationBar(
                selectedIndex: tab!,
                destinations: [
                  for (int i = 0; i < 5; i++)
                    NavigationDestination(
                      icon: Icon(symbols[i]),
                      label: labels[i],
                    ),
                ],
                onDestinationSelected: (i) {
                  if (i == tab) return;
                  if (i == 0) {
                    nav.popUntil((r) => r.isFirst);
                  } else if (tab == 0) {
                    context.open(tabs[i]);
                  } else {
                    nav.pushReplacementNamed(tabs[i]);
                  }
                },
              ),
    );
  }
}

class Panel extends StatelessWidget {
  const Panel(
    this.child, {
    super.key,
    this.tap,
    this.hero = false,
    this.pad = 16,
  });
  final Widget child;
  final VoidCallback? tap;
  final bool hero;
  final double pad;
  @override
  Widget build(BuildContext context) => Material(
    color: context.colors.surface,
    borderRadius: BorderRadius.circular(22),
    clipBehavior: Clip.antiAlias,
    child: Ink(
      decoration: BoxDecoration(
        gradient: hero ? InkColors.hero : null,
        borderRadius: BorderRadius.circular(22),
        border: hero ? null : Border.all(color: context.colors.outlineVariant),
      ),
      child: InkWell(
        onTap: tap,
        child: Padding(padding: EdgeInsets.all(pad), child: child),
      ),
    ),
  );
}

class Primary extends StatelessWidget {
  const Primary(
    this.text,
    this.tap, {
    super.key,
    this.icon = Icons.arrow_forward_rounded,
  });
  final String text;
  final VoidCallback? tap;
  final IconData icon;
  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity,
    child: FilledButton.icon(
      onPressed: tap,
      icon: Icon(icon, size: 20),
      label: Text(text),
    ),
  );
}

class Section extends StatelessWidget {
  const Section(this.text, {super.key, this.link, this.tap});
  final String text;
  final String? link;
  final VoidCallback? tap;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 18, bottom: 10),
    child: Row(
      children: [
        Expanded(child: Text(text, style: context.type.titleLarge)),
        if (link != null) TextButton(onPressed: tap, child: Text(link!)),
      ],
    ),
  );
}

class BadgeIcon extends StatelessWidget {
  const BadgeIcon(this.icon, {super.key, this.index = 0});
  final IconData icon;
  final int index;
  @override
  Widget build(BuildContext context) {
    final c = InkColors.accents[index % 4];
    return Container(
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: c.withValues(alpha: .12),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Icon(icon, color: c),
    );
  }
}

IconData categoryIcon(String category) => switch (category) {
  'Technology' => Icons.laptop_mac,
  'Education' => Icons.school_outlined,
  'Career' => Icons.work_outline,
  'Travel' => Icons.flight_takeoff,
  'Home' => Icons.cottage_outlined,
  _ => Icons.lightbulb_outline,
};

class DecisionTile extends StatelessWidget {
  const DecisionTile(
    this.item, {
    super.key,
    this.route = '/details',
    this.caption,
  });
  final Decision item;
  final String route;
  final String? caption;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Panel(
      Row(
        children: [
          BadgeIcon(categoryIcon(item.category), index: item.category.length),
          space,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.title, style: context.type.titleMedium),
                Text(
                  caption ??
                      '${item.options.length} options  •  ${relativeDate(item.updatedAt)}',
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right),
        ],
      ),
      tap: () => context.open(route, item.id),
    ),
  );
}

class Meter extends StatelessWidget {
  const Meter(this.label, this.value, {super.key, this.index = 0});
  final String label;
  final double value;
  final int index;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Column(
      children: [
        Row(
          children: [
            Expanded(child: Text(label, style: context.type.titleMedium)),
            Text('${(value * 100).round()}%', style: context.type.titleMedium),
          ],
        ),
        small,
        LinearProgressIndicator(
          value: value.clamp(0, 1),
          minHeight: 8,
          borderRadius: BorderRadius.circular(10),
          color: InkColors.accents[index % 4],
          backgroundColor: context.colors.outlineVariant,
        ),
      ],
    ),
  );
}

class Empty extends StatelessWidget {
  const Empty(this.message, {super.key});
  final String message;
  @override
  Widget build(BuildContext context) => Panel(
    Column(
      children: [
        const BadgeIcon(Icons.inbox_outlined),
        gap,
        Text(message, textAlign: TextAlign.center),
        small,
        TextButton(
          onPressed: () => context.open('/create'),
          child: const Text('Create a decision'),
        ),
      ],
    ),
  );
}

String? requiredText(String? v) =>
    v == null || v.trim().isEmpty ? 'Enter a value' : null;
String? emailCheck(String? v) =>
    RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v?.trim() ?? '')
        ? null
        : 'Enter a valid email address';
