import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trade_021/core/dependency_injection/injection_container.dart';
import 'package:trade_021/core/storage/hive_database.dart';
import 'package:trade_021/routes/app_routes.dart';
import 'floating_nav_bar.dart';

/// Main authenticated shell hosting the 4 primary tabs and floating bottom navbar.
class MainNavShell extends StatelessWidget {
  final StatefulNavigationShell navigationShell;

  const MainNavShell({
    super.key,
    required this.navigationShell,
  });

  static const List<String> _branchRoutes = [
    Routes.home,
    Routes.watchlist,
    Routes.portfolio,
    Routes.orders,
  ];

  void _selectBranch(int index) {
    if (index >= 0 &&
        index < _branchRoutes.length &&
        sl.isRegistered<HiveDatabase>()) {
      sl<HiveDatabase>().setLastRoute(_branchRoutes[index]);
    }
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isOnHome = navigationShell.currentIndex == 0;

    return PopScope(
      canPop: isOnHome,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        if (navigationShell.currentIndex != 0) {
          _selectBranch(0);
        }
      },
      child: Scaffold(
        extendBody: true,
        body: navigationShell,
        bottomNavigationBar: FloatingNavBar(
          currentIndex: navigationShell.currentIndex,
          onTap: _selectBranch,
        ),
      ),
    );
  }
}
