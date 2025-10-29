import 'message.dart';

/// Модель чата.
class Chat {
  final String id;
  final String name;
  final String avatarInitials;
  final String avatarColor;
  final String lastMessage;
  final String lastMessageTime;
  final bool isOnline;
  final List<Message> messages;

  Chat({
    required this.id,
    required this.name,
    required this.avatarInitials,
    required this.avatarColor,
    required this.lastMessage,
    required this.lastMessageTime,
    this.isOnline = false,
    this.messages = const [],
  });

  Chat copyWith({
    String? id,
    String? name,
    String? avatarInitials,
    String? avatarColor,
    String? lastMessage,
    String? lastMessageTime,
    bool? isOnline,
    List<Message>? messages,
  }) {
    return Chat(
      id: id ?? this.id,
      name: name ?? this.name,
      avatarInitials: avatarInitials ?? this.avatarInitials,
      avatarColor: avatarColor ?? this.avatarColor,
      lastMessage: lastMessage ?? this.lastMessage,
      lastMessageTime: lastMessageTime ?? this.lastMessageTime,
      isOnline: isOnline ?? this.isOnline,
      messages: messages ?? this.messages,
    );
  }
}
