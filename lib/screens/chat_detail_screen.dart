import 'dart:typed_data';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/chat.dart';
import '../models/message.dart';

/// Экран деталей чата.
class ChatDetailScreen extends StatefulWidget {
  final Chat chat;
  final Function(Message) onMessageSent;

  const ChatDetailScreen({
    super.key,
    required this.chat,
    required this.onMessageSent,
  });

  @override
  State<ChatDetailScreen> createState() => _ChatDetailScreenState();
}

class _ChatDetailScreenState extends State<ChatDetailScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  late List<Message> _messages;

  @override
  void initState() {
    super.initState();
    _messages = List.from(widget.chat.messages);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollToBottom();
    });
  }

  /// Прокручивает список сообщений в конец.
  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  /// Отправляет текстовое сообщение.
  void _sendMessage() {
    if (_messageController.text.trim().isEmpty) return;

    final newMessage = Message(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      text: _messageController.text.trim(),
      timestamp: DateTime.now(),
      isSentByMe: true,
      isRead: true,
    );

    setState(() {
      _messages.add(newMessage);
    });

    widget.onMessageSent(newMessage);
    _messageController.clear();

    Future.delayed(const Duration(milliseconds: 100), () {
      _scrollToBottom();
    });
  }

  /// Выбирает файл (изображение или видео) для отправки.
  void _pickFile() async {
    final result = await FilePicker.platform.pickFiles(type: FileType.media);

    if (result != null && result.files.single.bytes != null) {
      final file = result.files.single;
      final fileType = file.extension?.toLowerCase();
      MessageType messageType;
      Widget mediaWidget;

      if (['jpg', 'jpeg', 'png', 'gif'].contains(fileType)) {
        messageType = MessageType.image;
        mediaWidget = Image.memory(file.bytes!, fit: BoxFit.cover);
      } else if (['mp4', 'mov', 'avi'].contains(fileType)) {
        messageType = MessageType.video;
        mediaWidget = Row(
          children: [
            const Icon(Icons.videocam, color: Colors.black),
            const SizedBox(width: 8),
            Text(file.name, style: const TextStyle(color: Colors.black)),
          ],
        );
      } else {
        return;
      }

      final newMessage = Message(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        text: _messageController.text.trim(),
        timestamp: DateTime.now(),
        isSentByMe: true,
        isRead: true,
        type: messageType,
        mediaUrl: 'memory://${file.name}',
        mediaName: file.name,
        mediaBytes: file.bytes,
      );
      _messageController.clear();

      setState(() {
        _messages.add(newMessage);
      });

      widget.onMessageSent(newMessage);

      Future.delayed(const Duration(milliseconds: 100), () {
        _scrollToBottom();
      });
    }
  }

  String _formatMessageTime(DateTime time) {
    return DateFormat('HH:mm').format(time);
  }

  /// Возвращает цвет аватара по шестнадцатеричному коду.
  Color _getAvatarColor(String colorHex) {
    return Color(int.parse('FF$colorHex', radix: 16));
  }

  /// Форматирует дату для отображения в списке сообщений.
  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays == 0) {
      return 'Сегодня';
    } else if (difference.inDays == 1) {
      return 'Вчера';
    } else {
      return DateFormat('dd.MM.yy').format(date);
    }
  }

  List<Widget> _buildMessagesList() {
    List<Widget> messageWidgets = [];
    DateTime? lastDate;

    for (int i = 0; i < _messages.length; i++) {
      final message = _messages[i];
      final messageDate = DateTime(
        message.timestamp.year,
        message.timestamp.month,
        message.timestamp.day,
      );

      if (lastDate == null || !_isSameDay(lastDate, messageDate)) {
        messageWidgets.add(
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Row(
              children: [
                const Expanded(child: Divider()),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Text(
                    _formatDate(messageDate),
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF9E9E9E),
                    ),
                  ),
                ),
                const Expanded(child: Divider()),
              ],
            ),
          ),
        );

        lastDate = messageDate;
      }

      messageWidgets.add(_buildMessageBubble(message));
    }

    return messageWidgets;
  }

  /// Проверяет, совпадают ли две даты (без учета времени).
  bool _isSameDay(DateTime date1, DateTime date2) {
    return date1.year == date2.year &&
        date1.month == date2.month &&
        date1.day == date2.day;
  }

  /// Строит виджет "пузырь" сообщения.
  Widget _buildMessageBubble(Message message) {
    final isSentByMe = message.isSentByMe;
    final isMedia = message.type != MessageType.text;

    Widget messageContent;
    switch (message.type) {
      case MessageType.image:
        messageContent = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: message.mediaBytes != null
                  ? Image.memory(
                      message.mediaBytes!,
                      fit: BoxFit.cover,
                      width:
                          MediaQuery.of(context).size.width *
                          0.72,
                    )
                  : const Icon(Icons.broken_image, size: 100),
            ),

            if (message.text.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 8.0),
                child: Text(
                  message.text,
                  style: TextStyle(
                    color: isSentByMe ? Colors.black : Colors.black,
                    fontSize: 15,
                  ),
                ),
              ),
          ],
        );
        break;
      case MessageType.video:
        messageContent = Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.videocam,
              color: isSentByMe
                  ? Colors.black.withOpacity(0.6)
                  : const Color(0xFF757575),
            ),
            const SizedBox(width: 8),
            Text(
              message.mediaName ?? 'Видео',
              style: TextStyle(color: isSentByMe ? Colors.black : Colors.black),
            ),
          ],
        );
        break;
      case MessageType.text:
      default:
        messageContent = Text(
          message.text,
          style: TextStyle(
            color: isSentByMe ? Colors.black : Colors.black,
            fontSize: 15,
          ),
        );
        break;
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
      child: Row(
        mainAxisAlignment: isSentByMe
            ? MainAxisAlignment.end
            : MainAxisAlignment.start,
        children: [
          Flexible(
            child: Container(
              constraints: BoxConstraints(
                maxWidth: MediaQuery.of(context).size.width * 0.7,
              ),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: isSentByMe
                    ? const Color(0xFF34C759)
                    : Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: isSentByMe
                    ? null
                    : Border.all(
                        color: const Color(0xFFE6E6E6),
                      ),
                boxShadow: isSentByMe
                    ? null
                    : [
                        const BoxShadow(
                          color: Color.fromRGBO(0, 0, 0, .02),
                          blurRadius: 2,
                          offset: Offset(0, 1),
                        ),
                      ],
              ),

              child: Column(
                crossAxisAlignment: isSentByMe
                    ? CrossAxisAlignment.end
                    : CrossAxisAlignment.start,
                children: [
                  messageContent,
                  const SizedBox(height: 4),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _formatMessageTime(message.timestamp),
                        style: TextStyle(
                          fontSize: 11,
                          color: isSentByMe
                              ? Colors.black.withOpacity(.65)
                              : const Color(0xFF9E9E9E),
                        ),
                      ),
                      if (isSentByMe) ...[
                        const SizedBox(width: 4),
                        Icon(
                          message.isRead ? Icons.done_all : Icons.done,
                          size: 16,
                          color: Colors.black.withOpacity(.65),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: Row(
          children: [
            CircleAvatar(
              radius: 20,
              backgroundColor: _getAvatarColor(widget.chat.avatarColor),
              child: Text(
                widget.chat.avatarInitials,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.chat.name,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.black,
                  ),
                ),
                if (widget.chat.isOnline)
                  const Text(
                    'В сети',
                    style: TextStyle(fontSize: 12, color: Color(0xFF9E9E9E)),
                  ),
              ],
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              controller: _scrollController,
              children: _buildMessagesList(),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            decoration: const BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Color.fromRGBO(0, 0, 0, 0.05),
                  spreadRadius: 1,
                  blurRadius: 3,
                  offset: Offset(0, -1),
                ),
              ],
            ),
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.attach_file, color: Color(0xFF757575)),
                  onPressed: _pickFile,
                ),
                Expanded(
                  child: TextField(
                    controller: _messageController,
                    decoration: InputDecoration(
                      hintText: 'Сообщение',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: const BorderSide(style: BorderStyle.none),
                      ),
                      filled: true,
                      fillColor: const Color(0xFFF5F5F5),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                    ),
                    onSubmitted: (_) => _sendMessage(),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.mic, color: Color(0xFF757575)),
                  onPressed: () {},
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }
}
