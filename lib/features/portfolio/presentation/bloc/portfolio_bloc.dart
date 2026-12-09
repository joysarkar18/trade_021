import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:trade_021/features/portfolio/domain/usecases/get_portfolio.dart';
import 'package:trade_021/features/portfolio/presentation/bloc/portfolio_event.dart';
import 'package:trade_021/features/portfolio/presentation/bloc/portfolio_state.dart';

class PortfolioBloc extends Bloc<PortfolioEvent, PortfolioState> {
  final GetPortfolio getPortfolio;

  PortfolioBloc({required this.getPortfolio}) : super(PortfolioInitial()) {
    on<PortfolioEvent>((event, emit) {
      // TODO: implement event handler
    });
  }
}
