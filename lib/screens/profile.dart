import 'package:flutter/material.dart';
import '../widgets/common.dart';

class Profile extends StatelessWidget {
  const Profile({super.key});
  @override
  Widget build(BuildContext context) {
    final s = context.store;
    final user = s.user;
    return PageFrame('Profile', [
      Panel(
        Column(
          children: [
            CircleAvatar(
              radius: 48,
              backgroundImage: AssetImage(user.avatarAsset!),
            ),
            gap,
            Text(user.displayName, style: context.type.headlineMedium),
            Text(user.email),
            small,
            Text('LOCAL ACCOUNT', style: context.type.labelSmall),
          ],
        ),
      ),
      gap,
      Panel(
        Column(
          children: [
            for (final item in [
              ('Edit profile', Icons.person_outline, '/edit'),
              ('Settings', Icons.settings_outlined, '/settings'),
              ('Notifications', Icons.notifications_outlined, '/notifications'),
              ('Favorites', Icons.favorite_outline, '/favorites'),
              ('Statistics', Icons.insights, '/statistics'),
            ])
              ListTile(
                leading: Icon(item.$2, color: context.colors.primary),
                title: Text(item.$1),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.open(item.$3),
              ),
          ],
        ),
        pad: 6,
      ),
      gap,
      OutlinedButton.icon(
        icon: const Icon(Icons.logout),
        label: const Text('Sign out'),
        onPressed: () async {
          final yes = await showDialog<bool>(
            context: context,
            builder:
                (c) => AlertDialog(
                  title: const Text('Sign out?'),
                  content: const Text(
                    'Sign out of your local account? Your saved decisions remain stored securely on this device.',
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(c),
                      child: const Text('Cancel'),
                    ),
                    TextButton(
                      onPressed: () => Navigator.pop(c, true),
                      child: const Text('Sign out'),
                    ),
                  ],
                ),
          );
          if (yes != true) return;
          await s.signOut();
          if (context.mounted) context.resetTo('/login');
        },
      ),
    ], tab: 4);
  }
}

class Notifications extends StatelessWidget {
  const Notifications({super.key});
  @override
  Widget build(BuildContext context) {
    final s = context.store,
        items = context.store.decisions.where((d) => s.unread.contains(d.id));
    return PageFrame('Notifications', [
      Text('${items.length} unread', style: context.type.headlineMedium),
      small,
      const Text('Session reminders for decisions that need attention.'),
      gap,
      if (items.isEmpty) const Empty('You are all caught up.'),
      for (final item in items) ...[
        Panel(
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const BadgeIcon(Icons.notifications_active_outlined),
              gap,
              Text(item.title, style: context.type.titleLarge),
              small,
              Text(
                'Review your ${item.status.name} decision and adjust its scores.',
              ),
              small,
              Wrap(
                children: [
                  TextButton(
                    onPressed: () {
                      s.markRead(item.id);
                      context.open('/details', item.id);
                    },
                    child: const Text('Review'),
                  ),
                  TextButton(
                    onPressed: () => s.markRead(item.id),
                    child: const Text('Dismiss'),
                  ),
                ],
              ),
            ],
          ),
        ),
        gap,
      ],
      if (items.isNotEmpty)
        Primary('Mark all as read', () => s.markRead(), icon: Icons.done_all),
    ]);
  }
}

class Settings extends StatelessWidget {
  const Settings({super.key});
  @override
  Widget build(BuildContext context) {
    final s = context.store;
    return PageFrame('Settings', [
      Text('Preferences', style: context.type.headlineMedium),
      gap,
      Panel(
        Column(
          children: [
            SwitchListTile(
              value: s.dark,
              onChanged: s.setDark,
              title: const Text('Dark mode'),
              secondary: const Icon(Icons.dark_mode_outlined),
            ),
            SwitchListTile(
              value: s.alerts,
              onChanged: s.setAlerts,
              title: const Text('Unread badge'),
              secondary: const Icon(Icons.notifications_outlined),
            ),
          ],
        ),
        pad: 4,
      ),
      const Section('Manage categories'),
      Panel(
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(s.categories.join('   •   ')),
            TextButton.icon(
              icon: const Icon(Icons.add),
              label: const Text('Add category'),
              onPressed: () {
                String value = '';
                final form = GlobalKey<FormState>();
                showDialog<void>(
                  context: context,
                  builder:
                      (c) => AlertDialog(
                        title: const Text('New category'),
                        content: Form(
                          key: form,
                          child: TextFormField(
                            maxLength: 24,
                            autofocus: true,
                            onChanged: (v) => value = v.trim(),
                            validator:
                                (v) =>
                                    s.categories.any(
                                          (x) =>
                                              x.toLowerCase() ==
                                              value.toLowerCase(),
                                        )
                                        ? 'Already exists'
                                        : requiredText(v),
                          ),
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(c),
                            child: const Text('Cancel'),
                          ),
                          TextButton(
                            onPressed: () {
                              if (form.currentState!.validate()) {
                                s.addCategory(value);
                                Navigator.pop(c);
                              }
                            },
                            child: const Text('Add'),
                          ),
                        ],
                      ),
                );
              },
            ),
          ],
        ),
      ),
      const Section('Help & support'),
      Panel(
        Column(
          children: [
            for (final q in [
              (
                'How are scores calculated?',
                'Multiply each rating by its weight. Add those products and divide by the sum of weights. A score of 8 out of 10 is 80%.',
              ),
              (
                'How do I rate price?',
                'Rate affordability from 0 to 10. A more affordable option should receive a higher score.',
              ),
              (
                'Where is my data?',
                'Your account, decisions, options, criteria, and ratings are stored locally in an on-device SQLite database and persist across app restarts.',
              ),
              (
                'About Decision Maker',
                'Decision Maker 3.0 • Flutter & SQLite decision-support app. Think, compare, decide.',
              ),
            ])
              ExpansionTile(
                title: Text(q.$1),
                childrenPadding: const EdgeInsets.all(16),
                children: [Text(q.$2)],
              ),
          ],
        ),
        pad: 4,
      ),
    ]);
  }
}
