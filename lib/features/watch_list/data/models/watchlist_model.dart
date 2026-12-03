import '../../domain/entities/watchlist.dart';

class WatchlistModel extends Watchlist {
  const WatchlistModel({
    required super.id,
    required super.name,
    required super.stockSymbols,
  });

  factory WatchlistModel.fromJson(Map<String, dynamic> json) {
    return WatchlistModel(
      id: json['id'],
      name: json['name'],
      stockSymbols: List<String>.from(
        json['stockSymbols'] ?? [],
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'stockSymbols': stockSymbols,
    };
  }
}