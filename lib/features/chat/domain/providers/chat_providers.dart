import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/models/chat_message_model.dart';
import '../../data/repositories/chat_repository.dart';

/// Provider for the chat repository instance.
final chatRepositoryProvider = Provider<ChatRepository>((ref) {
  return ChatRepository();
});

/// Provider for all conversations.
final conversationsProvider = FutureProvider<List<ConversationModel>>((ref) {
  final repo = ref.watch(chatRepositoryProvider);
  return repo.getConversations();
});

/// Provider for messages in a specific conversation.
final messagesProvider =
    FutureProvider.family<List<ChatMessageModel>, String>((ref, conversationId) {
  final repo = ref.watch(chatRepositoryProvider);
  return repo.getMessages(conversationId);
});

/// Provider for all support tickets.
final ticketsProvider = FutureProvider<List<SupportTicket>>((ref) {
  final repo = ref.watch(chatRepositoryProvider);
  return repo.getTickets();
});

/// Provider for ticket filter status.
final ticketStatusFilterProvider =
    StateProvider<TicketStatusFilter>((ref) => TicketStatusFilter.all);

/// Provider for filtered tickets.
final filteredTicketsProvider =
    Provider<AsyncValue<List<SupportTicket>>>((ref) {
  final ticketsAsync = ref.watch(ticketsProvider);
  final statusFilter = ref.watch(ticketStatusFilterProvider);

  return ticketsAsync.when(
    data: (tickets) {
      var filtered = tickets.toList();

      switch (statusFilter) {
        case TicketStatusFilter.open:
          filtered =
              filtered.where((t) => t.status == TicketStatus.open).toList();
          break;
        case TicketStatusFilter.inProgress:
          filtered = filtered
              .where((t) => t.status == TicketStatus.inProgress)
              .toList();
          break;
        case TicketStatusFilter.resolved:
          filtered = filtered
              .where((t) =>
                  t.status == TicketStatus.resolved ||
                  t.status == TicketStatus.closed)
              .toList();
          break;
        case TicketStatusFilter.all:
          break;
      }

      // Sort by most recent first
      filtered.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
      return AsyncValue.data(filtered);
    },
    loading: () => const AsyncValue.loading(),
    error: (error, stack) => AsyncValue.error(error, stack),
  );
});

/// Provider for typing indicator state.
final isTypingProvider = StateProvider<bool>((ref) => false);

/// Provider for the currently active conversation ID.
final activeConversationProvider = StateProvider<String?>((ref) => null);

/// Provider to track unread message count.
final totalUnreadCountProvider = Provider<AsyncValue<int>>((ref) {
  final conversationsAsync = ref.watch(conversationsProvider);
  return conversationsAsync.when(
    data: (conversations) {
      final total = conversations.fold<int>(
        0,
        (sum, conv) => sum + conv.unreadCount,
      );
      return AsyncValue.data(total);
    },
    loading: () => const AsyncValue.loading(),
    error: (error, stack) => AsyncValue.error(error, stack),
  );
});

/// Ticket status filter options.
enum TicketStatusFilter {
  all,
  open,
  inProgress,
  resolved,
}
