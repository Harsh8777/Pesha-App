import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/models/chat_message_model.dart';
import '../../domain/providers/chat_providers.dart';
import '../widgets/chat_input_bar.dart';
import '../widgets/message_bubble.dart';

/// Full chat UI screen with message bubbles, timestamps, read receipts,
/// scroll-to-bottom FAB, and date separators.
class ChatScreen extends ConsumerStatefulWidget {
  const ChatScreen({
    super.key,
    required this.conversationId,
  });

  final String conversationId;

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  final _scrollController = ScrollController();
  bool _showScrollToBottom = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    final showButton = _scrollController.hasClients &&
        _scrollController.position.pixels > 200;
    if (showButton != _showScrollToBottom) {
      setState(() => _showScrollToBottom = showButton);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final messagesAsync =
        ref.watch(messagesProvider(widget.conversationId));
    final conversationsAsync = ref.watch(conversationsProvider);

    final conversationTitle = conversationsAsync.when(
      data: (conversations) {
        final conv = conversations.where(
          (c) => c.id == widget.conversationId,
        );
        return conv.isNotEmpty ? conv.first.title : 'Chat';
      },
      loading: () => 'Chat',
      error: (_, __) => 'Chat',
    );

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkSurface : AppColors.warmBeige,
      body: SafeArea(
        child: Column(
          children: [
            // App bar
            _buildAppBar(context, isDark, conversationTitle),
            // Messages
            Expanded(
              child: Stack(
                children: [
                  messagesAsync.when(
                    data: (messages) => _buildMessageList(
                      context,
                      messages,
                      isDark,
                    ),
                    loading: () => const Center(
                      child: CircularProgressIndicator(
                        color: AppColors.softGold,
                      ),
                    ),
                    error: (_, __) => const Center(
                      child: Text('Failed to load messages'),
                    ),
                  ),
                  // Scroll to bottom FAB
                  if (_showScrollToBottom)
                    Positioned(
                      bottom: AppSpacing.lg,
                      right: AppSpacing.lg,
                      child: GestureDetector(
                        onTap: _scrollToBottom,
                        child: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: AppColors.softGold,
                            shape: BoxShape.circle,
                            boxShadow: AppSpacing.shadowMd,
                          ),
                          child: const Icon(
                            Icons.keyboard_arrow_down,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            // Input bar
            ChatInputBar(
              onSend: (message) => _sendMessage(message),
              onAttach: () => _handleAttach(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAppBar(BuildContext context, bool isDark, String title) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.md,
      ),
      decoration: BoxDecoration(
        color: isDark
            ? AppColors.darkSurfaceElevated
            : AppColors.premiumOffWhite,
        border: Border(
          bottom: BorderSide(
            color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
            width: 0.5,
          ),
        ),
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => context.pop(),
            child: const Icon(Icons.arrow_back_ios_new, size: 20),
          ),
          const SizedBox(width: AppSpacing.md),
          // Avatar
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppColors.softGold.withOpacity(0.15),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                title.isNotEmpty ? title[0] : 'C',
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: AppColors.darkGold,
                      fontWeight: FontWeight.w700,
                    ),
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  'Online',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.success,
                        fontSize: 11,
                      ),
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: () {},
            child: Icon(
              Icons.more_vert,
              color: isDark
                  ? AppColors.textSecondaryDark
                  : AppColors.textSecondaryLight,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMessageList(
    BuildContext context,
    List<ChatMessageModel> messages,
    bool isDark,
  ) {
    if (messages.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.chat_bubble_outline,
              size: 48,
              color: isDark
                  ? AppColors.textTertiaryDark
                  : AppColors.textTertiaryLight,
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              'No messages yet',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: isDark
                        ? AppColors.textSecondaryDark
                        : AppColors.textSecondaryLight,
                  ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      controller: _scrollController,
      reverse: true,
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
      itemCount: messages.length,
      itemBuilder: (context, index) {
        // Messages are reversed, so newest first
        final reversedIndex = messages.length - 1 - index;
        final message = messages[reversedIndex];
        final isSent = message.senderId == 'current_user';

        // Date separator logic
        final showDateSeparator = _shouldShowDateSeparator(
          messages,
          reversedIndex,
        );

        // Show avatar for first message in a group from same sender
        final showAvatar = _shouldShowAvatar(messages, reversedIndex);

        return Column(
          children: [
            if (showDateSeparator)
              _buildDateSeparator(context, message.createdAt, isDark),
            MessageBubble(
              message: message,
              isSent: isSent,
              showTimestamp: _shouldShowTimestamp(messages, reversedIndex),
              showAvatar: showAvatar,
            ),
          ],
        );
      },
    );
  }

  Widget _buildDateSeparator(
      BuildContext context, DateTime date, bool isDark) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.xs,
          ),
          decoration: BoxDecoration(
            color: isDark
                ? AppColors.darkSurfaceElevated
                : AppColors.lightGray.withOpacity(0.5),
            borderRadius: AppSpacing.borderRadiusXl,
          ),
          child: Text(
            _formatDateSeparator(date),
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: isDark
                      ? AppColors.textTertiaryDark
                      : AppColors.textTertiaryLight,
                ),
          ),
        ),
      ),
    );
  }

  bool _shouldShowDateSeparator(
      List<ChatMessageModel> messages, int index) {
    if (index == 0) return true;
    final current = messages[index].createdAt;
    final previous = messages[index - 1].createdAt;
    return current.day != previous.day ||
        current.month != previous.month ||
        current.year != previous.year;
  }

  bool _shouldShowTimestamp(
      List<ChatMessageModel> messages, int index) {
    if (index == messages.length - 1) return true;
    final current = messages[index];
    final next = messages[index + 1];
    if (current.senderId != next.senderId) return true;
    final diff = next.createdAt.difference(current.createdAt).inMinutes;
    return diff > 5;
  }

  bool _shouldShowAvatar(
      List<ChatMessageModel> messages, int index) {
    if (index == 0) return true;
    return messages[index].senderId != messages[index - 1].senderId;
  }

  String _formatDateSeparator(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date).inDays;

    if (diff == 0) return 'Today';
    if (diff == 1) return 'Yesterday';

    final months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  void _scrollToBottom() {
    _scrollController.animateTo(
      0,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
    );
  }

  void _sendMessage(String content) {
    // In a real app, would call the repository to send
    // For now, this is a UI placeholder
  }

  void _handleAttach() {
    // In a real app, would open file picker
  }
}
