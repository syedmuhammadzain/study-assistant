class StudyDocument {
  final String name;
  final int sizeBytes;
  final String text;

  StudyDocument({
    required this.name,
    required this.sizeBytes,
    required this.text,
  });

  String get sizeFormatted {
    if (sizeBytes < 1024) return '${sizeBytes}B';
    return '${(sizeBytes / 1024).toStringAsFixed(1)}kb';
  }
}

class ChatMessage {
  final String content;
  final bool isUser;

  ChatMessage({required this.content, required this.isUser});
}

class QuizQuestion {
  final String question;
  final List<String> options;
  final int correct;
  final String explanation;

  QuizQuestion({
    required this.question,
    required this.options,
    required this.correct,
    required this.explanation,
  });

  factory QuizQuestion.fromJson(Map<String, dynamic> json) {
    return QuizQuestion(
      question: json['question'] as String,
      options: List<String>.from(json['options']),
      correct: json['correct'] as int,
      explanation: json['explanation'] as String? ?? '',
    );
  }
}
