class DiaryEntry {
  final int? id;
  final String title;
  final DateTime date;
  final String? imagePath;
  final String? content;
  final bool reminder;
  final String? reminderType; // 'bell', 'email', 'notification'
  final String? reminderInterval; // '3_months', '1_year', '10_years'
  final DateTime createdAt;

  DiaryEntry({
    this.id,
    required this.title,
    required this.date,
    this.imagePath,
    this.content,
    this.reminder = false,
    this.reminderType,
    this.reminderInterval,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'date': date.toIso8601String(),
      'imagePath': imagePath,
      'content': content,
      'reminder': reminder ? 1 : 0,
      'reminderType': reminderType,
      'reminderInterval': reminderInterval,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory DiaryEntry.fromMap(Map<String, dynamic> map) {
    return DiaryEntry(
      id: map['id'],
      title: map['title'],
      date: DateTime.parse(map['date']),
      imagePath: map['imagePath'],
      content: map['content'],
      reminder: map['reminder'] == 1,
      reminderType: map['reminderType'],
      reminderInterval: map['reminderInterval'],
      createdAt: DateTime.parse(map['createdAt']),
    );
  }

  DiaryEntry copyWith({
    int? id,
    String? title,
    DateTime? date,
    String? imagePath,
    String? content,
    bool? reminder,
    String? reminderType,
    String? reminderInterval,
  }) {
    return DiaryEntry(
      id: id ?? this.id,
      title: title ?? this.title,
      date: date ?? this.date,
      imagePath: imagePath ?? this.imagePath,
      content: content ?? this.content,
      reminder: reminder ?? this.reminder,
      reminderType: reminderType ?? this.reminderType,
      reminderInterval: reminderInterval ?? this.reminderInterval,
      createdAt: this.createdAt,
    );
  }
}
