import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../Resources/AppColors.dart';
import '../../Utils/routes/AppRoutes.dart';

class RiderChatList extends StatelessWidget {
  const RiderChatList({super.key});

  @override
  Widget build(BuildContext context) {
    final currentUserId = FirebaseAuth.instance.currentUser!.uid;

    return Scaffold(
      backgroundColor: MyColors.background,
      appBar: AppBar(
        title: const Text("Customer Chats"),
        backgroundColor: MyColors.primary,
        foregroundColor: Colors.white,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('chatRooms')
            .where('participants', arrayContains: currentUserId)
            .orderBy('lastMessageTime', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text("No active chats"));
          }

          final chatRooms = snapshot.data!.docs;

          return ListView.builder(
            itemCount: chatRooms.length,
            itemBuilder: (context, index) {
              final room = chatRooms[index].data() as Map<String, dynamic>;
              final participants = List<String>.from(room['participants']);
              final otherUserId = participants.firstWhere((id) => id != currentUserId);

              return FutureBuilder<DocumentSnapshot>(
                future: FirebaseFirestore.instance.collection('users').doc(otherUserId).get(),
                builder: (context, userSnapshot) {
                  if (!userSnapshot.hasData) return const SizedBox();
                  final userData = userSnapshot.data!.data() as Map<String, dynamic>?;
                  final userName = userData?['name'] ?? "Customer";

                  return ListTile(
                    leading: CircleAvatar(
                      backgroundColor: MyColors.primary.withOpacity(0.1),
                      child: Icon(Icons.person, color: MyColors.primary),
                    ),
                    title: Text(userName, style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text(room['lastMessage'] ?? "No messages", maxLines: 1, overflow: TextOverflow.ellipsis),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 14),
                    onTap: () {
                      Navigator.pushNamed(context, 'chatScreen', arguments: {
                        'otherUserId': otherUserId,
                        'otherUserName': userName,
                      });
                    },
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
