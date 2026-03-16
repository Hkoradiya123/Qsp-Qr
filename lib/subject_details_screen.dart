import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';

class SubjectDetailsScreen extends StatefulWidget {
  final Map<String, dynamic> batchData;

  const SubjectDetailsScreen({super.key, required this.batchData});

  @override
  State<SubjectDetailsScreen> createState() => _SubjectDetailsScreenState();
}

class _SubjectDetailsScreenState extends State<SubjectDetailsScreen> {
  final Map<DateTime, String> _events = {};

  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;

  late final int total;
  late final int present;
  late final int absent;

  @override
  void initState() {
    super.initState();

    total = widget.batchData['regular_taken'] ?? 0;
    present = widget.batchData['regular_attended'] ?? 0;
    absent = total - present;

    _loadAttendanceEvents();
  }

  void _loadAttendanceEvents() {
    final List attendances = widget.batchData['attendances'] ?? [];

    for (final a in attendances) {
      final status = a['status'];
      if (status != 2 && status != 3) continue;

      final date = DateTime.parse(a['date']);
      final key = DateTime.utc(date.year, date.month, date.day);

      _events[key] = status == 3 ? 'present' : 'absent';
    }
  }

  @override
  Widget build(BuildContext context) {
    final subject = widget.batchData['subject']?['displayname'] ?? 'N/A';

    final double presentPct = total > 0 ? (present / total) * 100 : 0;
    final double absentPct = total > 0 ? (absent / total) * 100 : 0;

    return Scaffold(
      appBar: AppBar(title: Text(subject)),
      body: SingleChildScrollView(
        child: Column(
          children: [
            TableCalendar(
              firstDay: DateTime.utc(2020, 1, 1),
              lastDay: DateTime.utc(2030, 12, 31),
              focusedDay: _focusedDay,
              selectedDayPredicate: (d) => isSameDay(d, _selectedDay),
              onDaySelected: (d, f) {
                setState(() {
                  _selectedDay = d;
                  _focusedDay = f;
                });
              },
              eventLoader: (day) {
                final key = DateTime.utc(day.year, day.month, day.day);
                return _events.containsKey(key) ? [_events[key]] : [];
              },
              calendarBuilders: CalendarBuilders(
                markerBuilder: (_, date, events) {
                  if (events.isEmpty) return null;
                  final status = events.first;
                  return Positioned(
                    bottom: 1,
                    child: Container(
                      width: 7,
                      height: 7,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: status == 'present' ? Colors.green : Colors.red,
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Total Classes: $total',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _circle('Present', presentPct, present, Colors.green),
                _circle('Absent', absentPct, absent, Colors.red),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _circle(String label, double pct, int count, Color color) {
    return Column(
      children: [
        SizedBox(
          width: 80,
          height: 80,
          child: Stack(
            alignment: Alignment.center,
            children: [
              CircularProgressIndicator(
                value: pct / 100,
                strokeWidth: 8,
                backgroundColor: Colors.grey[300],
                valueColor: AlwaysStoppedAnimation<Color>(color),
              ),
              Text('${pct.toStringAsFixed(0)}%'),
            ],
          ),
        ),
        const SizedBox(height: 6),
        Text('$label: $count'),
      ],
    );
  }
}
