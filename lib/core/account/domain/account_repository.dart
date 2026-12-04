import 'entities/account_snapshot.dart';

/// Persistent store for the user's wallet, holdings and order history.
abstract class AccountRepository {
  /// Restores the saved account (or creates a fresh one). Call once at start-up.
  Future<void> load();

  /// The latest account state, available synchronously after [load].
  AccountSnapshot get current;

  /// Emits every time the account changes (after it has been saved).
  Stream<AccountSnapshot> get changes;

  /// Persists [snapshot] and, only if that succeeds, makes it current.
  Future<void> save(AccountSnapshot snapshot);
}
