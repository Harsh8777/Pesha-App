import '../../../../shared/models/chat_message_model.dart';

/// Repository for chat and support ticket data.
///
/// Provides mock conversations, messages, and tickets for development.
class ChatRepository {
  /// Fetches all conversations.
  Future<List<ConversationModel>> getConversations() async {
    await Future.delayed(const Duration(milliseconds: 500));
    return _mockConversations;
  }

  /// Fetches messages for a conversation.
  Future<List<ChatMessageModel>> getMessages(String conversationId) async {
    await Future.delayed(const Duration(milliseconds: 400));
    return _mockMessages
        .where((msg) => msg.conversationId == conversationId)
        .toList();
  }

  /// Sends a message to a conversation.
  Future<ChatMessageModel> sendMessage({
    required String conversationId,
    required String content,
    MessageType type = MessageType.text,
    List<MessageAttachment> attachments = const [],
  }) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final message = ChatMessageModel(
      id: 'msg_${DateTime.now().millisecondsSinceEpoch}',
      conversationId: conversationId,
      senderId: 'current_user',
      content: content,
      type: type,
      senderName: 'You',
      attachments: attachments,
      isRead: true,
      createdAt: DateTime.now(),
    );
    _mockMessages.add(message);
    return message;
  }

  /// Fetches all support tickets.
  Future<List<SupportTicket>> getTickets() async {
    await Future.delayed(const Duration(milliseconds: 500));
    return _mockTickets;
  }

  /// Fetches a single ticket by ID.
  Future<SupportTicket?> getTicketById(String id) async {
    await Future.delayed(const Duration(milliseconds: 300));
    try {
      return _mockTickets.firstWhere((t) => t.id == id);
    } catch (_) {
      return null;
    }
  }

  /// Creates a new support ticket.
  Future<SupportTicket> createTicket({
    required String subject,
    required String description,
    required TicketCategory category,
    TicketPriority priority = TicketPriority.medium,
  }) async {
    await Future.delayed(const Duration(milliseconds: 500));
    final ticket = SupportTicket(
      id: 'TKT-${1000 + _mockTickets.length + 1}',
      subject: subject,
      description: description,
      category: category,
      priority: priority,
      status: TicketStatus.open,
      assignedAgent: 'Support Team',
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
    _mockTickets.add(ticket);
    return ticket;
  }

  // Mock conversations
  static final List<ConversationModel> _mockConversations = [
    ConversationModel(
      id: 'conv_rm',
      title: 'Priya Sharma - RM',
      participants: ['current_user', 'rm_priya'],
      unreadCount: 2,
      avatarUrl: null,
      createdAt: DateTime.now().subtract(const Duration(days: 90)),
      updatedAt: DateTime.now().subtract(const Duration(minutes: 30)),
      lastMessage: ChatMessageModel(
        id: 'msg_last_rm',
        conversationId: 'conv_rm',
        senderId: 'rm_priya',
        content: 'I have reviewed your GST filing documents. Everything looks good!',
        type: MessageType.text,
        senderName: 'Priya Sharma',
        isRead: false,
        createdAt: DateTime.now().subtract(const Duration(minutes: 30)),
      ),
    ),
    ConversationModel(
      id: 'conv_general',
      title: 'General Support',
      participants: ['current_user', 'support_general'],
      unreadCount: 0,
      isGroup: true,
      createdAt: DateTime.now().subtract(const Duration(days: 60)),
      updatedAt: DateTime.now().subtract(const Duration(hours: 3)),
      lastMessage: ChatMessageModel(
        id: 'msg_last_gen',
        conversationId: 'conv_general',
        senderId: 'current_user',
        content: 'Thank you for the clarification.',
        type: MessageType.text,
        senderName: 'You',
        isRead: true,
        createdAt: DateTime.now().subtract(const Duration(hours: 3)),
      ),
    ),
    ConversationModel(
      id: 'conv_compliance',
      title: 'Compliance Support',
      participants: ['current_user', 'support_compliance'],
      unreadCount: 1,
      isGroup: true,
      createdAt: DateTime.now().subtract(const Duration(days: 30)),
      updatedAt: DateTime.now().subtract(const Duration(hours: 1)),
      lastMessage: ChatMessageModel(
        id: 'msg_last_comp',
        conversationId: 'conv_compliance',
        senderId: 'support_compliance',
        content: 'Your ROC filing deadline has been extended to Dec 31st.',
        type: MessageType.text,
        senderName: 'Compliance Team',
        isRead: false,
        createdAt: DateTime.now().subtract(const Duration(hours: 1)),
      ),
    ),
    ConversationModel(
      id: 'conv_billing',
      title: 'Billing Support',
      participants: ['current_user', 'support_billing'],
      unreadCount: 0,
      isGroup: true,
      createdAt: DateTime.now().subtract(const Duration(days: 15)),
      updatedAt: DateTime.now().subtract(const Duration(days: 2)),
      lastMessage: ChatMessageModel(
        id: 'msg_last_bill',
        conversationId: 'conv_billing',
        senderId: 'support_billing',
        content: 'Your invoice for November has been generated.',
        type: MessageType.text,
        senderName: 'Billing Team',
        isRead: true,
        createdAt: DateTime.now().subtract(const Duration(days: 2)),
      ),
    ),
    ConversationModel(
      id: 'conv_technical',
      title: 'Technical Support',
      participants: ['current_user', 'support_technical'],
      unreadCount: 0,
      isGroup: true,
      createdAt: DateTime.now().subtract(const Duration(days: 7)),
      updatedAt: DateTime.now().subtract(const Duration(days: 5)),
      lastMessage: ChatMessageModel(
        id: 'msg_last_tech',
        conversationId: 'conv_technical',
        senderId: 'current_user',
        content: 'The document upload issue has been resolved. Thanks!',
        type: MessageType.text,
        senderName: 'You',
        isRead: true,
        createdAt: DateTime.now().subtract(const Duration(days: 5)),
      ),
    ),
  ];

  // Mock messages for RM conversation
  static final List<ChatMessageModel> _mockMessages = [
    // RM Conversation messages
    ChatMessageModel(
      id: 'msg_001',
      conversationId: 'conv_rm',
      senderId: 'rm_priya',
      content: 'Good morning! I wanted to check in on your compliance status for this month.',
      type: MessageType.text,
      senderName: 'Priya Sharma',
      isRead: true,
      createdAt: DateTime.now().subtract(const Duration(days: 2, hours: 8)),
    ),
    ChatMessageModel(
      id: 'msg_002',
      conversationId: 'conv_rm',
      senderId: 'current_user',
      content: 'Hi Priya, good morning! We are on track for most filings.',
      type: MessageType.text,
      senderName: 'You',
      isRead: true,
      createdAt: DateTime.now().subtract(const Duration(days: 2, hours: 7, minutes: 45)),
    ),
    ChatMessageModel(
      id: 'msg_003',
      conversationId: 'conv_rm',
      senderId: 'current_user',
      content: 'However, I need some help with the TDS return for Q2. The Form 24Q seems overdue.',
      type: MessageType.text,
      senderName: 'You',
      isRead: true,
      createdAt: DateTime.now().subtract(const Duration(days: 2, hours: 7, minutes: 43)),
    ),
    ChatMessageModel(
      id: 'msg_004',
      conversationId: 'conv_rm',
      senderId: 'rm_priya',
      content: 'I see that in our system. Let me escalate this with the tax team right away. The late fee is INR 200/day, so we should prioritize this.',
      type: MessageType.text,
      senderName: 'Priya Sharma',
      isRead: true,
      createdAt: DateTime.now().subtract(const Duration(days: 2, hours: 7, minutes: 30)),
    ),
    ChatMessageModel(
      id: 'msg_005',
      conversationId: 'conv_rm',
      senderId: 'rm_priya',
      content: 'I have assigned this to our senior tax consultant, Rahul. He will reach out within 2 hours.',
      type: MessageType.text,
      senderName: 'Priya Sharma',
      isRead: true,
      createdAt: DateTime.now().subtract(const Duration(days: 2, hours: 7, minutes: 28)),
    ),
    ChatMessageModel(
      id: 'msg_006',
      conversationId: 'conv_rm',
      senderId: 'current_user',
      content: 'Thank you so much! That would be really helpful.',
      type: MessageType.text,
      senderName: 'You',
      isRead: true,
      createdAt: DateTime.now().subtract(const Duration(days: 2, hours: 7, minutes: 15)),
    ),
    ChatMessageModel(
      id: 'msg_007',
      conversationId: 'conv_rm',
      senderId: 'rm_priya',
      content: 'Also, a quick reminder - your GSTR-3B for October is due in 5 days. Do you have all the purchase invoices reconciled?',
      type: MessageType.text,
      senderName: 'Priya Sharma',
      isRead: true,
      createdAt: DateTime.now().subtract(const Duration(days: 1, hours: 4)),
    ),
    ChatMessageModel(
      id: 'msg_008',
      conversationId: 'conv_rm',
      senderId: 'current_user',
      content: 'Yes, we have reconciled most of them. There are 3 vendors where ITC is pending.',
      type: MessageType.text,
      senderName: 'You',
      isRead: true,
      createdAt: DateTime.now().subtract(const Duration(days: 1, hours: 3, minutes: 45)),
    ),
    ChatMessageModel(
      id: 'msg_009',
      conversationId: 'conv_rm',
      senderId: 'rm_priya',
      content: 'Can you share the vendor details? I will follow up with them directly.',
      type: MessageType.text,
      senderName: 'Priya Sharma',
      isRead: true,
      createdAt: DateTime.now().subtract(const Duration(days: 1, hours: 3, minutes: 30)),
    ),
    ChatMessageModel(
      id: 'msg_010',
      conversationId: 'conv_rm',
      senderId: 'current_user',
      content: 'Sending the list now.',
      type: MessageType.text,
      senderName: 'You',
      isRead: true,
      createdAt: DateTime.now().subtract(const Duration(days: 1, hours: 3, minutes: 25)),
    ),
    ChatMessageModel(
      id: 'msg_011',
      conversationId: 'conv_rm',
      senderId: 'current_user',
      content: 'vendor_itc_pending.pdf',
      type: MessageType.file,
      senderName: 'You',
      isRead: true,
      attachments: [
        const MessageAttachment(
          id: 'att_001',
          fileName: 'vendor_itc_pending.pdf',
          fileUrl: '/files/vendor_itc_pending.pdf',
          fileType: 'application/pdf',
          fileSize: 245760,
        ),
      ],
      createdAt: DateTime.now().subtract(const Duration(days: 1, hours: 3, minutes: 20)),
    ),
    ChatMessageModel(
      id: 'msg_012',
      conversationId: 'conv_rm',
      senderId: 'rm_priya',
      content: 'Received! I will coordinate with these vendors and get back to you by tomorrow.',
      type: MessageType.text,
      senderName: 'Priya Sharma',
      isRead: true,
      createdAt: DateTime.now().subtract(const Duration(days: 1, hours: 3)),
    ),
    ChatMessageModel(
      id: 'msg_013',
      conversationId: 'conv_rm',
      senderId: 'rm_priya',
      content: 'Update: I reached out to all 3 vendors. Two have confirmed they will upload invoices today. The third one needs a day more.',
      type: MessageType.text,
      senderName: 'Priya Sharma',
      isRead: true,
      createdAt: DateTime.now().subtract(const Duration(hours: 5)),
    ),
    ChatMessageModel(
      id: 'msg_014',
      conversationId: 'conv_rm',
      senderId: 'current_user',
      content: 'Excellent! You are amazing. This saves us so much time.',
      type: MessageType.text,
      senderName: 'You',
      isRead: true,
      createdAt: DateTime.now().subtract(const Duration(hours: 4)),
    ),
    ChatMessageModel(
      id: 'msg_015',
      conversationId: 'conv_rm',
      senderId: 'rm_priya',
      content: 'I have reviewed your GST filing documents. Everything looks good!',
      type: MessageType.text,
      senderName: 'Priya Sharma',
      isRead: false,
      createdAt: DateTime.now().subtract(const Duration(minutes: 30)),
    ),
    ChatMessageModel(
      id: 'msg_016',
      conversationId: 'conv_rm',
      senderId: 'rm_priya',
      content: 'Once the third vendor uploads, we can proceed with the GSTR-3B filing. I will keep you posted.',
      type: MessageType.text,
      senderName: 'Priya Sharma',
      isRead: false,
      createdAt: DateTime.now().subtract(const Duration(minutes: 28)),
    ),
    // General support messages
    ChatMessageModel(
      id: 'msg_gen_001',
      conversationId: 'conv_general',
      senderId: 'support_general',
      content: 'Welcome to Pesha Support! How can we help you today?',
      type: MessageType.system,
      senderName: 'System',
      isRead: true,
      createdAt: DateTime.now().subtract(const Duration(days: 60)),
    ),
    ChatMessageModel(
      id: 'msg_gen_002',
      conversationId: 'conv_general',
      senderId: 'current_user',
      content: 'Hi, I had a question about the dashboard metrics. How is the compliance score calculated?',
      type: MessageType.text,
      senderName: 'You',
      isRead: true,
      createdAt: DateTime.now().subtract(const Duration(hours: 5)),
    ),
    ChatMessageModel(
      id: 'msg_gen_003',
      conversationId: 'conv_general',
      senderId: 'support_general',
      content: 'Your compliance score is calculated based on the percentage of on-time filings, document validity, and pending actions.',
      type: MessageType.text,
      senderName: 'General Support',
      isRead: true,
      createdAt: DateTime.now().subtract(const Duration(hours: 4)),
    ),
    ChatMessageModel(
      id: 'msg_gen_004',
      conversationId: 'conv_general',
      senderId: 'current_user',
      content: 'Thank you for the clarification.',
      type: MessageType.text,
      senderName: 'You',
      isRead: true,
      createdAt: DateTime.now().subtract(const Duration(hours: 3)),
    ),
  ];

  // Mock tickets
  static final List<SupportTicket> _mockTickets = [
    SupportTicket(
      id: 'TKT-1001',
      subject: 'TDS Return Filing Assistance',
      description: 'Need help filing Form 24Q for Q2. The return is overdue and I need urgent support.',
      category: TicketCategory.compliance,
      priority: TicketPriority.high,
      status: TicketStatus.inProgress,
      assignedAgent: 'Rahul Verma',
      createdAt: DateTime.now().subtract(const Duration(days: 2)),
      updatedAt: DateTime.now().subtract(const Duration(hours: 6)),
    ),
    SupportTicket(
      id: 'TKT-1002',
      subject: 'Invoice Download Not Working',
      description: 'Unable to download the September invoice from the billing section.',
      category: TicketCategory.technical,
      priority: TicketPriority.medium,
      status: TicketStatus.resolved,
      assignedAgent: 'Tech Support',
      createdAt: DateTime.now().subtract(const Duration(days: 5)),
      updatedAt: DateTime.now().subtract(const Duration(days: 3)),
    ),
    SupportTicket(
      id: 'TKT-1003',
      subject: 'Plan Upgrade Query',
      description: 'I would like to upgrade from Growth to Enterprise plan. Need details on the migration process.',
      category: TicketCategory.billing,
      priority: TicketPriority.low,
      status: TicketStatus.open,
      assignedAgent: 'Billing Team',
      createdAt: DateTime.now().subtract(const Duration(days: 1)),
      updatedAt: DateTime.now().subtract(const Duration(days: 1)),
    ),
    SupportTicket(
      id: 'TKT-1004',
      subject: 'Document Upload Size Limit',
      description: 'Getting an error when trying to upload a document larger than 10MB. Is there a way to increase the limit?',
      category: TicketCategory.technical,
      priority: TicketPriority.medium,
      status: TicketStatus.inProgress,
      assignedAgent: 'Amit Kumar',
      createdAt: DateTime.now().subtract(const Duration(days: 3)),
      updatedAt: DateTime.now().subtract(const Duration(days: 1)),
    ),
    SupportTicket(
      id: 'TKT-1005',
      subject: 'GST Return Discrepancy',
      description: 'There is a mismatch between the GSTR-1 and GSTR-3B figures for September.',
      category: TicketCategory.compliance,
      priority: TicketPriority.high,
      status: TicketStatus.open,
      assignedAgent: 'Priya Sharma',
      createdAt: DateTime.now().subtract(const Duration(hours: 12)),
      updatedAt: DateTime.now().subtract(const Duration(hours: 12)),
    ),
    SupportTicket(
      id: 'TKT-1006',
      subject: 'Payment Method Update',
      description: 'Need to update my payment method from credit card to UPI.',
      category: TicketCategory.billing,
      priority: TicketPriority.low,
      status: TicketStatus.resolved,
      assignedAgent: 'Billing Team',
      createdAt: DateTime.now().subtract(const Duration(days: 10)),
      updatedAt: DateTime.now().subtract(const Duration(days: 8)),
    ),
  ];
}

/// Support ticket model.
class SupportTicket {
  const SupportTicket({
    required this.id,
    required this.subject,
    required this.description,
    required this.category,
    required this.priority,
    required this.status,
    required this.assignedAgent,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String subject;
  final String description;
  final TicketCategory category;
  final TicketPriority priority;
  final TicketStatus status;
  final String assignedAgent;
  final DateTime createdAt;
  final DateTime updatedAt;
}

/// Ticket category.
enum TicketCategory {
  general,
  compliance,
  billing,
  technical,
}

/// Ticket priority.
enum TicketPriority {
  low,
  medium,
  high,
  urgent,
}

/// Ticket status.
enum TicketStatus {
  open,
  inProgress,
  resolved,
  closed,
}
