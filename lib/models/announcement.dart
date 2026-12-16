class Announcement {
  final int id;
  final String title;
  final String body;
  final String category;
  final String priority;
  final bool isPinned;
  final String? imageUrl;
  final DateTime? expiresAt;
  final DateTime? createdAt;
  final String authorName;
  final String authorRole;

  const Announcement({
    required this.id,
    required this.title,
    required this.body,
    required this.category,
    required this.priority,
    required this.isPinned,
    this.imageUrl,
    this.expiresAt,
    this.createdAt,
    required this.authorName,
    required this.authorRole,
  });

  factory Announcement.fromJson(Map<String, dynamic> json) {
    final user = json['user'] as Map<String, dynamic>?;
    return Announcement(
      id: (json['id'] as num).toInt(),
      title: (json['title'] ?? '') as String,
      body: (json['body'] ?? '') as String,
      category: (json['category'] ?? 'General') as String,
      priority: (json['priority'] ?? 'medium') as String,
      isPinned: json['is_pinned'] == true || json['is_pinned'] == 1,
      imageUrl: json['image_url'] as String?,
      expiresAt: json['expires_at'] != null
          ? DateTime.tryParse(json['expires_at'].toString())
          : null,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString())
          : null,
      authorName: (user?['name'] ?? 'Campus Admin') as String,
      authorRole: (user?['role'] ?? 'admin') as String,
    );
  }
}
