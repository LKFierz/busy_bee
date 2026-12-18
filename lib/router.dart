import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'features/books/reader_screen.dart';
import 'features/explore/explore_screen.dart';
import 'features/learning/learning_repository.dart';
import 'features/learning/my_learning_screen.dart';
import 'features/learning/practice_screen.dart';
import 'features/settings/settings_screen.dart';
import 'features/theory/theory_screen.dart';
import 'features/theory/topic_screen.dart';

/// One router per app instance (the app is rebuilt after a backup restore).
final routerProvider = Provider<GoRouter>((ref) {
  final rootKey = GlobalKey<NavigatorState>();
  return GoRouter(
    navigatorKey: rootKey,
    initialLocation: '/explore',
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => HomeShell(shell: shell),
        branches: [
          StatefulShellBranch(
            routes: [GoRoute(path: '/explore', builder: (context, state) => const ExploreScreen())],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/theory',
                builder: (context, state) => const TheoryScreen(),
                routes: [
                  GoRoute(
                    path: ':topicId',
                    builder: (context, state) {
                      final id = state.pathParameters['topicId']!;
                      return TopicScreen(key: ValueKey(id), topicId: id);
                    },
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [GoRoute(path: '/learning', builder: (context, state) => const MyLearningScreen())],
          ),
        ],
      ),
      GoRoute(path: '/settings', parentNavigatorKey: rootKey, builder: (context, state) => const SettingsScreen()),
      GoRoute(
        path: '/reader/:id',
        parentNavigatorKey: rootKey,
        builder: (context, state) => ReaderScreen(bookId: int.parse(state.pathParameters['id']!)),
      ),
      GoRoute(
        path: '/practice/:type',
        parentNavigatorKey: rootKey,
        builder: (context, state) => PracticeScreen(type: CardType.values.byName(state.pathParameters['type']!)),
      ),
    ],
  );
});

/// Bottom navigation: Explore · Theory · My learning.
class HomeShell extends StatelessWidget {
  const HomeShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: shell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: shell.currentIndex,
        onDestinationSelected: (i) => shell.goBranch(i, initialLocation: i == shell.currentIndex),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.explore_outlined),
            selectedIcon: Icon(Icons.explore),
            label: 'Explore',
          ),
          NavigationDestination(
            icon: Icon(Icons.menu_book_outlined),
            selectedIcon: Icon(Icons.menu_book),
            label: 'Theory',
          ),
          NavigationDestination(
            icon: Icon(Icons.school_outlined),
            selectedIcon: Icon(Icons.school),
            label: 'My learning',
          ),
        ],
      ),
    );
  }
}
