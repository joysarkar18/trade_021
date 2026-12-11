import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trade_021/core/auth/session_cubit.dart';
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

  void _selectBranch(BuildContext context, int index) {
    if (index >= 0 && index < _branchRoutes.length) {
      try {
        context.read<SessionCubit>().saveLastRoute(_branchRoutes[index]);
      } catch (_) {
        // SessionCubit may not be provided in isolated widget tests.
      }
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
          _selectBranch(context, 0);
        }
      },
      child: Scaffold(
        extendBody: true,
        body: navigationShell,
        bottomNavigationBar: FloatingNavBar(
          currentIndex: navigationShell.currentIndex,
          onTap: (index) => _selectBranch(context, index),
        ),
      ),
    );
  }
}
