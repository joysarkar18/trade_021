import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:trade_021/features/home/domain/usecases/get_home.dart';
import 'package:trade_021/features/home/presentation/bloc/home_event.dart';
import 'package:trade_021/features/home/presentation/bloc/home_state.dart';

class HomeBloc extends Bloc<HomeEvent, HomeState> {
  final GetHome getHome;

  HomeBloc({required this.getHome}) : super(HomeInitial()) {
    on<HomeEvent>((event, emit) {
      // TODO: implement event handler
    });
  }
}
