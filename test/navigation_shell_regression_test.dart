import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:home_management_app/widgets/bottom_nav.dart';
import 'package:home_management_app/widgets/shell_route_body.dart';

void main() {
  testWidgets(
    'ShellRoute body transition does not duplicate router global keys',
    (WidgetTester tester) async {
      final router = GoRouter(
        initialLocation: '/home',
        routes: [
          ShellRoute(
            builder: (context, state, child) {
              return _TestShell(child: child);
            },
            routes: [
              GoRoute(
                path: '/home',
                pageBuilder: (context, state) =>
                    const NoTransitionPage(child: _TestPage(label: 'Home')),
              ),
              GoRoute(
                path: '/profile',
                pageBuilder: (context, state) =>
                    const NoTransitionPage(child: _TestPage(label: 'Profile')),
              ),
            ],
          ),
        ],
      );

      await tester.pumpWidget(MaterialApp.router(routerConfig: router));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Home'), findsOneWidget);

      await tester.tap(find.text('Profile tab'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump(const Duration(milliseconds: 400));

      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('Bottom navigation exposes four tabs and hides Explore', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: Scaffold(
            bottomNavigationBar: AppBottomNav(currentIndex: 0),
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.home), findsOneWidget);
    expect(find.byIcon(Icons.inventory_2_outlined), findsOneWidget);
    expect(find.byIcon(Icons.shopping_basket_outlined), findsOneWidget);
    expect(find.byIcon(Icons.person_outline), findsOneWidget);
    expect(find.byIcon(Icons.explore_outlined), findsNothing);
  });
}

class _TestShell extends StatelessWidget {
  final Widget child;

  const _TestShell({required this.child});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ShellRouteBody(child: child),
      bottomNavigationBar: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          TextButton(
            onPressed: () => context.go('/home'),
            child: const Text('Home tab'),
          ),
          TextButton(
            onPressed: () => context.go('/profile'),
            child: const Text('Profile tab'),
          ),
        ],
      ),
    );
  }
}

class _TestPage extends StatelessWidget {
  final String label;

  const _TestPage({required this.label});

  @override
  Widget build(BuildContext context) {
    return Center(child: Text(label));
  }
}
