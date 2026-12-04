import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../domain/entities/account_snapshot.dart';
import 'models/account_json_mapper.dart';

/// Stores the whole account under ONE key, so a save is all-or-nothing.
class AccountLocalDataSource {
  static const String storageKey = 'account_v1';

  final SharedPreferences preferences;

  AccountLocalDataSource(this.preferences);

  /// Returns null when nothing is saved yet or the saved data is unreadable.
  AccountSnapshot? read() {
    final String? raw = preferences.getString(storageKey);
    if (raw == null || raw.isEmpty) return null;

    try {
      final Map<String, dynamic> json = Map<String, dynamic>.from(jsonDecode(raw) as Map);
      return AccountJsonMapper.fromJson(json);
    } catch (error) {
      // Corrupt or incompatible data: start fresh rather than crash on launch.
      debugPrint('AccountLocalDataSource: could not read saved account ($error)');
      return null;
    }
  }

  Future<void> write(AccountSnapshot snapshot) async {
    final String encoded = jsonEncode(AccountJsonMapper.toJson(snapshot));
    final bool saved = await preferences.setString(storageKey, encoded);
    if (!saved) {
      throw Exception('Could not save your account. Please try again.');
    }
  }
}
