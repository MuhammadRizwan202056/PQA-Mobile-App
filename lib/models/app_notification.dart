class AppNotification {
  final String id;
  final String userId;
  final String role; // 'doctor' | 'employee'
  final String title;
  final String body;
  final String type; // request | accepted | rejected
  final String entityId;
  final bool isRead;
  final DateTime createdAt;

  const AppNotification({
    required this.id,
    required this.userId,
    required this.role,
    required this.title,
    required this.body,
    required this.type,
    required this.entityId,
    required this.isRead,
    required this.createdAt,
  });

  AppNotification copyWith({
    String? id,
    String? userId,
    String? role,
    String? title,
    String? body,
    String? type,
    String? entityId,
    bool? isRead,
    DateTime? createdAt,
  }) {
    return AppNotification(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      role: role ?? this.role,
      title: title ?? this.title,
      body: body ?? this.body,
      type: type ?? this.type,
      entityId: entityId ?? this.entityId,
      isRead: isRead ?? this.isRead,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}