import 'package:equatable/equatable.dart';

abstract class Orders extends Equatable {
  const Orders();

  String get id;
  String get name;

  @override
  List<Object?> get props => [id, name];
}
