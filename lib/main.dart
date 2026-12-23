import 'package:flutter/material.dart';
import 'state/app_state.dart';
import 'theme/app_theme.dart';
import 'screens/welcome.dart';
import 'screens/account.dart';
import 'screens/dashboard.dart';
import 'screens/library.dart';
import 'screens/editor.dart';
import 'screens/scoring.dart';
import 'screens/profile.dart';
import 'widgets/common.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final state = await AppState.initialize();
  runApp(AppStateScope(notifier: state, child: const DecisionMaker()));
}

class DecisionMaker extends StatelessWidget {
  const DecisionMaker({super.key, this.start = '/', this.data});
  final String start;
  final Object? data;
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Decision Maker',
    debugShowCheckedModeBanner: false,
    theme: appTheme(false),
    darkTheme: appTheme(true),
    themeMode: context.store.dark ? ThemeMode.dark : ThemeMode.light,
    onGenerateInitialRoutes:
        (_) => [route(RouteSettings(name: start, arguments: data))],
    onGenerateRoute: route,
  );
}

// Keep every destination and its input in one place.
Route<void> route(RouteSettings settings) {
  final arg = settings.arguments;
  final screen = switch (settings.name) {
    '/' => const Splash(),
    '/organize' => const Walkthrough(0),
    '/priorities' => const Walkthrough(1),
    '/preview' => const Walkthrough(2),
    '/signup' => const AccountForm('signup'),
    '/login' => const AccountForm('login'),
    '/reset' => const AccountForm('reset'),
    '/home' => const Dashboard(),
    '/create' => Editor(arg),
    '/rate' => Ratings(arg as String),
    '/results' => Results(arg as String),
    '/history' => const History(),
    '/profile' => const Profile(),
    '/decisions' => const Decisions(),
    '/compare' => const CompareHub(),
    '/details' => Details(arg as String),
    '/templates' => const Templates(),
    '/favorites' => const Favorites(),
    '/statistics' => const Statistics(),
    '/edit' => const AccountForm('edit'),
    '/notifications' => const Notifications(),
    '/settings' => const Settings(),
    _ => const PageFrame('Page unavailable', [
      Empty('This page is no longer available.'),
    ]),
  };
  return MaterialPageRoute<void>(settings: settings, builder: (_) => screen);
}
