import 'dart:typed_data';

/// Типы медиа-контента для сообщений.
enum MessageType {
  text,
  image,
  video,
}

/// Модель сообщения.
class Message {
  final String id;
  final String text;
  final DateTime timestamp;
  final bool isSentByMe;
  final bool isRead;
  final MessageType type;
  final String? mediaUrl;
  final String? mediaName;
  final Uint8List? mediaBytes;

  Message({
    required this.id,
    required this.text,
    required this.timestamp,
    required this.isSentByMe,
    this.isRead = false,
    this.type = MessageType.text,
    this.mediaUrl,
    this.mediaName,
    this.mediaBytes,
  });

  Message copyWith({
    String? id,
    String? text,
    DateTime? timestamp,
    bool? isSentByMe,
    bool? isRead,
    MessageType? type,
    String? mediaUrl,
    String? mediaName,
    Uint8List? mediaBytes,
  }) {
    return Message(
      id: id ?? this.id,
      text: text ?? this.text,
      timestamp: timestamp ?? this.timestamp,
      isSentByMe: isSentByMe ?? this.isSentByMe,
      isRead: isRead ?? this.isRead,
      type: type ?? this.type,
      mediaUrl: mediaUrl ?? this.mediaUrl,
      mediaName: mediaName ?? this.mediaName,
      mediaBytes: mediaBytes ?? this.mediaBytes,
    );
  }
}
