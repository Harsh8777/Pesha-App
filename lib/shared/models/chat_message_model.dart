/// Chat message data model for the Pesha application.
///
/// Represents a single message in a conversation,
/// supporting text, attachments, and system messages.
class ChatMessageModel {
  const ChatMessageModel({
    required this.id,
    required this.conversationId,
    required this.senderId,
    required this.content,
    required this.type,
    this.senderName,
    this.senderAvatarUrl,
    this.attachments = const [],
    this.replyToId,
    this.isRead = false,
    this.isEdited = false,
    this.metadata,
    required this.createdAt,
    this.editedAt,
  });

  /// Unique message identifier.
  final String id;

  /// ID of the conversation this message belongs to.
  final String conversationId;

  /// ID of the message sender.
  final String senderId;

  /// Message text content.
  final String content;

  /// Message type.
  final MessageType type;

  /// Sender's display name.
  final String? senderName;

  /// Sender's avatar URL.
  final String? senderAvatarUrl;

  /// File attachments.
  final List<MessageAttachment> attachments;

  /// ID of the message being replied to.
  final String? replyToId;

  /// Whether the message has been read.
  final bool isRead;

  /// Whether the message has been edited.
  final bool isEdited;

  /// Additional metadata (e.g., AI context, system event data).
  final Map<String, dynamic>? metadata;

  /// Message creation timestamp.
  final DateTime createdAt;

  /// Last edit timestamp.
  final DateTime? editedAt;

  /// Whether this is a system-generated message.
  bool get isSystemMessage => type == MessageType.system;

  /// Whether this message has attachments.
  bool get hasAttachments => attachments.isNotEmpty;

  /// Creates a copy with the given fields overridden.
  ChatMessageModel copyWith({
    String? id,
    String? conversationId,
    String? senderId,
    String? content,
    MessageType? type,
    String? senderName,
    String? senderAvatarUrl,
    List<MessageAttachment>? attachments,
    String? replyToId,
    bool? isRead,
    bool? isEdited,
    Map<String, dynamic>? metadata,
    DateTime? createdAt,
    DateTime? editedAt,
  }) {
    return ChatMessageModel(
      id: id ?? this.id,
      conversationId: conversationId ?? this.conversationId,
      senderId: senderId ?? this.senderId,
      content: content ?? this.content,
      type: type ?? this.type,
      senderName: senderName ?? this.senderName,
      senderAvatarUrl: senderAvatarUrl ?? this.senderAvatarUrl,
      attachments: attachments ?? this.attachments,
      replyToId: replyToId ?? this.replyToId,
      isRead: isRead ?? this.isRead,
      isEdited: isEdited ?? this.isEdited,
      metadata: metadata ?? this.metadata,
      createdAt: createdAt ?? this.createdAt,
      editedAt: editedAt ?? this.editedAt,
    );
  }

  /// Creates a ChatMessageModel from a JSON map.
  factory ChatMessageModel.fromJson(Map<String, dynamic> json) {
    return ChatMessageModel(
      id: json['id'] as String,
      conversationId: json['conversation_id'] as String,
      senderId: json['sender_id'] as String,
      content: json['content'] as String,
      type: MessageType.fromString(json['type'] as String),
      senderName: json['sender_name'] as String?,
      senderAvatarUrl: json['sender_avatar_url'] as String?,
      attachments: (json['attachments'] as List<dynamic>?)
              ?.map(
                  (e) => MessageAttachment.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      replyToId: json['reply_to_id'] as String?,
      isRead: json['is_read'] as bool? ?? false,
      isEdited: json['is_edited'] as bool? ?? false,
      metadata: json['metadata'] as Map<String, dynamic>?,
      createdAt: DateTime.parse(json['created_at'] as String),
      editedAt: json['edited_at'] != null
          ? DateTime.parse(json['edited_at'] as String)
          : null,
    );
  }

  /// Converts the model to a JSON map.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'conversation_id': conversationId,
      'sender_id': senderId,
      'content': content,
      'type': type.value,
      'sender_name': senderName,
      'sender_avatar_url': senderAvatarUrl,
      'attachments': attachments.map((e) => e.toJson()).toList(),
      'reply_to_id': replyToId,
      'is_read': isRead,
      'is_edited': isEdited,
      'metadata': metadata,
      'created_at': createdAt.toIso8601String(),
      'edited_at': editedAt?.toIso8601String(),
    };
  }
}

/// Message attachment model.
class MessageAttachment {
  const MessageAttachment({
    required this.id,
    required this.fileName,
    required this.fileUrl,
    required this.fileType,
    required this.fileSize,
    this.thumbnailUrl,
  });

  final String id;
  final String fileName;
  final String fileUrl;
  final String fileType;
  final int fileSize;
  final String? thumbnailUrl;

  factory MessageAttachment.fromJson(Map<String, dynamic> json) {
    return MessageAttachment(
      id: json['id'] as String,
      fileName: json['file_name'] as String,
      fileUrl: json['file_url'] as String,
      fileType: json['file_type'] as String,
      fileSize: json['file_size'] as int,
      thumbnailUrl: json['thumbnail_url'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'file_name': fileName,
      'file_url': fileUrl,
      'file_type': fileType,
      'file_size': fileSize,
      'thumbnail_url': thumbnailUrl,
    };
  }
}

/// Conversation model for grouping messages.
class ConversationModel {
  const ConversationModel({
    required this.id,
    required this.title,
    required this.participants,
    this.lastMessage,
    this.unreadCount = 0,
    this.isGroup = false,
    this.avatarUrl,
    required this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String title;
  final List<String> participants;
  final ChatMessageModel? lastMessage;
  final int unreadCount;
  final bool isGroup;
  final String? avatarUrl;
  final DateTime createdAt;
  final DateTime? updatedAt;

  factory ConversationModel.fromJson(Map<String, dynamic> json) {
    return ConversationModel(
      id: json['id'] as String,
      title: json['title'] as String,
      participants: (json['participants'] as List<dynamic>)
          .map((e) => e as String)
          .toList(),
      lastMessage: json['last_message'] != null
          ? ChatMessageModel.fromJson(
              json['last_message'] as Map<String, dynamic>)
          : null,
      unreadCount: json['unread_count'] as int? ?? 0,
      isGroup: json['is_group'] as bool? ?? false,
      avatarUrl: json['avatar_url'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'participants': participants,
      'last_message': lastMessage?.toJson(),
      'unread_count': unreadCount,
      'is_group': isGroup,
      'avatar_url': avatarUrl,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }
}

/// Message type enumeration.
enum MessageType {
  text('text'),
  image('image'),
  file('file'),
  system('system'),
  aiResponse('ai_response');

  const MessageType(this.value);
  final String value;

  static MessageType fromString(String value) {
    return MessageType.values.firstWhere(
      (t) => t.value == value,
      orElse: () => MessageType.text,
    );
  }
}
