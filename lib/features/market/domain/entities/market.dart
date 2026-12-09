import 'package:equatable/equatable.dart';

abstract class Market extends Equatable {
  const Market();

  String get id;
  String get name;

  @override
  List<Object?> get props => [id, name];
}
