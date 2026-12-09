import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:trade_021/features/market/domain/entities/market.dart';

part 'market_model.freezed.dart';
part 'market_model.g.dart';

@freezed
abstract class MarketModel extends Market with _$MarketModel {
  const MarketModel._();

  const factory MarketModel({
    required String id,
    required String name,
  }) = _MarketModel;

  factory MarketModel.fromJson(Map<String, dynamic> json) =>
      _$MarketModelFromJson(json);
}
