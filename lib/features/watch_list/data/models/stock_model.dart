import '../../domain/entities/stock.dart';

class StockModel extends Stock {
  const StockModel({
    required super.symbol,
    required super.companyName,
    required super.startingPrice,
  });

  factory StockModel.fromJson(Map<String, dynamic> json) {
    return StockModel(
      symbol: json['symbol'],
      companyName: json['companyName'],
      startingPrice: (json['startingPrice'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'symbol': symbol,
      'companyName': companyName,
      'startingPrice': startingPrice,
    };
  }
}