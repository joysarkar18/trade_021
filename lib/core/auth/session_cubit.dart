import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:trade_021/core/auth/auth_session_service.dart';
import 'package:trade_021/core/market_data/market_data_service.dart';
import 'package:trade_021/core/market_data/market_worker_messages.dart';
import 'package:trade_021/core/storage/hive_database.dart';
import 'package:trade_021/core/trading/trading_repository.dart';
import 'package:trade_021/features/watchlist/domain/repositories/watchlist_repository.dart';
import 'package:trade_021/routes/app_routes.dart';

final class SessionState extends Equatable {
  final String? userEmail;
  final MarketFeedStatus feedStatus;
  final int tickRate;

  const SessionState({
    this.userEmail,
    this.feedStatus = MarketFeedStatus.stopped,
    this.tickRate = 1,
  });

  SessionState copyWith({
    String? Function()? userEmail,
    MarketFeedStatus? feedStatus,
    int? tickRate,
  }) {
    return SessionState(
      userEmail: userEmail != null ? userEmail() : this.userEmail,
      feedStatus: feedStatus ?? this.feedStatus,
      tickRate: tickRate ?? this.tickRate,
    );
  }

  @override
  List<Object?> get props => [userEmail, feedStatus, tickRate];
}

/// Manages session-level state (logged-in user, live feed tick rate,
/// route persistence, data reset, and logout) so presentation widgets
/// never touch [HiveDatabase], [AuthSessionService], or repositories directly.
class SessionCubit extends Cubit<SessionState> {
  final AuthSessionService _authSession;
  final HiveDatabase _hiveDatabase;
  final MarketDataService _marketService;
  final TradingRepository _tradingRepository;
  final WatchlistRepository _watchlistRepository;

  SessionCubit({
    required AuthSessionService authSession,
    required HiveDatabase hiveDatabase,
    required MarketDataService marketService,
    required TradingRepository tradingRepository,
    required WatchlistRepository watchlistRepository,
  })  : _authSession = authSession,
        _hiveDatabase = hiveDatabase,
        _marketService = marketService,
        _tradingRepository = tradingRepository,
        _watchlistRepository = watchlistRepository,
        super(
          SessionState(
            userEmail: authSession.userEmail,
            feedStatus: marketService.status.value,
            tickRate: marketService.currentTickRate,
          ),
        ) {
    _marketService.status.addListener(_onFeedStatusChanged);
    _authSession.isLoggedInNotifier.addListener(_onAuthChanged);
  }

  void _onFeedStatusChanged() {
    if (!isClosed) {
      emit(state.copyWith(feedStatus: _marketService.status.value));
    }
  }

  void _onAuthChanged() {
    if (!isClosed) {
      emit(state.copyWith(userEmail: () => _authSession.userEmail));
    }
  }

  void setTickRate(int rate) {
    _marketService.setTickRate(rate);
    _hiveDatabase.setMarketTickRate(rate);
    emit(state.copyWith(tickRate: rate));
  }

  void saveLastRoute(String route) {
    _hiveDatabase.setLastRoute(route);
  }

  Future<void> resetAllData() async {
    await _hiveDatabase.resetAppState();
    await _tradingRepository.resetToDefault();
    await _watchlistRepository.resetToDefault();
    _marketService.setTickRate(1);
    if (!isClosed) {
      emit(state.copyWith(tickRate: 1));
    }
  }

  Future<void> logout() async {
    await _hiveDatabase.setLastRoute(Routes.home);
    await _authSession.logout();
  }

  @override
  Future<void> close() {
    _marketService.status.removeListener(_onFeedStatusChanged);
    _authSession.isLoggedInNotifier.removeListener(_onAuthChanged);
    return super.close();
  }
}
