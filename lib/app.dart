import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:home_management_app/core/constants/app_constants.dart';
import 'package:home_management_app/core/l10n/l10n_provider.dart';
import 'package:home_management_app/core/services/glm_vision_service.dart';
import 'package:home_management_app/core/theme/app_theme.dart';
import 'package:home_management_app/data/providers/auth_providers.dart';
import 'package:home_management_app/features/add_item/screens/add_item_screen.dart';
import 'package:home_management_app/features/add_item/screens/batch_review_screen.dart';
import 'package:home_management_app/features/auth/screens/login_screen.dart';
import 'package:home_management_app/features/explore/screens/explore_screen.dart';
import 'package:home_management_app/features/family/screens/family_screen.dart';
import 'package:home_management_app/features/home/screens/home_screen.dart';
import 'package:home_management_app/features/home/screens/home_search_screen.dart';
import 'package:home_management_app/features/inventory/screens/inventory_screen.dart';
import 'package:home_management_app/features/item_detail/screens/item_detail_screen.dart';
import 'package:home_management_app/features/profile/screens/profile_screen.dart';
import 'package:home_management_app/features/shopping/screens/shopping_screen.dart';
import 'package:home_management_app/features/statistics/screens/statistics_screen.dart';
import 'package:home_management_app/widgets/bottom_nav.dart';
import 'package:home_management_app/widgets/nav_drawer.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authStateProvider);

  return GoRouter(
  initialLocation: '/login',
  routes: [
    GoRoute(
      path: '/login',
      pageBuilder: (context, state) =>
          const NoTransitionPage(child: LoginScreen()),
    ),
    ShellRoute(
      builder: (context, state, child) {
        return _MainShell(state: state, child: child);
      },
      routes: [
        GoRoute(
          path: AppRoutes.home,
          pageBuilder: (context, state) =>
              const NoTransitionPage(child: HomeScreen()),
        ),
        GoRoute(
          path: AppRoutes.inventory,
          pageBuilder: (context, state) =>
              const NoTransitionPage(child: InventoryScreen()),
        ),
        GoRoute(
          path: AppRoutes.explore,
          pageBuilder: (context, state) =>
              const NoTransitionPage(child: ExploreScreen()),
        ),
        GoRoute(
          path: AppRoutes.shopping,
          pageBuilder: (context, state) =>
              const NoTransitionPage(child: ShoppingScreen()),
        ),
        GoRoute(
          path: AppRoutes.profile,
          pageBuilder: (context, state) =>
              const NoTransitionPage(child: ProfileScreen()),
        ),
      ],
    ),
    GoRoute(
      path: AppRoutes.search,
      pageBuilder: (context, state) =>
          MaterialPage(child: const HomeSearchScreen()),
    ),
    GoRoute(
      path: AppRoutes.itemDetail,
      pageBuilder: (context, state) {
        final itemId = state.pathParameters['itemId'] ?? '';
        return MaterialPage(child: ItemDetailScreen(itemId: itemId));
      },
    ),
    GoRoute(
      path: AppRoutes.addItem,
      pageBuilder: (context, state) {
        final autoStartImport = state.uri.queryParameters['import'] == '1';
        return MaterialPage(
          child: AddItemScreen(autoStartImport: autoStartImport),
        );
      },
    ),
    GoRoute(
      path: AppRoutes.editItem,
      pageBuilder: (context, state) {
        final itemId = state.pathParameters['itemId'] ?? '';
        return MaterialPage(child: AddItemScreen(itemId: itemId));
      },
    ),
    GoRoute(
      path: '/batch-review',
      pageBuilder: (context, state) {
        final extra = state.extra;
        if (extra is! Map<String, dynamic>) {
          return const MaterialPage(child: _RouteErrorScreen());
        }

        final imagePath = extra['imagePath'];
        if (imagePath is! String || imagePath.isEmpty) {
          return const MaterialPage(child: _RouteErrorScreen());
        }

        final scanIndex = extra['scanMode'];
        final scanMode = scanIndex is int && scanIndex >= 0 && scanIndex < ScanMode.values.length
            ? ScanMode.values[scanIndex]
            : ScanMode.object;

        return MaterialPage(
          child: BatchReviewScreen(imagePath: imagePath, scanMode: scanMode),
        );
      },
    ),
    GoRoute(
      path: AppRoutes.statistics,
      pageBuilder: (context, state) =>
          MaterialPage(child: const StatisticsScreen()),
    ),
    GoRoute(
      path: AppRoutes.storagePresets,
      pageBuilder: (context, state) =>
          MaterialPage(child: const StoragePresetsScreen()),
    ),
    GoRoute(
      path: '/family',
      pageBuilder: (context, state) =>
          MaterialPage(child: const FamilyScreen()),
    ),
  ],
    redirect: (context, state) {
      final isLoginRoute = state.uri.path == '/login';

      if (authState.isLoading) return null;
      if (authState.hasError) {
        return isLoginRoute ? null : '/login';
      }

      final isLoggedIn = authState.value ?? false;
      if (!isLoggedIn && !isLoginRoute) return '/login';
      if (isLoggedIn && isLoginRoute) return AppRoutes.home;
      return null;
    },
  );
});

class App extends ConsumerWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    final s = S(ref.watch(l10nProvider));

    return MaterialApp.router(
      title: s.appTitle,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      routerConfig: router,
    );
  }
}

class _RouteErrorScreen extends ConsumerWidget {
  const _RouteErrorScreen();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S(ref.watch(l10nProvider));
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 48),
            const SizedBox(height: 12),
            Text(s.commonInvalidRouteData),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () => context.go(AppRoutes.home),
              child: Text(s.commonGoHome),
            ),
          ],
        ),
      ),
    );
  }
}

class _MainShell extends StatefulWidget {
  final Widget child;
  final GoRouterState state;

  const _MainShell({required this.child, required this.state});

  @override
  State<_MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<_MainShell> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();

  int get _currentIndex {
    final location = widget.state.uri.path;
    if (location == AppRoutes.home || location == '/') return 0;
    if (location == AppRoutes.inventory) return 1;
    if (location == AppRoutes.explore) return 2;
    if (location == AppRoutes.shopping) return 3;
    if (location == AppRoutes.profile) return 4;
    return 0;
  }

  void _openDrawer() {
    _scaffoldKey.currentState?.openDrawer();
  }

  @override
  Widget build(BuildContext context) {
    return MainShellScope(
      openDrawer: _openDrawer,
      child: Scaffold(
        key: _scaffoldKey,
        drawer: NavDrawer(currentPath: widget.state.uri.path),
        body: widget.child,
        bottomNavigationBar: AppBottomNav(currentIndex: _currentIndex),
      ),
    );
  }
}
