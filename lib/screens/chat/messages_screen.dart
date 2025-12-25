import 'package:flutter/material.dart';
import 'package:uts_kelompok1/models/message_models.dart';
import 'package:uts_kelompok1/screens/chat/chat_screen.dart';

class MessagesScreen extends StatefulWidget {
  const MessagesScreen({Key? key}) : super(key: key);

  @override
  State<MessagesScreen> createState() => _MessagesScreenState();
}

class _MessagesScreenState extends State<MessagesScreen> {
  late final List<MessageThread> _threads;
  late List<MessageThread> _filteredThreads;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _threads = _buildSampleThreads();
    _filteredThreads = List.from(_threads);
    _searchController.addListener(_handleSearchChanged);
  }

  @override
  void dispose() {
    _searchController.removeListener(_handleSearchChanged);
    _searchController.dispose();
    super.dispose();
  }

  void _handleSearchChanged() {
    final query = _searchController.text.trim().toLowerCase();
    setState(() {
      if (query.isEmpty) {
        _filteredThreads = List.from(_threads);
      } else {
        _filteredThreads = _threads
            .where((thread) =>
                thread.name.toLowerCase().contains(query) ||
                thread.lastMessage.toLowerCase().contains(query))
            .toList();
      }
    });
  }

  Future<void> _openThread(MessageThread thread) async {
    if (!thread.isRead) {
      setState(() {
        thread.isRead = true;
        thread.statusLabel = 'Read';
      });
    }

    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => ChatScreen(thread: thread)),
    );

    // Refresh list to reflect any new messages/time updates
    _handleSearchChanged();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7FBF9),
      appBar: _buildAppBar(context),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
            child: _buildSearchField(),
          ),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
              itemCount: _filteredThreads.length,
              separatorBuilder: (_, __) => const SizedBox(height: 16),
              itemBuilder: (context, index) {
                final thread = _filteredThreads[index];
                return _buildMessageTile(thread);
              },
            ),
          ),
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

  Widget _buildSearchField() {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF1F3F5),
        borderRadius: BorderRadius.circular(18),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Row(
        children: [
          const Icon(Icons.search, color: Color(0xFF9CA3AF)),
          const SizedBox(width: 12),
          Expanded(
            child: TextField(
              controller: _searchController,
              decoration: const InputDecoration(
                border: InputBorder.none,
                hintText: 'Search job here...',
                hintStyle: TextStyle(
                  color: Color(0xFF9CA3AF),
                  fontSize: 14,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMessageTile(MessageThread thread) {
    final bool isReadStatus = thread.statusLabel.toLowerCase() == 'read';
    final Color statusColor =
        isReadStatus ? const Color(0xFF2EB356) : const Color(0xFF9CA3AF);

    return GestureDetector(
      onTap: () => _openThread(thread),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: const [
            BoxShadow(
              color: Color(0x14314557),
              blurRadius: 16,
              offset: Offset(0, 10),
            ),
          ],
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(22),
              child: Image.network(
                thread.avatarUrl,
                width: 44,
                height: 44,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Text(
                          thread.name,
                          style: const TextStyle(
                            color: Color(0xFF111827),
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        thread.timeLabel,
                        style: const TextStyle(
                          color: Color(0xFF9CA3AF),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    thread.lastMessage,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Color(0xFF6B7280),
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(
                        child: Text(
                          thread.statusLabel,
                          style: TextStyle(
                            color: statusColor,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Icon(Icons.check, size: 16, color: statusColor),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<MessageThread> _buildSampleThreads() {
    final primaryConversation = MessageThread(
      name: 'Sam Verdinand',
      avatarUrl: 'https://i.pravatar.cc/150?img=12',
      lastMessage: 'OK. Lorem ipsum dolor sect...',
      timeLabel: '2m ago',
      statusLabel: 'Read',
      isRead: true,
      messages: [
        ChatMessage.dateMarker('Sunday, Feb 9, 12:58'),
        ChatMessage.text(
          text: 'Hi, Kate',
          isMe: true,
        ),
        ChatMessage.text(
          text: 'How are you?',
          isMe: true,
        ),
        ChatMessage.text(
          text: 'Hi, I am good!',
          isMe: false,
          senderName: 'Kate',
          avatarUrl: 'https://i.pravatar.cc/150?img=5',
        ),
        ChatMessage.text(
          text: 'Hi there, I am also fine, thanks! And how are you?',
          isMe: false,
          senderName: 'Blue Ninja',
          avatarUrl: 'https://i.pravatar.cc/150?img=8',
        ),
        ChatMessage.text(
          text: 'Hey, Blue Ninja! Glad to see you ;)',
          isMe: true,
        ),
        ChatMessage.text(
          text: 'Hey, look, cutest kitten ever!',
          isMe: true,
        ),
        ChatMessage.image(
          isMe: true,
          imageUrl:
              'https://images.unsplash.com/photo-1514539079130-25950c84af65?auto=format&fit=crop&w=600&q=80',
        ),
        ChatMessage.text(
          text: 'Nice!',
          isMe: false,
          senderName: 'Kate',
          avatarUrl: 'https://i.pravatar.cc/150?img=5',
        ),
        ChatMessage.text(
          text: 'Like it very much!',
          isMe: false,
          senderName: 'Kate',
          avatarUrl: 'https://i.pravatar.cc/150?img=5',
        ),
        ChatMessage.text(
          text: 'Awesome!',
          isMe: false,
          senderName: 'Blue Ninja',
          avatarUrl: 'https://i.pravatar.cc/150?img=8',
        ),
        ChatMessage.text(
          text: 'And what about you?',
          isMe: false,
          senderName: 'Kate',
          avatarUrl: 'https://i.pravatar.cc/150?img=5',
        ),
      ],
    );

    return [
      primaryConversation,
      MessageThread(
        name: 'Freddie Ronan',
        avatarUrl: 'https://i.pravatar.cc/150?img=13',
        lastMessage: 'Roger that sir, thankyou',
        timeLabel: '2m ago',
        statusLabel: 'Pending',
        isRead: false,
        messages: [
          ChatMessage.dateMarker('Monday, Feb 10, 09:12'),
          ChatMessage.text(
            text: 'Hello Freddie, have you reviewed the files?',
            isMe: true,
          ),
          ChatMessage.text(
            text: 'Yes sir, currently compiling feedback.',
            isMe: false,
            senderName: 'Freddie Ronan',
            avatarUrl: 'https://i.pravatar.cc/150?img=13',
          ),
          ChatMessage.text(
            text: 'Roger that sir, thankyou',
            isMe: false,
            senderName: 'Freddie Ronan',
            avatarUrl: 'https://i.pravatar.cc/150?img=13',
          ),
        ],
      ),
      MessageThread(
        name: 'Ethan Jacoby',
        avatarUrl: 'https://i.pravatar.cc/150?img=14',
        lastMessage: 'Lorem ipsum dolor',
        timeLabel: '2m ago',
        statusLabel: 'Read',
        isRead: true,
        messages: [
          ChatMessage.dateMarker('Friday, Feb 7, 19:20'),
          ChatMessage.text(
            text: 'Project plan looks solid.',
            isMe: false,
            senderName: 'Ethan Jacoby',
            avatarUrl: 'https://i.pravatar.cc/150?img=14',
          ),
          ChatMessage.text(
            text: 'Thanks Ethan, appreciate it!',
            isMe: true,
          ),
        ],
      ),
      MessageThread(
        name: 'Alfie Mason',
        avatarUrl: 'https://i.pravatar.cc/150?img=15',
        lastMessage: 'OK. Lorem ipsum dolor sect...',
        timeLabel: '2m ago',
        statusLabel: 'Pending',
        isRead: false,
        messages: [
          ChatMessage.dateMarker('Tuesday, Feb 11, 15:08'),
          ChatMessage.text(
            text: 'Could you share the campaign copy?',
            isMe: false,
            senderName: 'Alfie Mason',
            avatarUrl: 'https://i.pravatar.cc/150?img=15',
          ),
        ],
      ),
      MessageThread(
        name: 'Archie Parker',
        avatarUrl: 'https://i.pravatar.cc/150?img=16',
        lastMessage: 'OK. Lorem ipsum dolor sect...',
        timeLabel: '2m ago',
        statusLabel: 'Read',
        isRead: true,
        messages: [
          ChatMessage.dateMarker('Sunday, Feb 9, 11:45'),
          ChatMessage.text(
            text: 'OK. Lorem ipsum dolor sect...',
            isMe: false,
            senderName: 'Archie Parker',
            avatarUrl: 'https://i.pravatar.cc/150?img=16',
          ),
        ],
      ),
      MessageThread(
        name: 'Sam Verdinand',
        avatarUrl: 'https://i.pravatar.cc/150?img=17',
        lastMessage: 'OK. Lorem ipsum dolor sect...',
        timeLabel: '2m ago',
        statusLabel: 'Read',
        isRead: true,
        messages: [
          ChatMessage.dateMarker('Wednesday, Feb 12, 10:01'),
          ChatMessage.text(
            text: 'Quick check-in later today?',
            isMe: false,
            senderName: 'Sam Verdinand',
            avatarUrl: 'https://i.pravatar.cc/150?img=17',
          ),
        ],
      ),
      MessageThread(
        name: 'Isaac Banford',
        avatarUrl: 'https://i.pravatar.cc/150?img=18',
        lastMessage: 'Roger that sir, thankyou',
        timeLabel: '2m ago',
        statusLabel: 'Pending',
        isRead: false,
        messages: [
          ChatMessage.dateMarker('Saturday, Feb 8, 17:44'),
          ChatMessage.text(
            text: 'Roger that sir, thankyou',
            isMe: false,
            senderName: 'Isaac Banford',
            avatarUrl: 'https://i.pravatar.cc/150?img=18',
          ),
        ],
      ),
      MessageThread(
        name: 'Henry Hunter',
        avatarUrl: 'https://i.pravatar.cc/150?img=19',
        lastMessage: 'Lorem ipsum dolor',
        timeLabel: '2m ago',
        statusLabel: 'Read',
        isRead: true,
        messages: [
          ChatMessage.dateMarker('Sunday, Feb 9, 08:12'),
          ChatMessage.text(
            text: 'Sending over the invoice shortly.',
            isMe: false,
            senderName: 'Henry Hunter',
            avatarUrl: 'https://i.pravatar.cc/150?img=19',
          ),
        ],
      ),
      MessageThread(
        name: 'Harry Parker',
        avatarUrl: 'https://i.pravatar.cc/150?img=20',
        lastMessage: 'OK. Lorem ipsum dolor sect...',
        timeLabel: '2m ago',
        statusLabel: 'Pending',
        isRead: false,
        messages: [
          ChatMessage.dateMarker('Thursday, Feb 6, 13:35'),
          ChatMessage.text(
            text: 'OK. Lorem ipsum dolor sect...',
            isMe: false,
            senderName: 'Harry Parker',
            avatarUrl: 'https://i.pravatar.cc/150?img=20',
          ),
        ],
      ),
      MessageThread(
        name: 'George Carson',
        avatarUrl: 'https://i.pravatar.cc/150?img=21',
        lastMessage: 'OK. Lorem ipsum dolor sect...',
        timeLabel: '2m ago',
        statusLabel: 'Read',
        isRead: true,
        messages: [
          ChatMessage.dateMarker('Sunday, Feb 9, 10:15'),
          ChatMessage.text(
            text: 'OK. Lorem ipsum dolor sect...',
            isMe: false,
            senderName: 'George Carson',
            avatarUrl: 'https://i.pravatar.cc/150?img=21',
          ),
        ],
      ),
    ];
  }
}
