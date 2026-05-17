import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'app_theme.dart';
import 'app_state.dart';
import 'models.dart';
import 'gemini_service.dart';
import 'loading_dots.dart';

class QuizTab extends StatefulWidget {
  const QuizTab({super.key});

  @override
  State<QuizTab> createState() => _QuizTabState();
}

class _QuizTabState extends State<QuizTab> {
  List<QuizQuestion> _questions = [];
  int _index = 0;
  int _score = 0;
  int? _selectedAnswer;
  bool _answered = false;
  bool _loading = false;
  bool _done = false;

  Future<void> _generateQuiz(int count) async {
    final state = Provider.of<AppState>(context, listen: false);
    if (!state.hasDocuments) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Please upload notes first.'),
          backgroundColor: AppColors.card,
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
      return;
    }
    setState(() {
      _loading = true;
      _questions = [];
      _done = false;
      _index = 0;
      _score = 0;
    });

    final prompt =
        'Based on these notes, create exactly $count multiple-choice questions to test understanding. '
        'Return ONLY valid JSON array, no markdown, no explanation:\n'
        '[{"question":"...","options":["A...","B...","C...","D..."],"correct":0,"explanation":"..."}]\n'
        '"correct" is the 0-based index of the right answer.';

    final raw = await GeminiService.sendMessage(
      messages: [
        {'role': 'user', 'content': '${state.context}\n\n$prompt'}
      ],
      systemPrompt: 'You are a quiz generator. Output only valid JSON arrays.',
      maxTokens: 2000,
    );

