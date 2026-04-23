import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:home_management_app/core/constants/app_constants.dart';
import 'package:home_management_app/core/l10n/l10n_provider.dart';
import 'package:home_management_app/core/services/glm_vision_service.dart';
import 'package:home_management_app/core/theme/app_theme.dart';
import 'package:home_management_app/core/theme/motion.dart';
import 'package:home_management_app/data/providers/auth_providers.dart';
import 'package:home_management_app/data/providers/session_providers.dart';
import 'package:home_management_app/features/add_item/screens/add_item_screen.dart';
import 'package:home_management_app/features/add_item/screens/batch_review_screen.dart';
import 'package:home_management_app/features/auth/screens/login_screen.dart';
import 'package:home_management_app/features/barcode_scan/screens/barcode_scan_screen.dart';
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
import 'package:home_management_app/widgets/swipe_back_wrapper.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authStateProvider);
  final authStage = ref.watch(authStageProvider);
  final needsProfileSetup = ref.watch(currentUserNeedsProfileSetupProvider);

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
          CupertinoPage(child: const SwipeBackWrapper(child: HomeSearchScreen())),
    ),
    GoRoute(
      path: AppRoutes.itemDetail,
      pageBuilder: (context, state) {
        final itemId = state.pathParameters['itemId'] ?? '';
        return CupertinoPage(child: SwipeBackWrapper(child: ItemDetailScreen(itemId: itemId)));
      },
    ),
    GoRoute(
      path: AppRoutes.addItem,
      pageBuilder: (context, state) {
        final autoStartImport = state.uri.queryParameters['import'] == '1';
        return CupertinoPage(
          child: SwipeBackWrapper(child: AddItemScreen(autoStartImport: autoStartImport)),
        );
      },
    ),
    GoRoute(
      path: AppRoutes.editItem,
      pageBuilder: (context, state) {
        final itemId = state.pathParameters['itemId'] ?? '';
        return CupertinoPage(child: SwipeBackWrapper(child: AddItemScreen(itemId: itemId)));
      },
    ),
    GoRoute(
      path: '/batch-review',
      pageBuilder: (context, state) {
        final extra = state.extra;
        if (extra is! Map<String, dynamic>) {
          return const CupertinoPage(child: _RouteErrorScreen());
        }

        final imagePath = extra['imagePath'];
        if (imagePath is! String || imagePath.isEmpty) {
          return const CupertinoPage(child: _RouteErrorScreen());
        }

        final scanIndex = extra['scanMode'];
        final scanMode = scanIndex is int && scanIndex >= 0 && scanIndex < ScanMode.values.length
            ? ScanMode.values[scanIndex]
            : ScanMode.object;

        return CupertinoPage(
          child: SwipeBackWrapper(child: BatchReviewScreen(imagePath: imagePath, scanMode: scanMode)),
        );
      },
    ),
    GoRoute(
      path: AppRoutes.statistics,
      pageBuilder: (context, state) =>
          CupertinoPage(child: const SwipeBackWrapper(child: StatisticsScreen())),
    ),
    GoRoute(
      path: '/barcode-scan',
      pageBuilder: (context, state) =>
          const CupertinoPage(child: BarcodeScanScreen()),
    ),
    GoRoute(
      path: AppRoutes.storagePresets,
      pageBuilder: (context, state) =>
          CupertinoPage(child: const SwipeBackWrapper(child: StoragePresetsScreen())),
    ),
    GoRoute(
      path: '/family',
      pageBuilder: (context, state) =>
          CupertinoPage(child: const SwipeBackWrapper(child: FamilyScreen())),
    ),
  ],
    redirect: (context, state) {
      final isLoginRoute = state.uri.path == '/login';
      final session = authState.valueOrNull;
      final isLoggedIn = session != null;
      final requiresProfileSetup = isLoggedIn &&
          (needsProfileSetup || authStage == 'profile_setup_required');

      if (authState.isLoading) return null;
      if (authState.hasError) {
        return isLoginRoute ? null : '/login';
      }

      if (!isLoggedIn) {
        return isLoginRoute ? null : '/login';
      }

      if (requiresProfileSetup) {
        return isLoginRoute ? null : '/login';
      }

      if (isLoginRoute) {
        return AppRoutes.home;
      }

      return null;
    },
  );
});

class App extends ConsumerWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    final lang = ref.watch(l10nProvider);
    final s = S(lang);
    final locale = switch (lang) {
      AppLang.zh => const Locale('zh', 'CN'),
      AppLang.en => const Locale('en'),
    };

    return MaterialApp.router(
      title: s.appTitle,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      locale: locale,
      supportedLocales: const [
        Locale('zh', 'CN'),
        Locale('en'),
      ],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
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

class _MainShell extends StatelessWidget {
  final Widget child;
  final GoRouterState state;

  const _MainShell({required this.child, required this.state});

  int get _currentIndex {
    final location = state.uri.path;
    if (location == AppRoutes.home || location == '/') return 0;
    if (location == AppRoutes.inventory) return 1;
    if (location == AppRoutes.explore) return 2;
    if (location == AppRoutes.shopping) return 3;
    if (location == AppRoutes.profile) return 4;
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final path = state.uri.path;

    return Scaffold(
      body: AnimatedSwitcher(
        duration: AppDurations.standard,
        reverseDuration: AppDurations.quick,
        switchInCurve: AppCurves.standard,
        switchOutCurve: AppCurves.accelerate,
        transitionBuilder: (widget, animation) {
          final fade = CurvedAnimation(parent: animation, curve: Curves.easeOut);
          final slide = Tween<Offset>(
            begin: const Offset(0, 0.03),
            end: Offset.zero,
          ).animate(CurvedAnimation(parent: animation, curve: AppCurves.decelerate));

          return FadeTransition(
            opacity: fade,
            child: SlideTransition(position: slide, child: widget),
          );
        },
        child: KeyedSubtree(key: ValueKey(path), child: child),
      ),
      bottomNavigationBar: AppBottomNav(currentIndex: _currentIndex),
    );
  }
}
