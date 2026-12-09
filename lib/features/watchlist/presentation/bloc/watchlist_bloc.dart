import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:trade_021/features/watchlist/domain/usecases/get_watchlist.dart';
import 'package:trade_021/features/watchlist/presentation/bloc/watchlist_event.dart';
import 'package:trade_021/features/watchlist/presentation/bloc/watchlist_state.dart';

class WatchlistBloc extends Bloc<WatchlistEvent, WatchlistState> {
  final GetWatchlist getWatchlist;

  WatchlistBloc({required this.getWatchlist}) : super(WatchlistInitial()) {
    on<WatchlistEvent>((event, emit) {
      // TODO: implement event handler
    });
  }
}
