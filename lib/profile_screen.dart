
import 'package:flutter/material.dart';

class ProfileScreen extends StatelessWidget {
  final Map<String, dynamic> studentData;

  const ProfileScreen({super.key, required this.studentData});

  @override
  Widget build(BuildContext context) {
    // Extracting student details from the studentData map
    final String name = studentData['name'] ?? 'N/A';
    final String email = studentData['email'] ?? 'N/A';
    final String phone = studentData['phone'] ?? 'N/A';
    final String studentId = studentData['id']?.toString() ?? 'N/A';
    final String imageUrl = studentData['image'] ?? '';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Student Profile'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Center(
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 50,
                    backgroundImage:
                        imageUrl.isNotEmpty ? NetworkImage(imageUrl) : null,
                    child: imageUrl.isEmpty
                        ? const Icon(Icons.person, size: 50)
                        : null,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    name,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  _buildProfileDetail(
                    context,
                    icon: Icons.badge,
                    title: 'Student ID',
                    value: studentId,
                  ),
                  const Divider(height: 0),
                  _buildProfileDetail(
                    context,
                    icon: Icons.email,
                    title: 'Email',
                    value: email,
                  ),
                  const Divider(height: 0),
                  _buildProfileDetail(
                    context,
                    icon: Icons.phone,
                    title: 'Phone',
                    value: phone,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileDetail(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String value,
  }) {
    return ListTile(
      leading: Icon(icon, color: Theme.of(context).colorScheme.primary),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
      subtitle: Text(
        value,
        style: Theme.of(context).textTheme.bodyLarge,
      ),
    );
  }
}

