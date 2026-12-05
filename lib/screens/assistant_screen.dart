import 'package:flutter/material.dart';

import '../models/chat_message.dart';
import '../models/study_topic.dart';
import '../services/ai_service.dart';

class AssistantScreen extends StatefulWidget {
  final StudyTopic topic;
  final AiService aiService;

  const AssistantScreen({
    super.key,
    required this.topic,
    required this.aiService,
  });

  @override
  State<AssistantScreen> createState() => _AssistantScreenState();
}

class _AssistantScreenState extends State<AssistantScreen> {
  final _controller = TextEditingController();
  final _scrollController = ScrollController();
  final _messages = <ChatMessage>[];

  bool _isLoading = false;
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scrollController.hasClients) return;

      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    });
  }

  void _send(String value) {
    final text = value.trim();
    if (text.isEmpty || text.length > 1500 || _isLoading || _error != null) {
      return;
    }

    setState(() {
      _messages.add(ChatMessage(text: text, isUser: true));
      _controller.clear();
    });

    _requestAnswer();
  }

  Future<void> _requestAnswer() async {
    if (_isLoading || _messages.isEmpty || !_messages.last.isUser) return;

    setState(() {
      _isLoading = true;
      _error = null;
    });
    _scrollToBottom();

    try {
      final response = await widget.aiService.answer(
        topic: widget.topic,
        messages: List<ChatMessage>.unmodifiable(_messages),
      );

      if (!mounted) return;

      setState(() {
        _messages.add(ChatMessage(text: response, isUser: false));
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
        _error = error is AiServiceException
            ? error.message
            : 'No se pudo completar la consulta. Inténtalo nuevamente.';
      });
    }

    _scrollToBottom();
  }

  void _editQuestion() {
    if (_isLoading || _error == null || _messages.isEmpty) return;

    setState(() {
      _controller.text = _messages.removeLast().text;
      _controller.selection = TextSelection.collapsed(
        offset: _controller.text.length,
      );
      _error = null;
    });
  }

  void _clearConversation() {
    setState(() {
      _messages.clear();
      _controller.clear();
      _error = null;
    });
  }

  Widget _messageBubble(ChatMessage message) {
    final colors = Theme.of(context).colorScheme;

    return Align(
      alignment: message.isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width * .86,
        ),
        child: Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: message.isUser
                ? colors.primaryContainer
                : colors.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                message.isUser ? 'Tú' : 'AeroMentor',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: message.isUser
                      ? colors.onPrimaryContainer
                      : colors.onSurface,
                ),
              ),
              const SizedBox(height: 6),
              SelectableText(
                message.text,
                style: TextStyle(
                  color: message.isUser
                      ? colors.onPrimaryContainer
                      : colors.onSurface,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final hasConversation = _messages.isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.topic.title),
        actions: [
          IconButton(
            tooltip: 'Nueva conversación',
            icon: const Icon(Icons.refresh),
            onPressed: _isLoading || !hasConversation
                ? null
                : _clearConversation,
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              color: colors.secondaryContainer,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Text(
                'Uso educativo • IA, no asesoramiento de vuelo.',
                style: TextStyle(color: colors.onSecondaryContainer),
              ),
            ),
            Expanded(
              child: ListView(
                controller: _scrollController,
                padding: const EdgeInsets.all(16),
                children: [
                  if (!hasConversation) ...[
                    Icon(widget.topic.icon, size: 52, color: colors.primary),
                    const SizedBox(height: 12),
                    Text(
                      '¿Qué quieres aprender?',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 8),
                    Text(widget.topic.description, textAlign: TextAlign.center),
                    const SizedBox(height: 20),
                    for (final suggestion in widget.topic.suggestions)
                      Card(
                        child: ListTile(
                          title: Text(suggestion),
                          trailing: const Icon(Icons.arrow_forward),
                          onTap: () => _send(suggestion),
                        ),
                      ),
                  ],
                  for (final message in _messages) _messageBubble(message),
                  if (_isLoading)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 12),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                          SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'AeroMentor está preparando una respuesta...',
                            ),
                          ),
                        ],
                      ),
                    ),
                  if (_error != null)
                    Card(
                      color: colors.errorContainer,
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _error!,
                              style: TextStyle(color: colors.onErrorContainer),
                            ),
                            Wrap(
                              children: [
                                TextButton(
                                  onPressed: _requestAnswer,
                                  child: const Text('Reintentar'),
                                ),
                                TextButton(
                                  onPressed: _editQuestion,
                                  child: const Text('Editar pregunta'),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: TextField(
                      key: const Key('questionField'),
                      controller: _controller,
                      enabled: !_isLoading && _error == null,
                      minLines: 1,
                      maxLines: 4,
                      maxLength: 1500,
                      decoration: const InputDecoration(
                        hintText: 'Escribe una pregunta...',
                        counterText: '',
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    tooltip: 'Enviar pregunta',
                    onPressed: _isLoading || _error != null
                        ? null
                        : () => _send(_controller.text),
                    icon: const Icon(Icons.send),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
