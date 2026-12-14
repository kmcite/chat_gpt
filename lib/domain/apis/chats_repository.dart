import 'package:chat_gpt/domain/models/chat.dart';
import 'package:chat_gpt/utils/provider.dart';
import 'package:chat_gpt/utils/reactive.dart';
import 'package:shared_database/shared_database.dart';

mixin _CollectionRepo<T> on Object {
  Signal<Iterable<T>> get signal;
  String get collection;
  T fromRecord(SharedRecord record);
  Map<String, dynamic> toJson(T item);
  String idOf(T item);

  Iterable<T> get value => signal.value;
  Iterable<T> call() => value;
  void update(Iterable<T> items) => signal.value = items;

  Future<void> _refreshTail = Future.value();

  Future<void> refresh() {
    final run = _refreshTail.then((_) => _doRefresh());
    _refreshTail = run.catchError((_) {});
    return run;
  }

  Future<void> _doRefresh() async {
    final records = await SharedDatabase.getAll(collection);
    update([for (final r in records) fromRecord(r)]);
  }

  Future<void> put(T item) async {
    await SharedDatabase.put(collection, toJson(item), id: idOf(item));
    await refresh();
  }

  Future<void> remove(T item) async {
    await SharedDatabase.removeById(collection, idOf(item));
    await refresh();
  }
}

class ChatsRepository with _CollectionRepo<Chat> {
  @override
  final signal = Signal<Iterable<Chat>>(const []);

  ChatsRepository() {
    refresh().ignore();
  }

  @override
  String get collection => 'chats';

  @override
  Chat fromRecord(SharedRecord record) =>
      Chat.fromJson(record.data, id: record.id);

  @override
  Map<String, dynamic> toJson(Chat item) => item.toJson();

  @override
  String idOf(Chat item) => item.id;
}

class MessagesRepository with _CollectionRepo<Message> {
  @override
  final signal = Signal<Iterable<Message>>(const []);

  MessagesRepository() {
    refresh().ignore();
  }

  @override
  String get collection => 'messages';

  @override
  Message fromRecord(SharedRecord record) =>
      Message.fromJson(record.data, id: record.id);

  @override
  Map<String, dynamic> toJson(Message item) => item.toJson();

  @override
  String idOf(Message item) => item.id;
}

class CurrentChatRepository {
  final signal = Signal<Chat?>(null);

  Chat? get value => signal.value;
  Chat? call() => value;
  void update(Chat? chat) => signal.value = chat;
}

final chatsRepositoryProvider = provider((_) => ChatsRepository());
final messagesRepositoryProvider = provider((_) => MessagesRepository());
final currentChatRepositoryProvider = provider(
  (_) => CurrentChatRepository(),
);