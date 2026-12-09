import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:trade_021/features/portfolio/domain/entities/portfolio.dart';

part 'portfolio_model.freezed.dart';
part 'portfolio_model.g.dart';

@freezed
abstract class PortfolioModel extends Portfolio with _$PortfolioModel {
  const PortfolioModel._();

  const factory PortfolioModel({
    required String id,
    required String name,
  }) = _PortfolioModel;

  factory PortfolioModel.fromJson(Map<String, dynamic> json) =>
      _$PortfolioModelFromJson(json);
}
