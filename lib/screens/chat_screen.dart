import 'package:flutter/material.dart';

import '../models/message_model.dart';
import '../services/app_controller.dart';
import '../utils/app_theme.dart';
import '../utils/constants.dart';
import '../utils/helpers.dart';
import '../widgets/common_widgets.dart';

class ChatInboxScreen extends StatelessWidget {
  const ChatInboxScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: AppController.instance,
      builder: (context, _) {
        final controller = AppController.instance;
        final conversations = controller.conversations;
        return Scaffold(
          backgroundColor: AppTheme.backgroundColor(context),
          appBar: AppBar(
            title: const Text('Messages'),
            actions: [
              IconButton(
                icon: const Icon(Icons.edit_outlined),
                onPressed: () => _startConversation(context),
              ),
            ],
          ),
          body: conversations.isEmpty
              ? const EmptyState(
                  icon: Icons.chat_bubble_outline_rounded,
                  title: 'No messages yet',
                  subtitle:
                      'Start a conversation by choosing an item and messaging its owner.',
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: conversations.length + 1,
                  separatorBuilder: (_, __) => Divider(
                    height: 1,
                    color: AppTheme.borderColor(context),
                  ),
                  itemBuilder: (context, index) {
                    if (index == 0) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Text(
                          'Use Messages to confirm availability, discuss pickup details, and keep every rental conversation in one place.',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppTheme.secondaryTextColor(context),
                          ),
                        ),
                      );
                    }
                    final convo = conversations[index - 1];
                    return GestureDetector(
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ChatDetailScreen(conversation: convo),
                        ),
                      ),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: Row(
                          children: [
                            Stack(
                              children: [
                                AvatarWidget(
                                  imageUrl: convo.otherUserAvatar,
                                  name: convo.otherUserName,
                                  size: 54,
                                ),
                                if (convo.unreadCount > 0)
                                  Positioned(
                                    right: 0,
                                    top: 0,
                                    child: Container(
                                      width: 18,
                                      height: 18,
                                      decoration: const BoxDecoration(
                                        color: AppColors.primary,
                                        shape: BoxShape.circle,
                                      ),
                                      child: Center(
                                        child: Text(
                                          '${convo.unreadCount}',
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 10,
                                            fontWeight: FontWeight.w700,
                                          ),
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
                                    children: [
                                      Expanded(
                                        child: Text(
                                          convo.otherUserName,
                                          style: TextStyle(
                                            fontSize: 15,
                                            fontWeight: convo.unreadCount > 0
                                                ? FontWeight.w700
                                                : FontWeight.w600,
                                            color: AppTheme.primaryTextColor(
                                                context),
                                          ),
                                        ),
                                      ),
                                      Text(
                                        _timeLabel(convo.lastMessageTime),
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: convo.unreadCount > 0
                                              ? AppColors.primary
                                              : AppTheme.hintColor(context),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 3),
                                  if (convo.relatedItemTitle != null)
                                    Text(
                                      convo.relatedItemTitle!,
                                      style: const TextStyle(
                                        fontSize: 11,
                                        color: AppColors.primary,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  const SizedBox(height: 2),
                                  Text(
                                    convo.lastMessage,
                                    style: TextStyle(
                                      fontSize: 13,
                                      color:
                                          AppTheme.secondaryTextColor(context),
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
                    );
                  },
                ),
        );
      },
    );
  }

  Future<void> _startConversation(BuildContext context) async {
    final controller = AppController.instance;
    final items = controller.items
        .where((item) => item.ownerId != controller.sessionUser?.id)
        .toList();
    await showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => ListView.builder(
        shrinkWrap: true,
        padding: const EdgeInsets.all(16),
        itemCount: items.length,
        itemBuilder: (context, index) {
          final item = items[index];
          return ListTile(
            leading: CircleAvatar(
              backgroundImage: AppHelpers.imageProvider(item.imageUrls.first),
            ),
            title: Text(item.title),
            subtitle: Text(item.ownerName),
            onTap: () {
              final conversation = controller.openConversationForItem(item);
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ChatDetailScreen(conversation: conversation),
                ),
              );
            },
          );
        },
      ),
    );
  }

  String _timeLabel(DateTime dt) {
    final now = DateTime.now();
    final diff = now.difference(dt);
    if (diff.inMinutes < 60) return '${diff.inMinutes}m';
    if (diff.inHours < 24) return '${diff.inHours}h';
    return AppHelpers.formatShortDate(dt);
  }
}

class ChatDetailScreen extends StatefulWidget {
  final ConversationModel conversation;

  const ChatDetailScreen({super.key, required this.conversation});

  @override
  State<ChatDetailScreen> createState() => _ChatDetailScreenState();
}

class _ChatDetailScreenState extends State<ChatDetailScreen> {
  final TextEditingController _msgController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  late List<MessageModel> _messages;

  @override
  void initState() {
    super.initState();
    _messages = List<MessageModel>.from(
      AppController.instance.messagesForConversation(widget.conversation.id),
    );
    WidgetsBinding.instance
        .addPostFrameCallback((_) => _scrollToBottom(jump: true));
  }

  void _scrollToBottom({bool jump = false}) {
    if (!_scrollController.hasClients) return;
    if (jump) {
      _scrollController.jumpTo(_scrollController.position.maxScrollExtent);
    } else {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  Future<void> _sendMessage([String? preset]) async {
    final text = (preset ?? _msgController.text).trim();
    if (text.isEmpty) return;
    final currentUserId = AppController.instance.sessionUser?.id ?? 'u001';
    setState(() {
      _messages.add(
        MessageModel(
          id: 'new_${DateTime.now().millisecondsSinceEpoch}',
          senderId: currentUserId,
          receiverId: widget.conversation.otherUserId,
          content: text,
          timestamp: DateTime.now(),
          isRead: false,
        ),
      );
    });
    _msgController.clear();
    await AppController.instance.sendMessage(
      conversationId: widget.conversation.id,
      receiverId: widget.conversation.otherUserId,
      content: text,
    );
    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());
  }

  Future<void> _showConversationActions() async {
    await showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.inventory_2_outlined),
              title: const Text('Open related item'),
              onTap: () {
                Navigator.pop(context);
                final item = AppController.instance
                    .itemById(widget.conversation.relatedItemId ?? '');
                if (item != null) {
                  Navigator.pushNamed(
                    this.context,
                    AppConstants.itemDetail,
                    arguments: item,
                  );
                }
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete_outline_rounded),
              title: const Text('Delete conversation'),
              onTap: () async {
                final parentNavigator = Navigator.of(this.context);
                await AppController.instance
                    .deleteConversation(widget.conversation.id);
                if (!context.mounted || !this.context.mounted) return;
                Navigator.pop(context);
                parentNavigator.pop();
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _msgController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final currentUserId = AppController.instance.sessionUser?.id ?? 'u001';
    final relatedItem = AppController.instance
        .itemById(widget.conversation.relatedItemId ?? '');
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor(context),
      appBar: AppBar(
        titleSpacing: 0,
        title: Row(
          children: [
            AvatarWidget(
              imageUrl: widget.conversation.otherUserAvatar,
              name: widget.conversation.otherUserName,
              size: 38,
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.conversation.otherUserName,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.primaryTextColor(context),
                  ),
                ),
                if (widget.conversation.relatedItemTitle != null)
                  Text(
                    widget.conversation.relatedItemTitle!,
                    style: TextStyle(
                      fontSize: 11,
                      color: AppTheme.secondaryTextColor(context),
                    ),
                  ),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.more_vert_rounded),
            onPressed: _showConversationActions,
          ),
        ],
      ),
      body: Column(
        children: [
          if (relatedItem != null) _buildItemBanner(relatedItem),
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(16),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final message = _messages[index];
                final isMe = message.senderId == currentUserId;
                return _MessageBubble(
                  message: message,
                  isMe: isMe,
                  otherUserAvatar: widget.conversation.otherUserAvatar,
                );
              },
            ),
          ),
          _buildInputBar(),
        ],
      ),
    );
  }

  Widget _buildItemBanner(item) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppTheme.surfaceColor(context),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.borderColor(context)),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: AppHelpers.itemImage(
              item.imageUrls.first,
              width: 40,
              height: 40,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              item.title,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppTheme.primaryTextColor(context),
              ),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pushNamed(
              context,
              AppConstants.itemDetail,
              arguments: item,
            ),
            child: const Text('View'),
          ),
        ],
      ),
    );
  }

  Widget _buildInputBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      decoration: BoxDecoration(
        color: AppTheme.surfaceColor(context),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => _sendMessage(
              'I am sharing my booking details here so we can coordinate pickup.',
            ),
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppTheme.dividerColor(context),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                Icons.attach_file_rounded,
                color: AppTheme.secondaryTextColor(context),
                size: 20,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: AppTheme.dividerColor(context),
                borderRadius: BorderRadius.circular(24),
              ),
              child: TextField(
                controller: _msgController,
                style: TextStyle(color: AppTheme.primaryTextColor(context)),
                decoration: InputDecoration(
                  hintText: 'Type a message...',
                  hintStyle: TextStyle(color: AppTheme.hintColor(context)),
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                ),
                onSubmitted: (_) => _sendMessage(),
              ),
            ),
          ),
          const SizedBox(width: 10),
          GestureDetector(
            onTap: _sendMessage,
            child: Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: AppColors.primary,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child:
                  const Icon(Icons.send_rounded, color: Colors.white, size: 18),
            ),
          ),
        ],
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  final MessageModel message;
  final bool isMe;
  final String? otherUserAvatar;

  const _MessageBubble({
    required this.message,
    required this.isMe,
    required this.otherUserAvatar,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment:
            isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!isMe) ...[
            AvatarWidget(
              imageUrl: otherUserAvatar,
              name: 'M',
              size: 30,
            ),
            const SizedBox(width: 8),
          ],
          Container(
            constraints: BoxConstraints(
              maxWidth: MediaQuery.of(context).size.width * 0.68,
            ),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: isMe ? AppColors.primary : AppTheme.surfaceColor(context),
              borderRadius: BorderRadius.only(
                topLeft: const Radius.circular(18),
                topRight: const Radius.circular(18),
                bottomLeft:
                    isMe ? const Radius.circular(18) : const Radius.circular(4),
                bottomRight:
                    isMe ? const Radius.circular(4) : const Radius.circular(18),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 4,
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  message.content,
                  style: TextStyle(
                    fontSize: 14,
                    color: isMe
                        ? Colors.white
                        : AppTheme.primaryTextColor(context),
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _formatTime(message.timestamp),
                      style: TextStyle(
                        fontSize: 10,
                        color: isMe
                            ? Colors.white.withValues(alpha: 0.7)
                            : AppTheme.hintColor(context),
                      ),
                    ),
                    if (isMe) ...[
                      const SizedBox(width: 4),
                      Icon(
                        message.isRead
                            ? Icons.done_all_rounded
                            : Icons.done_rounded,
                        size: 12,
                        color: Colors.white.withValues(alpha: 0.7),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatTime(DateTime dt) {
    final h = dt.hour.toString().padLeft(2, '0');
    final m = dt.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }
}
