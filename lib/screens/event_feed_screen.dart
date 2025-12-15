import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'event_detail_screen.dart';

class EventFeedScreen extends StatelessWidget {
  const EventFeedScreen({super.key});

  String _formatDateTime(DateTime dt) {
    return '${dt.day.toString().padLeft(2, '0')}/'
        '${dt.month.toString().padLeft(2, '0')}/'
        '${dt.year}  '
        '${dt.hour.toString().padLeft(2, '0')}:'
        '${dt.minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final eventsRef = FirebaseFirestore.instance.collection('events');

    return StreamBuilder<QuerySnapshot>(
      stream: eventsRef.orderBy('dateTime').snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Center(child: Text('Error loading events'));
        }
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final docs = snapshot.data!.docs;
        if (docs.isEmpty) {
          return const Center(child: Text('No events yet.'));
        }

        return ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: docs.length,
          itemBuilder: (context, index) {
            final doc = docs[index];
            final data = doc.data() as Map<String, dynamic>;

            final title = data['title'] ?? 'Untitled Event';
            final clubName = data['clubName'] ?? 'Unknown Club';
            final description = data['description'] ?? '';
            final location = data['location'] ?? '';
            final timestamp = data['dateTime'] as Timestamp?;
            final dateTime = timestamp?.toDate() ?? DateTime.now();

            return Card(
              margin: const EdgeInsets.symmetric(vertical: 8),
              child: ListTile(
                leading: const Icon(Icons.event),
                title: Text(title),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(clubName),
                    const SizedBox(height: 4),
                    Text(_formatDateTime(dateTime)),
                  ],
                ),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder:
                          (_) => EventDetailScreen(
                            title: title,
                            clubName: clubName,
                            description: description,
                            location: location,
                            dateTime: dateTime,
                          ),
                    ),
                  );
                },
              ),
            );
          },
        );
      },
    );
  }
}
