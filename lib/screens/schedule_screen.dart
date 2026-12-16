import 'package:flutter/material.dart';

import '../models/schedule.dart';
import '../services/api_service.dart';

class ScheduleScreen extends StatefulWidget {
  const ScheduleScreen({super.key});

  @override
  State<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends State<ScheduleScreen>
    with SingleTickerProviderStateMixin {
  static const List<String> _days = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  final ApiService _apiService = ApiService();
  late final TabController _tabController;

  ScheduleData? _scheduleData;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    // DateTime.weekday: Monday = 1 .. Sunday = 7
    final todayIndex = (DateTime.now().weekday - 1).clamp(0, 6);
    _tabController = TabController(
      length: _days.length,
      vsync: this,
      initialIndex: todayIndex,
    );
    _loadSchedule();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadSchedule() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final data = await _apiService.getSchedule();
      if (!mounted) return;
      setState(() {
        _scheduleData = data;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  List<ScheduleItem> _classesForDay(String dayName) {
    final weekly = _scheduleData?.weeklySchedule ?? const [];
    for (final day in weekly) {
      if (day.day.toLowerCase() == dayName.toLowerCase()) {
        return day.classes;
      }
    }
    return const [];
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Class Schedule'),
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          tabs: _days.map((day) => Tab(text: day.substring(0, 3))).toList(),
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
                onPressed: _loadSchedule,
                icon: const Icon(Icons.refresh),
                label: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    final data = _scheduleData;

    return Column(
      children: [
        if (data != null)
          Container(
            width: double.infinity,
            margin: const EdgeInsets.all(12),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: theme.colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _SummaryStat(
                  label: 'Subjects',
                  value: '${data.totalSubjects}',
                ),
                _SummaryStat(
                  label: 'Units',
                  value: '${data.totalUnits}',
                ),
                _SummaryStat(
                  label: 'Term',
                  value: data.semester.isNotEmpty
                      ? '${data.semester} • ${data.schoolYear}'
                      : data.schoolYear,
                ),
              ],
            ),
          ),
        Expanded(
          child: TabBarView(
            controller: _tabController,
            children: _days.map((day) {
              final classes = _classesForDay(day);
              if (classes.isEmpty) {
                return RefreshIndicator(
                  onRefresh: _loadSchedule,
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: [
                      const SizedBox(height: 100),
                      const Icon(Icons.free_breakfast_outlined,
                          size: 52, color: Colors.grey),
                      const SizedBox(height: 12),
                      Center(child: Text('No classes scheduled on $day.')),
                    ],
                  ),
                );
              }

              return RefreshIndicator(
                onRefresh: _loadSchedule,
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  itemCount: classes.length,
                  itemBuilder: (context, index) {
                    final item = classes[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      child: ListTile(
                        contentPadding: const EdgeInsets.all(14),
                        title: Text(
                          '${item.subjectCode} — ${item.subjectName}',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('${item.timeStart} - ${item.timeEnd}'),
                              const SizedBox(height: 2),
                              Text('Room: ${item.room} • ${item.instructor}'),
                              if (item.section.isNotEmpty)
                                Text('Section: ${item.section} (${item.type})'),
                            ],
                          ),
                        ),
                        trailing: Chip(
                          label: Text('${item.units}u'),
                          visualDensity: VisualDensity.compact,
                        ),
                      ),
                    );
                  },
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}

class _SummaryStat extends StatelessWidget {
  final String label;
  final String value;

  const _SummaryStat({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          value,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: theme.colorScheme.onPrimaryContainer,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onPrimaryContainer,
          ),
        ),
      ],
    );
  }
}
