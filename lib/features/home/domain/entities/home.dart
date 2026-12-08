import 'package:equatable/equatable.dart';

abstract class Home extends Equatable {
  const Home();

  String get id;
  String get name;

  @override
  List<Object?> get props => [id, name];
}
