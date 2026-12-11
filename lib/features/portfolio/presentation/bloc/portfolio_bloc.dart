import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:trade_021/core/instruments/instrument_catalog.dart';
import 'package:trade_021/core/instruments/instrument_definition.dart';
import 'package:trade_021/core/market_data/market_data_repository.dart';
import 'package:trade_021/core/trading/trading_repository.dart';
import 'package:trade_021/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:trade_021/features/portfolio/domain/entities/portfolio_sort.dart';
import 'package:trade_021/features/portfolio/domain/services/portfolio_calculator.dart';
import 'package:trade_021/features/portfolio/presentation/bloc/portfolio_event.dart';
import 'package:trade_021/features/portfolio/presentation/bloc/portfolio_state.dart';

/// Coordinates Portfolio sort mode, search filtering, and throttled live
/// ordering while aggregate totals flow through [summaryNotifier] and each
/// holding row subscribes directly to its own symbol quote.
class PortfolioBloc extends Bloc<PortfolioEvent, PortfolioState> {
  final TradingRepository tradingRepository;
  final MarketDataRepository marketData;
  final InstrumentCatalog catalog;

  final ValueNotifier<PortfolioSummary> summaryNotifier;
  Timer? _liveRefreshTimer;

  PortfolioBloc({
    required this.tradingRepository,
    required this.marketData,
    required this.catalog,
  })  : summaryNotifier = ValueNotifier<PortfolioSummary>(
          PortfolioCalculator.computeSummary(
            tradingState: tradingRepository.state.value,
            marketData: marketData,
            sort: PortfolioSort.pnlHighToLow,
          ),
        ),
        super(const PortfolioState()) {
    on<PortfolioRestored>(_onRestored);
    on<PortfolioSortChanged>(_onSortChanged);
    on<PortfolioSearchChanged>(_onSearchChanged);
    on<PortfolioRefreshRequested>(_onRefreshRequested);
    on<PortfolioTradingStateUpdated>(_onTradingStateUpdated);
    on<PortfolioLiveSortTick>(_onLiveSortTick);

    tradingRepository.state.addListener(_onTradingRepositoryChanged);
  }

  void _onTradingRepositoryChanged() {
    if (!isClosed) {
      add(const PortfolioTradingStateUpdated());
    }
  }

  void _onRestored(
    PortfolioRestored event,
    Emitter<PortfolioState> emit,
  ) {
    _emitDerivedState(emit, sort: state.sort, searchQuery: state.searchQuery);
  }

  void _onSortChanged(
    PortfolioSortChanged event,
    Emitter<PortfolioState> emit,
  ) {
    if (event.sort == state.sort) return;
    _emitDerivedState(
      emit,
      sort: event.sort,
      searchQuery: state.searchQuery,
    );
  }

  void _onSearchChanged(
    PortfolioSearchChanged event,
    Emitter<PortfolioState> emit,
  ) {
    if (event.query == state.searchQuery) return;
    _emitDerivedState(
      emit,
      sort: state.sort,
      searchQuery: event.query,
    );
  }

  void _onRefreshRequested(
    PortfolioRefreshRequested event,
    Emitter<PortfolioState> emit,
  ) {
    _emitDerivedState(emit, sort: state.sort, searchQuery: state.searchQuery);
  }

  void _onTradingStateUpdated(
    PortfolioTradingStateUpdated event,
    Emitter<PortfolioState> emit,
  ) {
    _emitDerivedState(emit, sort: state.sort, searchQuery: state.searchQuery);
  }

  void _onLiveSortTick(
    PortfolioLiveSortTick event,
    Emitter<PortfolioState> emit,
  ) {
    final summary = PortfolioCalculator.computeSummary(
      tradingState: tradingRepository.state.value,
      marketData: marketData,
      sort: state.sort,
    );
    if (summary != summaryNotifier.value) {
      summaryNotifier.value = summary;
    }

    final nextSymbols = _filterSymbols(summary, state.searchQuery);
    if (!listEquals(nextSymbols, state.sortedSymbols) ||
        summary.holdings.length != state.totalHoldingsCount) {
      emit(
        state.copyWith(
          status: PortfolioLoadStatus.ready,
          sortedSymbols: nextSymbols,
          totalHoldingsCount: summary.holdings.length,
        ),
      );
    }
  }

  void _emitDerivedState(
    Emitter<PortfolioState> emit, {
    required PortfolioSort sort,
    required String searchQuery,
  }) {
    final tradingState = tradingRepository.state.value;
    final summary = PortfolioCalculator.computeSummary(
      tradingState: tradingState,
      marketData: marketData,
      sort: sort,
    );
    summaryNotifier.value = summary;

    final nextSymbols = _filterSymbols(summary, searchQuery);
    final instrumentMap = <String, InstrumentDefinition>{
      for (final symbol in nextSymbols)
        if (catalog.findBySymbol(symbol) case final def?) symbol: def,
    };

    _syncLiveTimer(
      holdingCount: summary.holdings.length,
      sort: sort,
    );

    emit(
      state.copyWith(
        status: PortfolioLoadStatus.ready,
        sortedSymbols: nextSymbols,
        holdings: tradingState.holdings,
        instruments: Map<String, InstrumentDefinition>.unmodifiable(instrumentMap),
        totalHoldingsCount: summary.holdings.length,
        sort: sort,
        searchQuery: searchQuery,
      ),
    );
  }

  List<String> _filterSymbols(PortfolioSummary summary, String query) {
    final normalized = query.trim().toLowerCase();
    if (normalized.isEmpty) {
      return summary.holdings.map((h) => h.symbol).toList(growable: false);
    }
    return summary.holdings
        .where((h) {
          if (h.symbol.toLowerCase().contains(normalized)) return true;
          final def = catalog.findBySymbol(h.symbol);
          if (def == null) return false;
          return def.displayName.toLowerCase().contains(normalized) ||
              def.homePrimaryTitle.toLowerCase().contains(normalized);
        })
        .map((h) => h.symbol)
        .toList(growable: false);
  }

  void _syncLiveTimer({
    required int holdingCount,
    required PortfolioSort sort,
  }) {
    // Keep timer active whenever there is at least 1 holding so the summary
    // card reflects live P&L moves and multi-row sorts stay accurate.
    if (holdingCount <= 0) {
      _liveRefreshTimer?.cancel();
      _liveRefreshTimer = null;
      return;
    }

    _liveRefreshTimer ??= Timer.periodic(
      const Duration(milliseconds: 350),
      (_) {
        if (!isClosed) {
          add(const PortfolioLiveSortTick());
        }
      },
    );
  }

  @override
  Future<void> close() {
    tradingRepository.state.removeListener(_onTradingRepositoryChanged);
    _liveRefreshTimer?.cancel();
    summaryNotifier.dispose();
    return super.close();
  }
}
