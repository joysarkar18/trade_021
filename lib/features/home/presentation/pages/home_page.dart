import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trade_021/core/auth/auth_session_service.dart';
import 'package:trade_021/core/dependency_injection/injection_container.dart';
import 'package:trade_021/core/instruments/instrument_catalog.dart';
import 'package:trade_021/core/market_data/market_data_repository.dart';
import 'package:trade_021/core/market_data/market_data_service.dart';
import 'package:trade_021/core/storage/hive_database.dart';
import 'package:trade_021/core/themes/app_colors.dart';
import 'package:trade_021/core/themes/app_typography.dart';
import 'package:trade_021/core/themes/theme_cubit.dart';
import 'package:trade_021/core/trading/trading_repository.dart';
import 'package:trade_021/features/watchlist/domain/entities/watchlist.dart';
import 'package:trade_021/features/watchlist/domain/repositories/watchlist_repository.dart';
import 'package:trade_021/features/watchlist/presentation/widgets/watchlist_save_sheet.dart';
import 'package:trade_021/routes/app_routes.dart';

import '../bloc/home_bloc.dart';
import '../bloc/home_event.dart';
import '../bloc/home_state.dart';
import '../widgets/home_header.dart';
import '../widgets/index_summary_card.dart';
import '../widgets/profile_actions_sheet.dart';
import '../widgets/stock_price_row.dart';

/// Home overview screen with a fixed top section (header, indices, filter)
/// and a scrollable per-symbol stock list underneath.
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<HomeBloc>(
      create: (_) => sl<HomeBloc>(),
      child: const HomeView(),
    );
  }
}

