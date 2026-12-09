import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:trade_021/features/market/domain/usecases/get_market.dart';
import 'package:trade_021/features/market/presentation/bloc/market_event.dart';
import 'package:trade_021/features/market/presentation/bloc/market_state.dart';

class MarketBloc extends Bloc<MarketEvent, MarketState> {
  final GetMarket getMarket;

  MarketBloc({required this.getMarket}) : super(MarketInitial()) {
    on<MarketEvent>((event, emit) {
      // TODO: implement event handler
    });
  }
}
