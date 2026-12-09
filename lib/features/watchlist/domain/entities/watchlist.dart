import 'package:equatable/equatable.dart';

abstract class Watchlist extends Equatable {
  const Watchlist();

  String get id;
  String get name;

  @override
  List<Object?> get props => [id, name];
}
