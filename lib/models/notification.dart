class AppNotification {
  final int id;
  final String title;
  final String message;
  final String type;
  final String? icon;
  final bool isRead;
  final String? actionUrl;
  final DateTime? readAt;
  final DateTime? createdAt;

  const AppNotification({
    required this.id,
    required this.title,
    required this.message,
    required this.type,
    this.icon,
    required this.isRead,
    this.actionUrl,
    this.readAt,
    this.createdAt,
  });

  factory AppNotification.fromJson(Map<String, dynamic> json) {
    return AppNotification(
      id: (json['id'] as num).toInt(),
      title: (json['title'] ?? '') as String,
      message: (json['message'] ?? '') as String,
      type: (json['type'] ?? 'general') as String,
      icon: json['icon'] as String?,
      isRead: json['is_read'] == true || json['is_read'] == 1,
      actionUrl: json['action_url'] as String?,
      readAt: json['read_at'] != null
          ? DateTime.tryParse(json['read_at'].toString())
          : null,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString())
          : null,
    );
  }

  AppNotification copyWith({
    bool? isRead,
    DateTime? readAt,
  }) {
    return AppNotification(
      id: id,
      title: title,
      message: message,
      type: type,
      icon: icon,
      isRead: isRead ?? this.isRead,
      actionUrl: actionUrl,
      readAt: readAt ?? this.readAt,
      createdAt: createdAt,
    );
  }
}
