import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/notification.dart';
import '../services/api_service.dart';

class NotificationsScreen extends StatefulWidget {
  final ValueChanged<int>? onNotificationRead;

  const NotificationsScreen({
    super.key,
    this.onNotificationRead,
  });

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final ApiService _apiService = ApiService();
  List<AppNotification> _notifications = [];
  int _unreadCount = 0;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadNotifications();
  }

  Future<void> _loadNotifications() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final result = await _apiService.getNotifications();
      if (!mounted) return;
      final items = result['notifications'] as List<AppNotification>;
      final unread = result['unread_count'] as int;
      setState(() {
        _notifications = items;
        _unreadCount = unread;
        _isLoading = false;
      });
      widget.onNotificationRead?.call(unread);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _markAsRead(int index) async {
    final target = _notifications[index];
    if (target.isRead) return;

    // Optimistic update
    final previousList = List<AppNotification>.from(_notifications);
    final previousUnread = _unreadCount;
    final nextUnread = (_unreadCount - 1).clamp(0, _notifications.length);

    setState(() {
      _notifications[index] = target.copyWith(
        isRead: true,
        readAt: DateTime.now(),
      );
      _unreadCount = nextUnread;
    });
    widget.onNotificationRead?.call(nextUnread);

    try {
      await _apiService.markNotificationAsRead(target.id);
    } catch (e) {
      if (!mounted) return;
      // Rollback on failure
      setState(() {
        _notifications = previousList;
        _unreadCount = previousUnread;
      });
      widget.onNotificationRead?.call(previousUnread);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to mark as read: $e'),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    }
  }

  IconData _iconForType(String type) {
    switch (type.toLowerCase()) {
      case 'announcement':
        return Icons.campaign;
      case 'event':
        return Icons.event;
      case 'schedule':
        return Icons.schedule;
      case 'grade':
      case 'academic':
        return Icons.school;
      default:
        return Icons.notifications;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const Text('Notifications'),
            if (_unreadCount > 0) ...[
              const SizedBox(width: 8),
              Badge(label: Text('$_unreadCount')),
            ],
          ],
        ),
      ),
      body: _buildBody(theme),
    );
  }

  Widget _buildBody(ThemeData theme) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.error_outline, size: 48, color: theme.colorScheme.error),
              const SizedBox(height: 12),
              Text(_error!, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: _loadNotifications,
                icon: const Icon(Icons.refresh),
                label: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    if (_notifications.isEmpty) {
      return RefreshIndicator(
        onRefresh: _loadNotifications,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: const [
            SizedBox(height: 140),
            Icon(Icons.notifications_none, size: 56, color: Colors.grey),
            SizedBox(height: 12),
            Center(child: Text('You are all caught up!')),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadNotifications,
      child: ListView.separated(
        padding: const EdgeInsets.all(12),
        itemCount: _notifications.length,
        separatorBuilder: (_, _) => const SizedBox(height: 8),
        itemBuilder: (context, index) {
          final item = _notifications[index];
          final dateStr = item.createdAt != null
              ? DateFormat.MMMd().add_jm().format(item.createdAt!)
              : '';

          return Card(
            color: item.isRead
                ? null
                : theme.colorScheme.primaryContainer.withValues(alpha: 0.35),
            child: ListTile(
              onTap: () => _markAsRead(index),
              leading: CircleAvatar(
                backgroundColor: item.isRead
                    ? Colors.grey.shade200
                    : theme.colorScheme.primary,
                foregroundColor: item.isRead ? Colors.grey.shade700 : Colors.white,
                child: Icon(_iconForType(item.type)),
              ),
              title: Text(
                item.title,
                style: TextStyle(
                  fontWeight: item.isRead ? FontWeight.normal : FontWeight.bold,
                ),
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 4),
                  Text(item.message),
                  if (dateStr.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      dateStr,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ],
              ),
              trailing: item.isRead
                  ? null
                  : Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primary,
                        shape: BoxShape.circle,
                      ),
                    ),
            ),
          );
        },
      ),
    );
  }
}
