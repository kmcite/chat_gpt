import 'package:chat_gpt/domain/models/random_id.dart';

class Message {
  String id = randomId;
  String message = '';
  String? chatId;

  /// Owner — the user who sent/received this message.
  String? userId;

  /// 'user' or 'ai' — drives bubble alignment and styling.
  String role = 'user';

  Message();

  Message.fromJson(Map<String, dynamic> json, {String? id}) {
    this.id = id ?? json['id'] ?? randomId;
    message = json['message'] ?? '';
    chatId = json['chatId'];
    userId = json['userId'];
    role = json['role'] ?? 'user';
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'message': message,
      'chatId': chatId,
      'userId': userId,
      'role': role,
    };
  }
}

class Chat {
  String id = randomId;
  String title = '';

  /// Owner — the user this conversation belongs to. `null` on chats created
  /// before ownership existed; those stay visible to everyone.
  String? userId;

  Chat();

  Chat.fromJson(Map<String, dynamic> json, {String? id}) {
    this.id = id ?? json['id'] ?? randomId;
    title = json['title'] ?? '';
    userId = json['userId'];
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'userId': userId,
    };
  }
}
