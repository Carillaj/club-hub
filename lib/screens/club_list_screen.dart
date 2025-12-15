import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'club_detail_screen.dart';

class ClubListScreen extends StatelessWidget {
  const ClubListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final clubsRef = FirebaseFirestore.instance.collection('clubs');

    return StreamBuilder<QuerySnapshot>(
      stream: clubsRef.orderBy('name').snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Center(child: Text('Error loading clubs'));
        }
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final docs = snapshot.data!.docs;
        if (docs.isEmpty) {
          return const Center(child: Text('No clubs yet.'));
        }

        return ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: docs.length,
          itemBuilder: (context, index) {
            final doc = docs[index];
            final data = doc.data() as Map<String, dynamic>;
            final clubId = doc.id;
            final name = data['name'] ?? 'Unnamed Club';
            final shortDesc = data['shortDescription'] ?? '';

            return Card(
              elevation: 2,
              margin: const EdgeInsets.symmetric(vertical: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  vertical: 8,
                  horizontal: 16,
                ),

                leading: const CircleAvatar(
                  backgroundColor: Color(0xFF334155),
                  child: Icon(Icons.groups, color: Colors.white),
                ),

                title: Text(
                  name,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),

                subtitle: Text(
                  shortDesc,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),

                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ClubDetailScreen(clubId: clubId),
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