class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  final _searchController = TextEditingController();
  bool _isSearching = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _toggleSearch() {
    setState(() {
      _isSearching = !_isSearching;
      if (!_isSearching) {
        _searchController.clear();
        context.read<HomeBloc>().add(const HomeSearchQueryChanged(''));
      }
    });
  }

  void _openNotifications() {
    final colors = context.colors;
    showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      backgroundColor: AppColors.transparent,
      builder: (_) => Container(
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          border: Border(top: BorderSide(color: colors.border, width: 1)),
        ),
        padding: const EdgeInsets.fromLTRB(24, 14, 24, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: colors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Text(
              'Notifications',
              style: context.textStyles.headlineMedium?.copyWith(fontSize: 18),
            ),
            const SizedBox(height: 8),
            Text(
              'No price alerts or order notifications yet.',
              style: context.textStyles.bodyMedium?.copyWith(fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openProfileActions() async {
    final action = await showModalBottomSheet<ProfileSheetAction>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: AppColors.transparent,
      builder: (_) => ProfileActionsSheet(
        authSession: sl<AuthSessionService>(),
        marketService: sl<MarketDataService>(),
        hiveDatabase: sl<HiveDatabase>(),
      ),
    );
    if (!mounted || action == null) return;

    switch (action) {
      case ProfileSheetAction.resetData:
        await _confirmAndResetData();
      case ProfileSheetAction.logout:
        await sl<HiveDatabase>().setLastRoute(Routes.home);
        await sl<AuthSessionService>().logout();
    }
  }

  Future<void> _confirmAndResetData() async {
    final confirmed = await showModalBottomSheet<bool>(
      context: context,
      useRootNavigator: true,
      backgroundColor: AppColors.transparent,
      builder: (_) => const ConfirmResetDataSheet(),
    );
    if (confirmed != true || !mounted) return;

    await sl<HiveDatabase>().resetAppState();
    await sl<TradingRepository>().resetToDefault();
    await sl<WatchlistRepository>().resetToDefault();
    sl<MarketDataService>().setTickRate(1);

    if (!mounted) return;
    _searchController.clear();
    if (_isSearching) {
      setState(() => _isSearching = false);
    }
    context.read<HomeBloc>().add(const HomeStateResetRequested());

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(content: Text('App data reset to defaults.')),
      );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final catalog = sl<InstrumentCatalog>();
    final marketData = sl<MarketDataRepository>();
    final watchlistRepository = sl<WatchlistRepository>();

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: colors.background,
        body: SafeArea(
          bottom: false,
          child: BlocBuilder<HomeBloc, HomeState>(
            builder: (context, state) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
                    child: HomeHeader(
                      isSearching: _isSearching,
                      searchController: _searchController,
                      onSearchChanged: (value) => context
                          .read<HomeBloc>()
                          .add(HomeSearchQueryChanged(value)),
                      onSearchToggle: _toggleSearch,
                      onThemeToggle: () => context
                          .read<ThemeCubit>()
                          .toggleTheme(Theme.of(context).brightness),
                      onNotificationTap: _openNotifications,
                      onAvatarTap: _openProfileActions,
                    ),
                  ),
                  Expanded(
                    child: CustomScrollView(
                      keyboardDismissBehavior:
                          ScrollViewKeyboardDismissBehavior.onDrag,
                      slivers: [
                        SliverPadding(
                          padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
                          sliver: SliverToBoxAdapter(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                IndexSummaryCard(marketData: marketData),
                                const SizedBox(height: 16),
                                _TopStocksHeader(
                                  selectedFilter: state.filter,
                                  onFilterSelected: (filter) => context
                                      .read<HomeBloc>()
                                      .add(HomeFilterChanged(filter)),
                                ),
                                const SizedBox(height: 10),
                              ],
                            ),
                          ),
                        ),
                        if (state.visibleSymbols.isEmpty)
                          SliverFillRemaining(
                            hasScrollBody: false,
                            child: Center(
                              child: Padding(
                                padding: const EdgeInsets.only(bottom: 100),
                                child: Text(
                                  'No stocks match "${state.searchQuery}"',
                                  style: context.textStyles.bodyMedium?.copyWith(
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                            ),
                          )
                        else
                          SliverPadding(
                            padding: const EdgeInsets.fromLTRB(16, 2, 16, 110),
                            sliver: SliverList.separated(
                              itemCount: state.visibleSymbols.length,
                              separatorBuilder: (_, _) =>
                                  const SizedBox(height: 8),
                              itemBuilder: (context, index) {
                                final symbol = state.visibleSymbols[index];
                                final instrument = catalog.getBySymbol(symbol);
                                return ValueListenableBuilder<WatchlistsSnapshot?>(
                                  key: ValueKey(symbol),
                                  valueListenable:
                                      watchlistRepository.snapshotListenable,
                                  builder: (context, snapshot, _) {
                                    final isBookmarked = snapshot?.watchlists
                                            .any(
                                              (w) => w.symbols.contains(symbol),
                                            ) ??
                                        false;
                                    return StockPriceRow(
                                      instrument: instrument,
                                      marketData: marketData,
                                      isBookmarked: isBookmarked,
                                      onTap: () => context.pushNamed(
                                        Names.stockDetail,
                                        pathParameters: {'symbol': symbol},
                                      ),
                                      onBookmarkTap: () =>
                                          WatchlistBookmarkHandler.handleTap(
                                        context,
                                        instrument: instrument,
                                        repository: watchlistRepository,
                                      ),
                                    );
                                  },
                                );
                              },
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _TopStocksHeader extends StatelessWidget {
  final HomeStockFilter selectedFilter;
  final ValueChanged<HomeStockFilter> onFilterSelected;

  const _TopStocksHeader({
    required this.selectedFilter,
    required this.onFilterSelected,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Row(
      children: [
        Text(
          'Top Stocks',
          style: context.textStyles.headlineMedium?.copyWith(fontSize: 16.5),
        ),
        const Spacer(),
        PopupMenuButton<HomeStockFilter>(
          initialValue: selectedFilter,
          color: colors.surface,
          onSelected: onFilterSelected,
          itemBuilder: (context) {
            return HomeStockFilter.values
                .map((filter) {
                  return PopupMenuItem<HomeStockFilter>(
                    value: filter,
                    child: Text(
                      filter.label,
                      style: AppTypography.bodyMedium.copyWith(
                        fontSize: 12.5,
                        color: filter == selectedFilter
                            ? colors.accentText
                            : colors.textPrimary,
                        fontWeight: filter == selectedFilter
                            ? AppTypography.semiBold
                            : AppTypography.regular,
                      ),
                    ),
                  );
                })
                .toList(growable: false);
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: colors.border, width: 1),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  selectedFilter.label,
                  style: AppTypography.labelSmall.copyWith(
                    fontSize: 11.5,
                    color: colors.textPrimary,
                  ),
                ),
                const SizedBox(width: 3),
                Icon(
                  Icons.keyboard_arrow_down_rounded,
                  size: 16,
                  color: colors.textSecondary,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
