import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Model for an AI chat message.
class AiMessage {
  const AiMessage({
    required this.id,
    required this.content,
    required this.isUser,
    required this.timestamp,
  });

  final String id;
  final String content;
  final bool isUser;
  final DateTime timestamp;
}

/// Model for an AI suggestion.
class AiSuggestion {
  const AiSuggestion({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
  });

  final String id;
  final String title;
  final String description;
  final String icon;
}

/// Provider for AI chat messages.
final aiMessagesProvider =
    StateNotifierProvider<AiMessagesNotifier, List<AiMessage>>((ref) {
  return AiMessagesNotifier();
});

/// Provider for AI typing state.
final aiTypingProvider = StateProvider<bool>((ref) => false);

/// Provider for AI suggestions.
final aiSuggestionsProvider = Provider<List<AiSuggestion>>((ref) {
  return const [
    AiSuggestion(
      id: 'gst_status',
      title: 'Check my GST status',
      description: 'View your current GST filing status and upcoming deadlines',
      icon: 'receipt',
    ),
    AiSuggestion(
      id: 'deadlines',
      title: 'Upcoming deadlines',
      description: 'See all compliance deadlines for the next 30 days',
      icon: 'calendar',
    ),
    AiSuggestion(
      id: 'recommend',
      title: 'Recommend services',
      description: 'Get personalized service recommendations for your business',
      icon: 'recommend',
    ),
    AiSuggestion(
      id: 'health',
      title: 'Compliance health',
      description: 'Check your overall compliance health score and risk areas',
      icon: 'health',
    ),
  ];
});

/// Notifier for managing AI chat messages.
class AiMessagesNotifier extends StateNotifier<List<AiMessage>> {
  AiMessagesNotifier()
      : super([
          AiMessage(
            id: 'welcome',
            content:
                'Hello! I\'m your AI compliance assistant. I can help you with GST filings, tax deadlines, service recommendations, and compliance health checks. How can I assist you today?',
            isUser: false,
            timestamp: DateTime.now(),
          ),
        ]);

  /// Send a user message and get a mock AI response.
  Future<void> sendMessage(String content) async {
    // Add user message
    final userMessage = AiMessage(
      id: 'user_${DateTime.now().millisecondsSinceEpoch}',
      content: content,
      isUser: true,
      timestamp: DateTime.now(),
    );
    state = [...state, userMessage];

    // Simulate AI thinking delay
    await Future.delayed(const Duration(seconds: 1));

    // Generate mock response
    final response = _getMockResponse(content);
    final aiMessage = AiMessage(
      id: 'ai_${DateTime.now().millisecondsSinceEpoch}',
      content: response,
      isUser: false,
      timestamp: DateTime.now(),
    );
    state = [...state, aiMessage];
  }

  /// Handle suggestion tap.
  Future<void> handleSuggestion(AiSuggestion suggestion) async {
    await sendMessage(suggestion.title);
  }

  String _getMockResponse(String query) {
    final lowerQuery = query.toLowerCase();

    if (lowerQuery.contains('gst')) {
      return 'Your GST filing status looks good! Your GSTR-1 for this month is due on the 11th, and GSTR-3B is due on the 20th. You have 3 pending invoices to reconcile. Would you like me to help you prepare the filing?';
    }

    if (lowerQuery.contains('deadline') || lowerQuery.contains('upcoming')) {
      return 'Here are your upcoming deadlines:\n\n'
          '1. GSTR-1 Filing - Dec 11, 2024\n'
          '2. TDS Return Q3 - Dec 15, 2024\n'
          '3. GSTR-3B - Dec 20, 2024\n'
          '4. PF Payment - Dec 15, 2024\n\n'
          'Would you like me to set reminders for any of these?';
    }

    if (lowerQuery.contains('recommend') || lowerQuery.contains('service')) {
      return 'Based on your business profile, I recommend:\n\n'
          '1. Annual ROC Filing - Your company\'s annual return is due in January\n'
          '2. Tax Planning Advisory - End of financial year planning can save up to 15% in taxes\n'
          '3. ESI Registration - With your growing team, this may be required\n\n'
          'Would you like details on any of these services?';
    }

    if (lowerQuery.contains('health') || lowerQuery.contains('compliance')) {
      return 'Your compliance health score is 87/100 (Good).\n\n'
          'Areas of attention:\n'
          '- GST reconciliation has 3 mismatches\n'
          '- TDS certificates pending for 2 vendors\n'
          '- Board resolution minutes need updating\n\n'
          'Overall, your compliance posture is strong. Would you like me to help resolve any of these items?';
    }

    return 'I understand your question. Let me look into that for you. Based on your business profile and compliance history, I can provide personalized guidance. Could you provide more details about what specific aspect you need help with?';
  }
}
