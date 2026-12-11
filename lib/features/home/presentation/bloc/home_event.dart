import 'package:equatable/equatable.dart';
import 'home_state.dart';

sealed class HomeEvent extends Equatable {
  const HomeEvent();

  @override
  List<Object> get props => [];
}

final class HomeInitialized extends HomeEvent {
  const HomeInitialized();
}

final class HomeSearchQueryChanged extends HomeEvent {
  final String query;

  const HomeSearchQueryChanged(this.query);

  @override
  List<Object> get props => [query];
}

final class HomeFilterChanged extends HomeEvent {
  final HomeStockFilter filter;

  const HomeFilterChanged(this.filter);

  @override
  List<Object> get props => [filter];
}

final class HomeStateResetRequested extends HomeEvent {
  const HomeStateResetRequested();
}

final class HomeWatchlistsSynced extends HomeEvent {
  const HomeWatchlistsSynced();
}
