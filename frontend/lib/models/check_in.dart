class CheckIn {
  final int id;
  final int mood;
  final int energy;
  final int stress;
  final String tags;
  final String notes;
  final String aiReflection;
  final DateTime createdAt;

  const CheckIn({
    required this.id,
    required this.mood,
    required this.energy,
    required this.stress,
    required this.tags,
    required this.notes,
    required this.aiReflection,
    required this.createdAt,
  });

  factory CheckIn.fromJson(Map<String, dynamic> j) => CheckIn(
    id: j['id'],
    mood: j['mood'],
    energy: j['energy'],
    stress: j['stress'],
    tags: j['tags'] ?? '',
    notes: j['notes'] ?? '',
    aiReflection: j['ai_reflection'] ?? '',
    createdAt: DateTime.parse(j['created_at']),
  );
}
