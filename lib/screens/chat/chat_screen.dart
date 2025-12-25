import 'dart:io';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uts_kelompok1/models/message_models.dart';

class ChatScreen extends StatefulWidget {
  final MessageThread thread;

  const ChatScreen({Key? key, required this.thread}) : super(key: key);

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  late final List<ChatMessage> _messages;
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final ImagePicker _picker = ImagePicker();
  final Random _random = Random();

  // List of random responses
  final List<String> _autoReplies = [
    'That sounds great!',
    'I agree with you!',
    'Interesting point!',
    'Tell me more about that',
    'That makes sense',
    'I see what you mean',
    'Awesome!',
    'Cool!',
    'Nice!',
    'Hm...',
    'Need to think about it',
    'Let me get back to you on that',
    'Perfect!',
    'Sounds good to me',
    'I like your idea',
    'That\'s helpful, thanks!',
    'Got it!',
    'Understood!',
    'Makes sense to me',
    'I\'m on board with that',
  ];

  @override
  void initState() {
    super.initState();
    _messages = widget.thread.messages;
    widget.thread.isRead = true;
    widget.thread.statusLabel = 'Read';
    WidgetsBinding.instance.addPostFrameCallback((_) => _animateToBottom());
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _animateToBottom() {
    if (!_scrollController.hasClients) return;
    _scrollController.animateTo(
      _scrollController.position.maxScrollExtent,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
    );
  }

  void _sendAutoReply() {
    // Get a random reply message
    final randomReply = _autoReplies[_random.nextInt(_autoReplies.length)];

    // Get random person from the existing messages
    final otherPeople = _messages
        .where((msg) =>
            !msg.isMe && msg.senderName != null && msg.avatarUrl != null)
        .toList();

    if (otherPeople.isEmpty) return;

    final randomPerson = otherPeople[_random.nextInt(otherPeople.length)];

    // Show typing indicator
    final typingIndicator = ChatMessage.typing(
      senderName: randomPerson.senderName!,
      avatarUrl: randomPerson.avatarUrl!,
    );

    setState(() {
      _messages.add(typingIndicator);
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => _animateToBottom());

    // Wait 2-3 seconds while "typing"
    Future.delayed(Duration(seconds: 2 + _random.nextInt(2)), () {
      if (!mounted) return;

      // Remove typing indicator
      setState(() {
        _messages.removeWhere((msg) => msg.type == MessageContentType.typing);
      });

      // Send actual reply
      final replyMessage = ChatMessage.text(
        text: randomReply,
        isMe: false,
        senderName: randomPerson.senderName,
        avatarUrl: randomPerson.avatarUrl,
      );

      setState(() {
        _messages.add(replyMessage);
        widget.thread.lastMessage = randomReply;
        widget.thread.timeLabel = 'Just now';
      });

      WidgetsBinding.instance.addPostFrameCallback((_) => _animateToBottom());
    });
  }

  void _sendTextMessage() {
    final text = _messageController.text.trim();
    if (text.isEmpty) {
      return;
    }

    final message = ChatMessage.text(text: text, isMe: true);
    setState(() {
      _messages.add(message);
      widget.thread.lastMessage = text;
      widget.thread.timeLabel = 'Just now';
      widget.thread.isRead = true;
      widget.thread.statusLabel = 'Read';
    });

    _messageController.clear();
    WidgetsBinding.instance.addPostFrameCallback((_) => _animateToBottom());

    // Send automatic reply after 1-3 seconds delay
    final delaySeconds = 1 + _random.nextInt(3);
    Future.delayed(Duration(seconds: delaySeconds), () {
      if (mounted) {
        _sendAutoReply();
      }
    });
  }

  Future<void> _pickImage() async {
    try {
      final XFile? picked = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );

      if (picked == null) {
        return;
      }

      final file = File(picked.path);
      final message = ChatMessage.image(isMe: true, imageFile: file);
      setState(() {
        _messages.add(message);
        widget.thread.lastMessage = 'Sent a photo';
        widget.thread.timeLabel = 'Just now';
        widget.thread.isRead = true;
        widget.thread.statusLabel = 'Read';
      });

      WidgetsBinding.instance.addPostFrameCallback((_) => _animateToBottom());
    } catch (_) {
      // Silently ignore picker errors for now.
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7FBF9),
      appBar: _buildAppBar(context),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final message = _messages[index];
                return Padding(
                  padding: EdgeInsets.only(
                      bottom: index == _messages.length - 1 ? 8 : 12),
                  child: _buildMessageBubble(message),
                );
              },
            ),
          ),
          _buildInputArea(),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      centerTitle: true,
      leadingWidth: 72,
      leading: Padding(
        padding: const EdgeInsets.only(left: 18, top: 8, bottom: 8),
        child: InkWell(
          borderRadius: BorderRadius.circular(22),
          onTap: () => Navigator.of(context).pop(),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: const Color(0xFFE5E7EB), width: 1.4),
            ),
            child: const Icon(Icons.arrow_back, color: Color(0xFF2C3E50)),
          ),
        ),
      ),
      title: const Text(
        'Messages',
        style: TextStyle(
          color: Color(0xFF111827),
          fontSize: 20,
          fontWeight: FontWeight.w700,
        ),
      ),
      bottom: const PreferredSize(
        preferredSize: Size.fromHeight(1),
        child: Divider(height: 1, thickness: 1, color: Color(0xFFE5E7EB)),
      ),
    );
  }

  Widget _buildMessageBubble(ChatMessage message) {
    if (message.type == MessageContentType.date) {
      return Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: const Color(0xFFE5E7EB),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            message.text ?? '',
            style: const TextStyle(
              color: Color(0xFF6B7280),
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      );
    }

    final bool isMe = message.isMe;

    if (isMe) {
      final borderRadius = BorderRadius.circular(20);
      return Align(
        alignment: Alignment.centerRight,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Container(
              constraints: const BoxConstraints(maxWidth: 240),
              padding: message.type == MessageContentType.image
                  ? EdgeInsets.zero
                  : const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: const Color(0xFF39B54A),
                borderRadius: borderRadius,
              ),
              child: _buildMessageContent(message),
            ),
          ],
        ),
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (message.avatarUrl != null)
          Padding(
            padding: const EdgeInsets.only(right: 12, top: 2),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: Image.network(
                message.avatarUrl!,
                width: 36,
                height: 36,
                fit: BoxFit.cover,
              ),
            ),
          ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if ((message.senderName ?? '').isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(left: 4, bottom: 4),
                  child: Text(
                    message.senderName!,
                    style: const TextStyle(
                      color: Color(0xFF6B7280),
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              Container(
                constraints: const BoxConstraints(maxWidth: 240),
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: const Color(0xFFE5E7EB),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: _buildMessageContent(message),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMessageContent(ChatMessage message) {
    if (message.type == MessageContentType.typing) {
      return _TypingIndicator();
    }

    if (message.type == MessageContentType.image) {
      final borderRadius = BorderRadius.circular(18);
      final Widget imageWidget;
      if (message.imageFile != null) {
        imageWidget = Image.file(
          message.imageFile!,
          fit: BoxFit.cover,
        );
      } else if (message.imageUrl != null) {
        imageWidget = Image.network(
          message.imageUrl!,
          fit: BoxFit.cover,
        );
      } else {
        imageWidget = const SizedBox.shrink();
      }

      return ClipRRect(
        borderRadius: borderRadius,
        child: SizedBox(
          width: 200,
          child: AspectRatio(
            aspectRatio: 4 / 5,
            child: imageWidget,
          ),
        ),
      );
    }

    return Text(
      message.text ?? '',
      style: TextStyle(
        color: message.isMe ? Colors.white : const Color(0xFF1F2937),
        fontSize: 14,
        height: 1.4,
        fontWeight: FontWeight.w500,
      ),
    );
  }

  Widget _buildInputArea() {
    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: Color(0xFFE5E7EB), width: 1)),
        ),
        child: Row(
          children: [
            _buildCameraButton(),
            const SizedBox(width: 12),
            Expanded(child: _buildMessageField()),
            const SizedBox(width: 12),
            _buildSendButton(),
          ],
        ),
      ),
    );
  }

  Widget _buildCameraButton() {
    return Material(
      color: const Color(0xFFF1F3F5),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: _pickImage,
        child: const SizedBox(
          width: 42,
          height: 42,
          child: Icon(Icons.photo_camera_outlined, color: Color(0xFF6B7280)),
        ),
      ),
    );
  }

  Widget _buildMessageField() {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF1F3F5),
        borderRadius: BorderRadius.circular(20),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: TextField(
        controller: _messageController,
        minLines: 1,
        maxLines: 4,
        decoration: const InputDecoration(
          border: InputBorder.none,
          hintText: 'Message',
          hintStyle: TextStyle(
            color: Color(0xFF9CA3AF),
            fontSize: 14,
          ),
        ),
      ),
    );
  }

  Widget _buildSendButton() {
    return GestureDetector(
      onTap: _sendTextMessage,
      child: Container(
        width: 44,
        height: 44,
        decoration: const BoxDecoration(
          color: Color(0xFF39B54A),
          shape: BoxShape.circle,
        ),
        child: const Icon(Icons.send, color: Colors.white, size: 20),
      ),
    );
  }
}

// Typing Indicator Widget with animation
class _TypingIndicator extends StatefulWidget {
  @override
  State<_TypingIndicator> createState() => _TypingIndicatorState();
}

class _TypingIndicatorState extends State<_TypingIndicator>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildDot(0),
        const SizedBox(width: 4),
        _buildDot(0.2),
        const SizedBox(width: 4),
        _buildDot(0.4),
      ],
    );
  }

  Widget _buildDot(double delay) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final animationValue = (_controller.value - delay) % 1.0;
        final opacity = animationValue < 0.5
            ? (animationValue * 2)
            : (2 - animationValue * 2);

        return Opacity(
          opacity: 0.3 + (opacity * 0.7),
          child: Container(
            width: 8,
            height: 8,
            decoration: const BoxDecoration(
              color: Color(0xFF6B7280),
              shape: BoxShape.circle,
            ),
          ),
        );
      },
    );
  }
}
