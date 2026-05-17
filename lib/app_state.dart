import 'package:flutter/foundation.dart';
import 'models.dart';

class AppState extends ChangeNotifier {
  final List<StudyDocument> documents = [];
  final List<ChatMessage> chatMessages = [
    ChatMessage(
      content:
          'Hi! Upload your notes and ask me anything — concepts, definitions, comparisons, anything you\'re unsure about.',
      isUser: false,
    ),
  ];

  String get context {
    if (documents.isEmpty) return '';
    return documents
        .map((d) => '=== ${d.name} ===\n${d.text}')
        .join('\n\n');
  }

  bool get hasDocuments => documents.isNotEmpty;

  void addDocument(StudyDocument doc) {
    if (!documents.any((d) => d.name == doc.name)) {
      documents.add(doc);
      notifyListeners();
    }
  }

  void removeDocument(int index) {
    documents.removeAt(index);
    notifyListeners();
  }

  void addChatMessage(ChatMessage message) {
    chatMessages.add(message);
    notifyListeners();
  }
}
