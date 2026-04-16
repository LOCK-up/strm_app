class Task {
  String id;
  String title;
  String description;
  int isSynced; // 0 = local only, 1 = synced to cloud

  Task({
    required this.id,
    required this.title,
    required this.description,
    this.isSynced = 0,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'isSynced': isSynced,
    };
  }

  factory Task.fromMap(Map<String, dynamic> map) {
    return Task(
      id: map['id'],
      title: map['title'],
      description: map['description'],
      isSynced: map['isSynced'] ?? 0,
    );
  }
}