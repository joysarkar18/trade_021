import 'dart:developer' as developer;
import 'package:flutter_bloc/flutter_bloc.dart';

/// Global BlocObserver for logging state transitions and errors.
class AppBlocObserver extends BlocObserver {
  @override
  void onChange(BlocBase bloc, Change change) {
    super.onChange(bloc, change);
    developer.log('onChange(${bloc.runtimeType}, $change)', name: 'BLoC');
  }

  @override
  void onError(BlocBase bloc, Object error, StackTrace stackTrace) {
    developer.log('onError(${bloc.runtimeType}, $error)',
        name: 'BLoC', error: error, stackTrace: stackTrace);
    super.onError(bloc, error, stackTrace);
  }
}
