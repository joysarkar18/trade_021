import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trade_021/core/widgets/main_nav_shell.dart';
import 'package:trade_021/features/auth/presentation/pages/login_page.dart';
import 'package:trade_021/features/auth/presentation/pages/sign_up_page.dart';
import 'package:trade_021/features/home/presentation/pages/home_page.dart';
import 'package:trade_021/features/market/presentation/pages/market_page.dart';
import 'package:trade_021/features/orders/presentation/pages/orders_page.dart';
import 'package:trade_021/features/portfolio/presentation/pages/portfolio_page.dart';
import 'package:trade_021/features/watchlist/presentation/pages/watchlist_page.dart';
import 'app_routes.dart';

final router = GoRouter(
  initialLocation: Routes.login,
  navigatorKey: GlobalNavigation.instance.navigatorKey,
  routes: [
    GoRoute(
      name: Names.login,
      path: Routes.login,
      builder: (context, state) => const LoginPage(),
    ),
    GoRoute(
      name: Names.signUp,
      path: Routes.signUp,
      builder: (context, state) => const SignUpPage(),
    ),
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) =>
          MainNavShell(navigationShell: navigationShell),
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              name: Names.home,
              path: Routes.home,
              builder: (context, state) => const HomePage(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              name: Names.watchlist,
              path: Routes.watchlist,
              builder: (context, state) => const WatchlistPage(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              name: Names.market,
              path: Routes.market,
              builder: (context, state) => const MarketPage(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              name: Names.portfolio,
              path: Routes.portfolio,
              builder: (context, state) => const PortfolioPage(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              name: Names.orders,
              path: Routes.orders,
              builder: (context, state) => const OrdersPage(),
            ),
          ],
        ),
      ],
    ),
  ],
);

class GlobalNavigation {
  static final GlobalNavigation instance = GlobalNavigation._internal();
  GlobalNavigation._internal();

  final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();
}
