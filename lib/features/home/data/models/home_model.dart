import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:trade_021/features/home/domain/entities/home.dart';

part 'home_model.freezed.dart';
part 'home_model.g.dart';

@freezed
abstract class HomeModel extends Home with _$HomeModel {
  const HomeModel._();

  const factory HomeModel({
    required String id,
    required String name,
  }) = _HomeModel;

  factory HomeModel.fromJson(Map<String, dynamic> json) =>
      _$HomeModelFromJson(json);
}
