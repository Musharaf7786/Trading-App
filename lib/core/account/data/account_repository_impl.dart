import 'dart:async';

import '../domain/account_repository.dart';
import '../domain/entities/account_snapshot.dart';
import 'account_local_datasource.dart';

class AccountRepositoryImpl implements AccountRepository {
  final AccountLocalDataSource localDataSource;

  final StreamController<AccountSnapshot> _changes = StreamController<AccountSnapshot>.broadcast();

  AccountSnapshot _current = AccountSnapshot.initial();

  AccountRepositoryImpl(this.localDataSource);

  @override
  Future<void> load() async {
    _current = localDataSource.read() ?? AccountSnapshot.initial();
    _changes.add(_current);
  }

  @override
  AccountSnapshot get current => _current;

  @override
  Stream<AccountSnapshot> get changes => _changes.stream;

  @override
  Future<void> save(AccountSnapshot snapshot) async {
    // Write first: if persisting fails, the in-memory state is left untouched
    // and the caller sees the error.
    await localDataSource.write(snapshot);
    _current = snapshot;
    _changes.add(snapshot);
  }
}
