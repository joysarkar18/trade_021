import 'package:equatable/equatable.dart';
import 'package:trade_021/features/portfolio/domain/entities/portfolio_sort.dart';

sealed class PortfolioEvent extends Equatable {
  const PortfolioEvent();

  @override
  List<Object> get props => [];
}

final class PortfolioRestored extends PortfolioEvent {
  const PortfolioRestored();
}

final class PortfolioSortChanged extends PortfolioEvent {
  final PortfolioSort sort;

  const PortfolioSortChanged(this.sort);

  @override
  List<Object> get props => [sort];
}

final class PortfolioSearchChanged extends PortfolioEvent {
  final String query;

  const PortfolioSearchChanged(this.query);

  @override
  List<Object> get props => [query];
}

final class PortfolioRefreshRequested extends PortfolioEvent {
  const PortfolioRefreshRequested();
}

final class PortfolioTradingStateUpdated extends PortfolioEvent {
  const PortfolioTradingStateUpdated();
}

final class PortfolioLiveSortTick extends PortfolioEvent {
  const PortfolioLiveSortTick();
}
