import 'package:chat_gpt/domain/apis/users_repository.dart';
import 'package:chat_gpt/domain/models/user.dart';
import 'package:chat_gpt/utils/provider.dart';
import 'package:chat_gpt/utils/reactive.dart';
import 'package:shared_database/shared_database.dart';

class Authentication {
  User? user;

  String? get id => user?.id;
  String get userName => user?.name ?? '';
  bool get authenticated => user != null;
}

class AuthenticationRepository {
  AuthenticationRepository(this.users) {
    _restoreSession();
  }

  final signal = Signal<Authentication>(Authentication());
  final UsersRepository users;

  static const _sessionCollection = 'session';
  static const _sessionId = 'current';

  Authentication get value => signal.value;
  Authentication call() => value;
  void update(Authentication auth) => signal.value = auth;

  Future<void> _restoreSession() async {
    final record = await SharedDatabase.getById(
      _sessionCollection,
      _sessionId,
    );
    final userId = record?.data['userId'];
    if (userId is! String) return;
    await users.refresh();
    final user = await users.get(userId);
    if (user != null) update(Authentication()..user = user);
  }

  static bool _emailMatches(String a, String b) =>
      a.trim().toLowerCase() == b.trim().toLowerCase();

  Future<bool> login(String email, String password) async {
    await users.refresh();
    for (final user in users()) {
      if (_emailMatches(user.email, email) && user.password == password) {
        await _persistSession(user);
        update(Authentication()..user = user);
        return true;
      }
    }
    return false;
  }

  Future<bool> register(
    String name,
    String email,
    String password,
  ) async {
    await users.refresh();
    if (users().any((u) => _emailMatches(u.email, email))) return false;
    final user = User()
      ..name = name
      ..email = email
      ..password = password;
    await users.put(user);
    await _persistSession(user);
    update(Authentication()..user = user);
    return true;
  }

  bool get authenticated => value.authenticated;

  Future<void> _persistSession(User user) async {
    await SharedDatabase.put(
      _sessionCollection,
      {'userId': user.id},
      id: _sessionId,
    );
  }

  Future<void> logout() async {
    await SharedDatabase.removeById(_sessionCollection, _sessionId);
    update(Authentication());
  }
}

final authenticationRepositoryProvider = provider(
  (context) {
    return AuthenticationRepository(
      usersRepositoryProvider(context),
    );
  },
);