import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ClubDetailScreen extends StatelessWidget {
  final String clubId;

  const ClubDetailScreen({super.key, required this.clubId});

  Future<void> _joinClub(BuildContext context) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final userRef = FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid);

    await userRef.set({
      'email': user.email,
      'joinedClubIds': FieldValue.arrayUnion([clubId]),
    }, SetOptions(merge: true));

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('You joined this club!')));
  }

  @override
  Widget build(BuildContext context) {
    final clubRef = FirebaseFirestore.instance.collection('clubs').doc(clubId);

    return Scaffold(
      appBar: AppBar(title: const Text('Club Details')),
      body: FutureBuilder<DocumentSnapshot>(
        future: clubRef.get(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('Error loading club'));
          }
          if (!snapshot.hasData || !snapshot.data!.exists) {
            return const Center(child: CircularProgressIndicator());
          }

          final data = snapshot.data!.data() as Map<String, dynamic>;
          final name = data['name'] ?? 'Club';
          final mission = data['mission'] ?? '';
          final description = data['description'] ?? '';
          final socialLink = data['socialLink'] ?? '';

          final rawOfficers = data['officers'];
          List<Map<String, dynamic>> officers = [];
          if (rawOfficers is List) {
            officers = rawOfficers.cast<Map<String, dynamic>>();
          } else if (rawOfficers is Map) {
            officers = [Map<String, dynamic>.from(rawOfficers)];
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Mission',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                ),
                Text(mission),
                const SizedBox(height: 16),
                const Text(
                  'Description',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                ),
                Text(description),
                const SizedBox(height: 16),
                const Text(
                  'Officers',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                ...officers.map(
                  (officer) => ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.person),
                    title: Text(officer['name'] ?? ''),
                    subtitle: Text(officer['position'] ?? ''),
                  ),
                ),
                const SizedBox(height: 16),
                if (socialLink.isNotEmpty) ...[
                  const Text(
                    'Social Link',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                  ),
                  Text(
                    socialLink,
                    style: const TextStyle(
                      color: Colors.blue,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () => _joinClub(context),
                    icon: const Icon(Icons.group_add),
                    label: const Text('Join Club'),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