    try {
      final clean = raw.replaceAll(RegExp(r'```json|```'), '').trim();
      final list = jsonDecode(clean) as List;
      setState(() {
        _questions = list
            .map((e) => QuizQuestion.fromJson(e as Map<String, dynamic>))
            .toList();
        _loading = false;
      });
    } catch (e) {
      setState(() => _loading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not parse quiz. Try again. ($e)')),
        );
      }
    }
  }

  void _answer(int chosen) {
    if (_answered) return;
    setState(() {
      _selectedAnswer = chosen;
      _answered = true;
      if (chosen == _questions[_index].correct) _score++;
    });
  }

  void _next() {
    if (_index + 1 >= _questions.length) {
      setState(() => _done = true);
    } else {
      setState(() {
        _index++;
        _selectedAnswer = null;
        _answered = false;
      });
    }
  }

  void _restart() {
    setState(() {
      _questions = [];
      _done = false;
      _index = 0;
      _score = 0;
      _selectedAnswer = null;
      _answered = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: AppGradients.card,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.border),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.purple.withOpacity(0.2),
                    blurRadius: 30,
                  ),
                ],
              ),
              child: const LoadingDots(),
            ),
            const SizedBox(height: 16),
            const Text('Generating quiz…',
                style: TextStyle(color: AppColors.textMuted, fontSize: 13)),
          ],
        ),
      );
    }
    if (_done) return _buildResult();
    if (_questions.isNotEmpty) return _buildQuestion();
    return _buildEmpty();
  }

  Widget _buildEmpty() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 8),
          const Text('TEST YOUR KNOWLEDGE', style: AppTextStyles.label),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(48),
            decoration: BoxDecoration(
              gradient: AppGradients.card,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: AppColors.border),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.4),
                  blurRadius: 20,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: AppColors.purple.withOpacity(0.1),
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.purple.withOpacity(0.2)),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.purple.withOpacity(0.15),
                        blurRadius: 20,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  child: const Icon(Icons.quiz_outlined,
                      size: 32, color: AppColors.purpleLight),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Generate a quiz from your uploaded notes.',
                  style: TextStyle(color: AppColors.textMuted, fontSize: 13),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: _buildGlowBtn(
                  label: '5 Questions',
                  icon: Icons.auto_awesome,
                  gradient: AppGradients.primary,
                  glowColor: AppColors.purple,
                  onTap: () => _generateQuiz(5),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildOutlineBtn(
                  label: '10 Questions',
                  onTap: () => _generateQuiz(10),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQuestion() {
    final q = _questions[_index];
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Q ${_index + 1} / ${_questions.length}',
                  style: AppTextStyles.mono),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.purple.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.purple.withOpacity(0.3)),
                ),
                child: Text(
                  'Score: $_score',
                  style: const TextStyle(
                    color: AppColors.purpleLight,
                    fontSize: 11,
                    fontFamily: 'Courier',
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: (_index + 1) / _questions.length,
              backgroundColor: AppColors.border,
              valueColor:
                  const AlwaysStoppedAnimation<Color>(AppColors.purple),
              minHeight: 4,
            ),
          ),
          const SizedBox(height: 20),
          // 3D question card
          Container(
            decoration: BoxDecoration(
              gradient: AppGradients.primary,
              borderRadius: BorderRadius.circular(22),
              boxShadow: [
                BoxShadow(
                  color: AppColors.purple.withOpacity(0.4),
                  blurRadius: 30,
                  spreadRadius: -6,
                  offset: const Offset(0, 10),
                ),
                BoxShadow(
                  color: Colors.black.withOpacity(0.5),
                  blurRadius: 20,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            padding: const EdgeInsets.all(2),
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF1A1535), Color(0xFF12122A)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    '${_index + 1}. ${q.question}',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      height: 1.5,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 18),
                  ...q.options.asMap().entries.map((entry) {
                    final i = entry.key;
                    final opt = entry.value;

                    Color bgColor = AppColors.card;
                    Color borderColor = AppColors.border;
                    Color textColor = AppColors.textSecondary;
                    BoxShadow? glow;

                    if (_answered) {
                      if (i == q.correct) {
                        bgColor = AppColors.green.withOpacity(0.15);
                        borderColor = AppColors.green;
                        textColor = AppColors.green;
                        glow = BoxShadow(
                          color: AppColors.green.withOpacity(0.3),
                          blurRadius: 16,
                          spreadRadius: -2,
                        );
                      } else if (i == _selectedAnswer) {
                        bgColor = AppColors.red.withOpacity(0.15);
                        borderColor = AppColors.red;
                        textColor = AppColors.red;
                        glow = BoxShadow(
                          color: AppColors.red.withOpacity(0.3),
                          blurRadius: 16,
                          spreadRadius: -2,
                        );
                      }
                    }

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: GestureDetector(
                        onTap: () => _answer(i),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 250),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 13),
                          decoration: BoxDecoration(
                            color: bgColor,
                            border: Border.all(color: borderColor, width: 1.2),
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: glow != null ? [glow] : null,
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 26,
                                height: 26,
                                decoration: BoxDecoration(
                                  color: borderColor.withOpacity(0.15),
                                  borderRadius: BorderRadius.circular(7),
                                  border: Border.all(
                                      color: borderColor.withOpacity(0.5)),
                                ),
                                child: Center(
                                  child: Text(
                                    ['A', 'B', 'C', 'D'][i],
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                      color: textColor,
                                      fontFamily: 'Courier',
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(opt,
                                    style: TextStyle(
                                        fontSize: 13, color: textColor)),
                              ),
                              if (_answered && i == q.correct)
                                const Icon(Icons.check_circle,
                                    color: AppColors.green, size: 16),
                              if (_answered &&
                                  i == _selectedAnswer &&
                                  i != q.correct)
                                const Icon(Icons.cancel,
                                    color: AppColors.red, size: 16),
                            ],
                          ),
                        ),
                      ),
                    );
                  }),
                  if (_answered && q.explanation.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.cyan.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                            color: AppColors.cyan.withOpacity(0.2)),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('💡 ',
                              style: TextStyle(fontSize: 13)),
                          Expanded(
                            child: Text(
                              q.explanation,
                              style: const TextStyle(
                                fontStyle: FontStyle.italic,
                                fontSize: 12,
                                color: AppColors.textSecondary,
                                height: 1.5,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          if (_answered)
            _buildGlowBtn(
              label: _index + 1 >= _questions.length
                  ? 'See Results'
                  : 'Next Question',
              icon: Icons.arrow_forward_rounded,
              gradient: AppGradients.primary,
              glowColor: AppColors.purple,
              onTap: _next,
            ),
        ],
      ),
    );
  }

  Widget _buildResult() {
    final pct = (_score / _questions.length * 100).round();
    final isGreat = pct >= 80;
    final isOk = pct >= 50;
    final emoji = isGreat ? '🏆' : isOk ? '📚' : '📖';
    final msg = isGreat
        ? 'Excellent work!'
        : isOk
            ? 'Keep studying!'
            : 'Review your notes again.';
    final gradient = isGreat
        ? const LinearGradient(
            colors: [Color(0xFF10B981), Color(0xFF06B6D4)])
        : isOk
            ? AppGradients.gold
            : const LinearGradient(
                colors: [Color(0xFFEF4444), Color(0xFF7C3AED)]);
    final glowColor =
        isGreat ? AppColors.green : isOk ? AppColors.gold : AppColors.red;

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 8),
          Container(
            decoration: BoxDecoration(
              gradient: gradient,
              borderRadius: BorderRadius.circular(22),
              boxShadow: [
                BoxShadow(
                  color: glowColor.withOpacity(0.4),
                  blurRadius: 36,
                  spreadRadius: -6,
                  offset: const Offset(0, 10),
                ),
                BoxShadow(
                  color: Colors.black.withOpacity(0.5),
                  blurRadius: 20,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            padding: const EdgeInsets.all(2),
            child: Container(
              padding: const EdgeInsets.all(36),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF1A1535), Color(0xFF12122A)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                children: [
                  Text(emoji,
                      style: const TextStyle(fontSize: 56)),
                  const SizedBox(height: 14),
                  ShaderMask(
                    shaderCallback: (bounds) =>
                        gradient.createShader(bounds),
                    child: Text(
                      '$_score / ${_questions.length}',
                      style: const TextStyle(
                        fontSize: 40,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 18, vertical: 7),
                    decoration: BoxDecoration(
                      color: glowColor.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                          color: glowColor.withOpacity(0.4)),
                    ),
                    child: Text(
                      '$pct% correct',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: glowColor,
                        fontFamily: 'Courier',
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    msg,
                    style: const TextStyle(
                      fontSize: 14,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: _buildGlowBtn(
                  label: 'New Quiz',
                  icon: Icons.refresh_rounded,
                  gradient: AppGradients.primary,
                  glowColor: AppColors.purple,
                  onTap: () => _generateQuiz(_questions.length),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildOutlineBtn(
                  label: 'Home',
                  onTap: _restart,
                  icon: Icons.home_outlined,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildGlowBtn({
    required String label,
    required IconData icon,
    required LinearGradient gradient,
    required Color glowColor,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 15),
        decoration: BoxDecoration(
          gradient: gradient,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: glowColor.withOpacity(0.5),
              blurRadius: 22,
              spreadRadius: -4,
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 16, color: Colors.white),
            const SizedBox(width: 8),
            Text(label,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }

  Widget _buildOutlineBtn({
    required String label,
    required VoidCallback onTap,
    IconData icon = Icons.home_outlined,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 15),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.glowBorder),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 16, color: AppColors.textSecondary),
            const SizedBox(width: 8),
            Text(label,
                style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                    fontWeight: FontWeight.w500)),
          ],
        ),
      ),
    );
  }
}
