import 'package:flutter/material.dart';
import 'package:myapp/profile_screen.dart';
import 'subject_details_screen.dart';

class AttendanceScreen extends StatelessWidget {
  final Map<String, dynamic> apiData;

  const AttendanceScreen({
    super.key,
    required this.apiData,
  });

  @override
  Widget build(BuildContext context) {
    final List batches = apiData['studentbatches'] ?? [];
    final Map<String, dynamic> studentData = apiData['student'] ?? {};

    return Scaffold(
      appBar: AppBar(
        title: const Text('Attendance'),
        actions: [
          IconButton(
            icon: const Icon(Icons.person_outline),
            tooltip: 'View Profile',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ProfileScreen(studentData: studentData),
                ),
              );
            },
          ),
        ],
      ),
      body: batches.isEmpty
          ? const Center(child: Text('No attendance data'))
          : ListView.builder(
              itemCount: batches.length,
              itemBuilder: (context, index) {
                final Map<String, dynamic> batch = batches[index];

                final String subject =
                    batch['subject']?['displayname'] ?? 'N/A';

                final int total = batch['regular_taken'] ?? 0;
                final int present = batch['regular_attended'] ?? 0;
                final int absent = total - present;

                final double percentage =
                    total > 0 ? (present / total) * 100 : 0;

                return Card(
                  margin: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 8),
                  child: ListTile(
                    leading: const Icon(Icons.class_),
                    title: Text(
                      subject,
                      style:
                          const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(
                      'Present: ${percentage.toStringAsFixed(1)}%',
                      style: TextStyle(
                        color: percentage >= 75
                            ? Colors.green
                            : percentage >= 50
                                ? Colors.orange
                                : Colors.red,
                      ),
                    ),
                    trailing: Text(
                      '$present / $total',
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => SubjectDetailsScreen(
                            batchData: batch,
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
    );
  }
}
