import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:home_management_app/core/constants/app_constants.dart';
import 'package:home_management_app/core/services/glm_vision_service.dart';
import 'package:home_management_app/core/theme/app_theme.dart';
import 'package:home_management_app/features/add_item/screens/add_item_screen.dart';
import 'package:home_management_app/features/auth/screens/login_screen.dart';
import 'package:home_management_app/features/barcode_scan/screens/barcode_scan_screen.dart';
import 'package:home_management_app/features/explore/screens/explore_screen.dart';
import 'package:home_management_app/features/family/screens/family_screen.dart';
import 'package:home_management_app/features/home/screens/home_screen.dart';
import 'package:home_management_app/features/inventory/screens/inventory_screen.dart';
import 'package:home_management_app/features/item_detail/screens/item_detail_screen.dart';
import 'package:home_management_app/features/profile/screens/profile_screen.dart';
import 'package:home_management_app/features/shopping/screens/shopping_screen.dart';
import 'package:home_management_app/features/statistics/screens/statistics_screen.dart';
import 'package:home_management_app/features/add_item/screens/batch_review_screen.dart';
import 'package:home_management_app/features/voice_entry/screens/voice_entry_screen.dart';
import 'package:home_management_app/widgets/bottom_nav.dart';
import 'package:home_management_app/widgets/nav_drawer.dart';

final _router = GoRouter(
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
      path: AppRoutes.itemDetail,
      pageBuilder: (context, state) {
        final itemId = state.pathParameters['itemId'] ?? '';
        return MaterialPage(child: ItemDetailScreen(itemId: itemId));
      },
    ),
    GoRoute(
      path: AppRoutes.addItem,
      pageBuilder: (context, state) =>
          MaterialPage(child: const AddItemScreen()),
    ),
    GoRoute(
      path: AppRoutes.editItem,
      pageBuilder: (context, state) {
        final itemId = state.pathParameters['itemId'] ?? '';
        return MaterialPage(child: AddItemScreen(itemId: itemId));
      },
    ),
    GoRoute(
      path: AppRoutes.barcodeScan,
      pageBuilder: (context, state) =>
          MaterialPage(child: const BarcodeScanScreen()),
    ),
    GoRoute(
      path: AppRoutes.voiceEntry,
      pageBuilder: (context, state) =>
          MaterialPage(child: const VoiceEntryScreen()),
    ),
    GoRoute(
      path: '/batch-review',
      pageBuilder: (context, state) {
        final extra = state.extra as Map<String, dynamic>;
        final imagePath = extra['imagePath'] as String;
        final scanMode = ScanMode.values[(extra['scanMode'] as int?) ?? 0];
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
      path: '/family',
      pageBuilder: (context, state) =>
          MaterialPage(child: const FamilyScreen()),
    ),
  ],
  redirect: (context, state) {
    final authState = ProviderScope.containerOf(
      context,
      listen: false,
    ).read(authStateProvider);
    final isLoggedIn = authState.value ?? false;
    final isLoginRoute = state.uri.path == '/login';

    if (!isLoggedIn && !isLoginRoute) return '/login';
    if (isLoggedIn && isLoginRoute) return AppRoutes.home;
    return null;
  },
);

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      routerConfig: _router,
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
  int get _currentIndex {
    final location = widget.state.uri.path;
    if (location == AppRoutes.home || location == '/') return 0;
    if (location == AppRoutes.inventory) return 1;
    if (location == AppRoutes.explore) return 2;
    if (location == AppRoutes.shopping) return 3;
    if (location == AppRoutes.profile) return 4;
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: const NavDrawer(),
      body: widget.child,
      bottomNavigationBar: AppBottomNav(currentIndex: _currentIndex),
    );
  }
}
