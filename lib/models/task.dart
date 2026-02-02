class Task {
  final int id;
  final int? taskInfoId;
  final String title;
  final String content;
  final DateTime createdAt;
  final String? authorName;
  final String? assignedByName;
  final String? assignedToName;
  final int? assignedTo;
  final DateTime? deadline;
  final String status;

  Task({
    required this.id,
    this.taskInfoId,
    required this.title,
    required this.content,
    required this.createdAt,
    this.authorName,
    this.assignedByName,
    this.assignedToName,
    this.assignedTo,
    this.deadline,
    required this.status,
  });

  factory Task.fromJson(Map<String, dynamic> json) {
    return Task(
      id: json['id'] as int,
      taskInfoId: json['task_info_id'] as int?,
      title: json['title'] as String,
      content: json['content'] as String,
      createdAt: DateTime.parse(json['created_at']),
      authorName: json['author_name'] as String?,
      assignedByName: json['assigned_by_name'] as String?,
      assignedToName: json['assigned_to_name'] as String?,
      assignedTo: json['assigned_to'] as int?,
      deadline: json['deadline'] != null 
          ? DateTime.parse(json['deadline']) 
          : null,
      status: json['status'] as String? ?? 'pending',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'task_info_id': taskInfoId,
      'title': title,
      'content': content,
      'created_at': createdAt.toIso8601String(),
      'author_name': authorName,
      'assigned_by_name': assignedByName,
      'assigned_to_name': assignedToName,
      'assigned_to': assignedTo,
      'deadline': deadline?.toIso8601String(),
      'status': status,
    };
  }

  bool get isCompleted => status == 'completed';
  bool get isPending => status == 'pending';
  
  bool get isOverdue {
    if (deadline == null || isCompleted) return false;
    return DateTime.now().isAfter(deadline!);
  }

  bool get isDueSoon {
    if (deadline == null || isCompleted || isOverdue) return false;
    final hoursUntilDeadline = deadline!.difference(DateTime.now()).inHours;
    return hoursUntilDeadline <= 24 && hoursUntilDeadline > 0;
  }
}
