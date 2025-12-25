import 'dart:io';

enum MessageContentType { text, image, date, typing }

class ChatMessage {
  final MessageContentType type;
  final String? text;
  final bool isMe;
  final String? senderName;
  final String? avatarUrl;
  final DateTime timestamp;
  final File? imageFile;
  final String? imageUrl;

  ChatMessage._({
    required this.type,
    this.text,
    required this.isMe,
    this.senderName,
    this.avatarUrl,
    DateTime? timestamp,
    this.imageFile,
    this.imageUrl,
  }) : timestamp = timestamp ?? DateTime.now();

  factory ChatMessage.text({
    required String text,
    required bool isMe,
    String? senderName,
    String? avatarUrl,
    DateTime? timestamp,
  }) {
    return ChatMessage._(
      type: MessageContentType.text,
      text: text,
      isMe: isMe,
      senderName: senderName,
      avatarUrl: avatarUrl,
      timestamp: timestamp,
    );
  }

  factory ChatMessage.image({
    required bool isMe,
    File? imageFile,
    String? imageUrl,
    DateTime? timestamp,
  }) {
    return ChatMessage._(
      type: MessageContentType.image,
      isMe: isMe,
      imageFile: imageFile,
      imageUrl: imageUrl,
      timestamp: timestamp,
    );
  }

  factory ChatMessage.dateMarker(String label) {
    return ChatMessage._(
      type: MessageContentType.date,
      text: label,
      isMe: false,
    );
  }

  factory ChatMessage.typing({
    required String senderName,
    required String avatarUrl,
  }) {
    return ChatMessage._(
      type: MessageContentType.typing,
      text: 'is typing',
      isMe: false,
      senderName: senderName,
      avatarUrl: avatarUrl,
    );
  }
}

class MessageThread {
  final String name;
  final String avatarUrl;
  String lastMessage;
  String timeLabel;
  String statusLabel;
  bool isRead;
  final List<ChatMessage> messages;

  MessageThread({
    required this.name,
    required this.avatarUrl,
    required this.lastMessage,
    required this.timeLabel,
    required this.statusLabel,
    required this.isRead,
    required this.messages,
  });
}
