import 'package:flutter/material.dart';
import '../../theme.dart';
import '../../services/api_service.dart';
import '../../models/message.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final List<ChatMessage> _messages = [];
  final _ctrl    = TextEditingController();
  final _scroll  = ScrollController();
  bool _loading  = true;
  bool _sending  = false;

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    try {
      final data = await ApiService.getChatHistory();
      final msgs = (data['messages'] as List).map((m) => ChatMessage.fromJson(m)).toList();
      setState(() { _messages.addAll(msgs); _loading = false; });
      _scrollToBottom();
    } catch (_) {
      setState(() => _loading = false);
    }
  }

  Future<void> _send() async {
    final text = _ctrl.text.trim();
    if (text.isEmpty || _sending) return;
    _ctrl.clear();

    final tempId = DateTime.now().millisecondsSinceEpoch;
    setState(() {
      _messages.add(ChatMessage(id: tempId, role: 'user', content: text, createdAt: DateTime.now()));
      _sending = true;
    });
    _scrollToBottom();

    try {
      final data = await ApiService.sendMessage(text);
      setState(() {
        _messages.add(ChatMessage(
          id: tempId + 1,
          role: 'assistant',
          content: data['content'],
          createdAt: DateTime.now(),
        ));
      });
    } catch (e) {
      setState(() {
        _messages.add(ChatMessage(
          id: tempId + 1,
          role: 'assistant',
          content: 'Sorry, I had trouble responding. Please try again.',
          createdAt: DateTime.now(),
        ));
      });
    } finally {
      setState(() => _sending = false);
      _scrollToBottom();
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(_scroll.position.maxScrollExtent,
            duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(children: [
        // Header
        Container(
          padding: EdgeInsets.fromLTRB(20, MediaQuery.of(context).padding.top + 12, 20, 14),
          color: MindfulColors.surface,
          child: Row(children: [
            Container(
              width: 38, height: 38,
              decoration: BoxDecoration(shape: BoxShape.circle,
                  gradient: LinearGradient(colors: [MindfulColors.accent100, MindfulColors.accent50])),
              child: Icon(Icons.spa_rounded, color: MindfulColors.accentDeep, size: 18),
            ),
            const SizedBox(width: 10),
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Mindful', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16, color: MindfulColors.ink)),
              Text('Your wellness companion', style: TextStyle(fontSize: 12, color: MindfulColors.ink3)),
            ]),
          ]),
        ),
        Divider(height: 1, color: MindfulColors.bg2),
        // Messages
        Expanded(
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : _messages.isEmpty
                  ? _emptyState()
                  : ListView.builder(
                      controller: _scroll,
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                      itemCount: _messages.length + (_sending ? 1 : 0),
                      itemBuilder: (_, i) {
                        if (_sending && i == _messages.length) return _TypingIndicator();
                        return _MessageBubble(message: _messages[i]);
                      },
                    ),
        ),
        // Input
        _buildInput(),
      ]),
    );
  }

  Widget _emptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(
            width: 64, height: 64,
            decoration: BoxDecoration(shape: BoxShape.circle, color: MindfulColors.accent50),
            child: Icon(Icons.spa_rounded, color: MindfulColors.accentDeep, size: 30),
          ),
          const SizedBox(height: 16),
          const Text('Hi, I\'m Mindful', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: MindfulColors.ink)),
          const SizedBox(height: 8),
          Text(
            'I\'m here to listen and support you. How are you feeling today?',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 15, color: MindfulColors.ink2, height: 1.5),
          ),
          const SizedBox(height: 24),
          ...[
            "How are you feeling today?",
            "I've been stressed lately.",
            "Help me understand my mood patterns.",
          ].map((s) => GestureDetector(
            onTap: () { _ctrl.text = s; _send(); },
            child: Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: MindfulColors.surface,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: MindfulColors.bg2),
              ),
              child: Text(s, style: TextStyle(fontSize: 14, color: MindfulColors.accentDeep, fontWeight: FontWeight.w500)),
            ),
          )),
        ]),
      ),
    );
  }

  Widget _buildInput() {
    return Container(
      padding: EdgeInsets.fromLTRB(16, 10, 16, MediaQuery.of(context).padding.bottom + 10),
      decoration: BoxDecoration(
        color: MindfulColors.surface,
        border: Border(top: BorderSide(color: MindfulColors.bg2)),
      ),
      child: Row(children: [
        Expanded(
          child: TextField(
            controller: _ctrl,
            minLines: 1,
            maxLines: 4,
            textInputAction: TextInputAction.send,
            onSubmitted: (_) => _send(),
            decoration: InputDecoration(
              hintText: 'Message Mindful…',
              filled: true,
              fillColor: MindfulColors.bg,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(22),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            ),
          ),
        ),
        const SizedBox(width: 8),
        GestureDetector(
          onTap: _send,
          child: Container(
            width: 44, height: 44,
            decoration: BoxDecoration(shape: BoxShape.circle, color: MindfulColors.accent),
            child: const Icon(Icons.arrow_upward_rounded, color: Colors.white, size: 20),
          ),
        ),
      ]),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  final ChatMessage message;
  const _MessageBubble({required this.message});

  @override
  Widget build(BuildContext context) {
    final isUser = message.isUser;
    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.78),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: isUser ? MindfulColors.accent : MindfulColors.surface,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(18),
            topRight: const Radius.circular(18),
            bottomLeft: Radius.circular(isUser ? 18 : 4),
            bottomRight: Radius.circular(isUser ? 4 : 18),
          ),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 6, offset: const Offset(0, 2))],
        ),
        child: Text(
          message.content,
          style: TextStyle(
            color: isUser ? Colors.white : MindfulColors.ink,
            fontSize: 15, height: 1.4,
          ),
        ),
      ),
    );
  }
}

class _TypingIndicator extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: MindfulColors.surface,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(18), topRight: Radius.circular(18), bottomRight: Radius.circular(18), bottomLeft: Radius.circular(4),
          ),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          _Dot(delay: 0), const SizedBox(width: 4),
          _Dot(delay: 150), const SizedBox(width: 4),
          _Dot(delay: 300),
        ]),
      ),
    );
  }
}

class _Dot extends StatefulWidget {
  final int delay;
  const _Dot({required this.delay});
  @override
  State<_Dot> createState() => _DotState();
}

class _DotState extends State<_Dot> with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 600))
      ..repeat(reverse: true);
    _anim = CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut);
    Future.delayed(Duration(milliseconds: widget.delay), () {
      if (mounted) _ctrl.forward();
    });
  }

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _anim,
    builder: (_, __) => Container(
      width: 7, height: 7,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: MindfulColors.ink3.withOpacity(0.4 + _anim.value * 0.6),
      ),
    ),
  );
}
