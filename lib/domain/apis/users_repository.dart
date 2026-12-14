import 'package:chat_gpt/domain/models/user.dart';
import 'package:chat_gpt/utils/provider.dart';
import 'package:chat_gpt/utils/reactive.dart';
import 'package:shared_database/shared_database.dart';

/// Registered users backed by the `copilot_users` collection.
class UsersRepository {
  final signal = Signal<Iterable<User>>(const []);

  String get collection => 'copilot_users';

  Iterable<User> get value => signal.value;
  Iterable<User> call() => value;
  void update(Iterable<User> users) => signal.value = users;

  UsersRepository() {
    refresh().ignore();
  }

  Future<void> _refreshTail = Future.value();

  Future<void> refresh() {
    final run = _refreshTail.then((_) => _doRefresh());
    _refreshTail = run.catchError((_) {});
    return run;
  }

  Future<void> _doRefresh() async {
    final records = await SharedDatabase.getAll(collection);
    update([for (final r in records) User.fromJson(r.data, id: r.id)]);
  }

  Future<User?> get(String id) async {
    final record = await SharedDatabase.getById(collection, id);
    return record == null ? null : User.fromJson(record.data, id: record.id);
  }

  Future<void> put(User user) async {
    await SharedDatabase.put(collection, user.toJson(), id: user.id);
    await refresh();
  }

  Future<void> remove(User user) async {
    await SharedDatabase.removeById(collection, user.id);
    await refresh();
  }
}

final usersRepositoryProvider = provider((_) => UsersRepository());