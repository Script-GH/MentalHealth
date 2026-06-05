class ChatMessage {
  final int id;
  final String role;
  final String content;
  final DateTime createdAt;

  const ChatMessage({
    required this.id,
    required this.role,
    required this.content,
    required this.createdAt,
  });

  bool get isUser => role == 'user';

  factory ChatMessage.fromJson(Map<String, dynamic> j) => ChatMessage(
    id: j['id'],
    role: j['role'],
    content: j['content'],
    createdAt: DateTime.parse(j['created_at']),
  );
}
