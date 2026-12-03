import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/watchlist_model.dart';

class WatchlistLocalDataSource {

  static const String _storageKey = 'saved_watchlists';

  final SharedPreferences preferences;

  WatchlistLocalDataSource(this.preferences);

  Future<List<WatchlistModel>> getWatchlists() async {

    final String? data = preferences.getString(_storageKey);

    if (data == null || data.isEmpty) {
      return [];
    }

    final List<dynamic> decoded = jsonDecode(data);

    return decoded
        .map(
          (item) => WatchlistModel.fromJson(
        Map<String, dynamic>.from(item),
      ),
    )
        .toList();
  }

  Future<void> saveWatchlists(
      List<WatchlistModel> watchlists,
      ) async {

    final String encoded = jsonEncode(
      watchlists.map((item) => item.toJson()).toList(),
    );

    await preferences.setString(_storageKey, encoded);
  }
}