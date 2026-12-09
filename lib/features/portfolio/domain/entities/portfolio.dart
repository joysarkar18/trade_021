import 'package:equatable/equatable.dart';

abstract class Portfolio extends Equatable {
  const Portfolio();

  String get id;
  String get name;

  @override
  List<Object?> get props => [id, name];
}
