import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'app_theme.dart';
import 'app_state.dart';
import 'models.dart';
import 'gemini_service.dart';
import 'loading_dots.dart';

class AskTab extends StatefulWidget {
  const AskTab({super.key});

  @override
  State<AskTab> createState() => _AskTabState();
}

class _AskTabState extends State<AskTab> {
  final _controller = TextEditingController();
  final _scrollController = ScrollController();
  bool _loading = false;
  final List<Map<String, String>> _history = [];

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _sendMessage() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    _controller.clear();

    final state = Provider.of<AppState>(context, listen: false);
    state.addChatMessage(ChatMessage(content: text, isUser: true));
    setState(() => _loading = true);
    _scrollToBottom();

    final contextPrefix =
        state.hasDocuments ? 'Context:\n${state.context}\n\nQuestion: ' : '';
    _history.add({'role': 'user', 'content': '$contextPrefix$text'});

    final reply = await GeminiService.sendMessage(
      messages: _history,
      systemPrompt:
          'You are a helpful AI study tutor. Answer questions based on the provided notes. Be clear, concise, and educational. If notes are not provided, use general knowledge.',
    );

    _history.add({'role': 'assistant', 'content': reply});
    state.addChatMessage(ChatMessage(content: reply, isUser: false));
    setState(() => _loading = false);
    _scrollToBottom();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = Provider.of<AppState>(context);
    return Column(
      children: [
        Expanded(
          child: ListView.builder(
            controller: _scrollController,
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            itemCount: state.chatMessages.length + (_loading ? 1 : 0),
            itemBuilder: (ctx, i) {
              if (i == state.chatMessages.length) {
                return const _ChatBubble(content: null, isUser: false);
              }
              final msg = state.chatMessages[i];
              return _ChatBubble(content: msg.content, isUser: msg.isUser);
            },
          ),
        ),
        Container(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 20),
          decoration: BoxDecoration(
            color: AppColors.surface.withOpacity(0.95),
            border: Border(top: BorderSide(color: AppColors.border, width: 1)),
            boxShadow: [
              BoxShadow(
                color: AppColors.purple.withOpacity(0.12),
                blurRadius: 24,
                offset: const Offset(0, -4),
              ),
            ],
          ),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _controller,
                  onSubmitted: (_) => _sendMessage(),
                  style: const TextStyle(
                      fontSize: 13, color: AppColors.textPrimary),
                  decoration: InputDecoration(
                    hintText: 'Ask anything about your notes...',
                    hintStyle: const TextStyle(
                        color: AppColors.textMuted, fontSize: 13),
                    filled: true,
                    fillColor: AppColors.card,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide:
                          BorderSide(color: AppColors.border, width: 1),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide:
                          BorderSide(color: AppColors.border, width: 1),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(
                          color: AppColors.purple, width: 1.5),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              GestureDetector(
                onTap: _loading ? null : _sendMessage,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    gradient: _loading ? null : AppGradients.primary,
                    color: _loading ? AppColors.card : null,
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: _loading
                        ? null
                        : [
                            BoxShadow(
                              color: AppColors.purple.withOpacity(0.5),
                              blurRadius: 18,
                              spreadRadius: -2,
                            ),
                          ],
                  ),
                  child: Icon(
                    Icons.send_rounded,
                    size: 18,
                    color: _loading ? AppColors.textMuted : Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ChatBubble extends StatelessWidget {
  final String? content;
  final bool isUser;

  const _ChatBubble({required this.content, required this.isUser});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Column(
        crossAxisAlignment:
            isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment:
                isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
            children: [
              if (!isUser)
                Container(
                  width: 22,
                  height: 22,
                  margin: const EdgeInsets.only(right: 8),
                  decoration: BoxDecoration(
                    gradient: AppGradients.primary,
                    borderRadius: BorderRadius.circular(7),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.purple.withOpacity(0.5),
                        blurRadius: 8,
                      ),
                    ],
                  ),
                  child: const Icon(Icons.auto_awesome,
                      size: 11, color: Colors.white),
                ),
              Text(
                isUser ? 'You' : 'AI Tutor',
                style: const TextStyle(
                  fontSize: 10,
                  color: AppColors.textMuted,
                  fontFamily: 'Courier',
                  letterSpacing: 0.5,
                ),
              ),
              if (isUser) ...[
                const SizedBox(width: 8),
                Container(
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    color: AppColors.card,
                    borderRadius: BorderRadius.circular(7),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: const Icon(Icons.person_outline,
                      size: 12, color: AppColors.textMuted),
                ),
              ],
            ],
          ),
          const SizedBox(height: 6),
          Container(
            constraints: BoxConstraints(
                maxWidth: MediaQuery.of(context).size.width * 0.78),
            padding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              gradient: isUser ? AppGradients.primary : null,
              color: isUser ? null : AppColors.card,
              border:
                  isUser ? null : Border.all(color: AppColors.border, width: 1),
              borderRadius: BorderRadius.only(
                topLeft: const Radius.circular(16),
                topRight: const Radius.circular(16),
                bottomLeft: isUser
                    ? const Radius.circular(16)
                    : const Radius.circular(4),
                bottomRight: isUser
                    ? const Radius.circular(4)
                    : const Radius.circular(16),
              ),
              boxShadow: isUser
                  ? [
                      BoxShadow(
                        color: AppColors.purple.withOpacity(0.4),
                        blurRadius: 20,
                        offset: const Offset(0, 4),
                      ),
                    ]
                  : [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.35),
                        blurRadius: 12,
                        offset: const Offset(0, 3),
                      ),
                    ],
            ),
            child: content == null
                ? const LoadingDots()
                : Text(
                    content!,
                    style: TextStyle(
                      fontSize: 13.5,
                      height: 1.6,
                      color: isUser
                          ? Colors.white
                          : AppColors.textSecondary,
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
