import 'package:flutter/material.dart';
import '../models/chat.dart';
import '../models/message.dart';
import 'chat_detail_screen.dart';

/// Экран списка чатов.
class ChatsScreen extends StatefulWidget {
  const ChatsScreen({super.key});

  @override
  State<ChatsScreen> createState() => _ChatsScreenState();
}

class _ChatsScreenState extends State<ChatsScreen> {
  final TextEditingController _searchController = TextEditingController();
  List<Chat> _chats = [];
  List<Chat> _filteredChats = [];

  @override
  void initState() {
    super.initState();
    _initializeChats();
    _filteredChats = _chats;
  }

  /// Инициализирует тестовые данные чатов.
  void _initializeChats() {
    _chats = [
      Chat(
        id: '1',
        name: 'Виктор Власов',
        avatarInitials: 'ВВ',
        avatarColor: '4CAF50',
        lastMessage: 'Вы: Уже сделал?',
        lastMessageTime: 'Вчера',
        isOnline: true,
        messages: [
          Message(
            id: '1',
            text: 'Сделай мне кофе, пожалуйста',
            timestamp: DateTime(2022, 1, 27, 21, 41),
            isSentByMe: false,
          ),
          Message(
            id: '2',
            text: 'Хорошо',
            timestamp: DateTime(2022, 1, 27, 21, 41),
            isSentByMe: true,
          ),
          Message(
            id: '3',
            text: 'Уже сделал?',
            timestamp: DateTime.now(),
            isSentByMe: true,
          ),
        ],
      ),
      Chat(
        id: '2',
        name: 'Саша Алексеев',
        avatarInitials: 'СА',
        avatarColor: 'FF5722',
        lastMessage: 'Вы: Я готов',
        lastMessageTime: '12.01.22',
        messages: [
          Message(
            id: '1',
            text: 'Я готов',
            timestamp: DateTime(2022, 1, 12),
            isSentByMe: true,
          ),
        ],
      ),
      Chat(
        id: '3',
        name: 'Пётр Жаринов',
        avatarInitials: 'ПЖ',
        avatarColor: '2196F3',
        lastMessage: 'Вы: Я вышел',
        lastMessageTime: '2 минуты назад',
        messages: [
          Message(
            id: '1',
            text: 'Я вышел',
            timestamp: DateTime.now().subtract(const Duration(minutes: 2)),
            isSentByMe: true,
          ),
        ],
      ),
      Chat(
        id: '4',
        name: 'Алина Жукова',
        avatarInitials: 'АЖ',
        avatarColor: 'FF9800',
        lastMessage: 'Вы: Я вышел',
        lastMessageTime: '09:23',
        messages: [
          Message(
            id: '1',
            text: 'Я вышел',
            timestamp: DateTime.now().subtract(const Duration(hours: 3)),
            isSentByMe: true,
          ),
        ],
      ),
    ];
  }

  void _filterChats(String query) {
    setState(() {
      if (query.isEmpty) {
        _filteredChats = _chats;
      } else {
        _filteredChats = _chats
            .where(
              (chat) => chat.name.toLowerCase().contains(query.toLowerCase()),
            )
            .toList();
      }
    });
  }

  /// Возвращает цвет аватара по шестнадцатеричному коду.
  Color _getAvatarColor(String colorHex) {
    return Color(int.parse('FF$colorHex', radix: 16));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text(
          'Чаты',
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w700,
            color: Colors.black,
          ),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: TextField(
              controller: _searchController,
              onChanged: _filterChats,
              decoration: InputDecoration(
                hintText: 'Поиск',
                prefixIcon: const Icon(Icons.search, color: Color(0xFF9E9E9E)),
                filled: true,
                fillColor: const Color(0xFFF5F5F5),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
          const Divider(),
          Expanded(
            child: ListView.builder(
              itemCount: _filteredChats.length,
              itemBuilder: (context, index) {
                final chat = _filteredChats[index];
                return InkWell(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ChatDetailScreen(
                          chat: chat,
                          onMessageSent: (message) {
                            setState(() {
                              final chatIndex = _chats.indexWhere(
                                (c) => c.id == chat.id,
                              );
                              if (chatIndex != -1) {
                                _chats[chatIndex] = _chats[chatIndex].copyWith(
                                  messages: [
                                    ..._chats[chatIndex].messages,
                                    message,
                                  ],
                                  lastMessage: 'Вы: ${message.text}',
                                  lastMessageTime: _formatTime(
                                    message.timestamp,
                                  ),
                                );
                              }
                            });
                          },
                        ),
                      ),
                    );
                  },
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16.0,
                          vertical: 8.0,
                        ),
                        child: Row(
                          children: [
                            Stack(
                              children: [
                                CircleAvatar(
                                  radius: 28,
                                  backgroundColor: _getAvatarColor(
                                    chat.avatarColor,
                                  ),
                                  child: Text(
                                    chat.avatarInitials,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                if (chat.isOnline)
                                  Positioned(
                                    right: 0,
                                    bottom: 0,
                                    child: Container(
                                      width: 16,
                                      height: 16,
                                      decoration: BoxDecoration(
                                        color: Colors.green,
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: Colors.white,
                                          width: 2,
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        chat.name,
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      Text(
                                        chat.lastMessageTime,
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: Color(0xFF9E9E9E),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    chat.lastMessage,
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: Colors.grey[600],
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),

                      Padding(
                        padding: const EdgeInsets.only(
                          left: 20.0,
                          right: 20.0,
                        ),
                        child: Divider(
                          height: 1,
                          thickness: 1,
                          color: Color(
                            0xFFE0E0E0,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  /// Форматирует время для отображения в списке чатов.
  String _formatTime(DateTime time) {
    final now = DateTime.now();
    final difference = now.difference(time);

    if (difference.inMinutes < 60) {
      return '${difference.inMinutes} минут назад';
    } else if (difference.inHours < 24) {
      return '${time.hour}:${time.minute.toString().padLeft(2, '0')}';
    } else if (difference.inDays < 7) {
      return 'Вчера';
    } else {
      return '${time.day}.${time.month.toString().padLeft(2, '0')}.${time.year.toString().substring(2)}';
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
}
