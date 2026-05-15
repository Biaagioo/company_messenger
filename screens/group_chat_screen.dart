import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'chat_screen.dart';

class CreateGroupScreen extends StatefulWidget {
  const CreateGroupScreen({super.key});

  @override
  State<CreateGroupScreen> createState() => _CreateGroupScreenState();
}

class _CreateGroupScreenState extends State<CreateGroupScreen> {
  final currentUser = FirebaseAuth.instance.currentUser!;
  final Set<String> selectedUsers = {};
  String search = "";

  Future<void> createGroup() async {
    if (selectedUsers.isEmpty) return;

    final participants = [currentUser.uid, ...selectedUsers];

    final chatDoc = await FirebaseFirestore.instance.collection('chats').add({
      'participants': participants,
      'isGroup': true,
      'groupName': "Group Chat",
      'lastMessage': '',
      'lastMessageTime': FieldValue.serverTimestamp(),
    });

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => ChatScreen(
          receiverId: chatDoc.id,
          receiverName: "Group Chat",
          isGroup: true,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: const Color(0xFF1C1C1E),

        // 👈 CANCEL BUTTON MOVED HERE (LEFT SIDE)
        leadingWidth: 90,
        leading: Center(
          child: TextButton(
            onPressed: () {
              Navigator.pop(context);
            },
            child: const Text(
              "Cancel",
              maxLines: 1,
              softWrap: false,
              overflow: TextOverflow.visible,
              style: TextStyle(color: Colors.blue, fontSize: 16),
            ),
          ),
        ),
        title: const Text("New Group"),

        actions: [
          TextButton(
            onPressed: createGroup,
            child: const Text(
              "Create",
              style: TextStyle(color: Colors.blue),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // 🔍 SEARCH
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              onChanged: (value) {
                setState(() => search = value.toLowerCase());
              },
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                hintText: "Search users...",
                hintStyle: TextStyle(color: Colors.grey),
                border: InputBorder.none,
              ),
            ),
          ),

          // 👥 USER LIST
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream:
                  FirebaseFirestore.instance.collection('users').snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                }

                final users = snapshot.data!.docs
                    .where((u) => u.id != currentUser.uid)
                    .toList();

                final filtered = users.where((u) {
                  final data = u.data() as Map<String, dynamic>;
                  final name = (data['displayName'] ?? data['name'] ?? '')
                      .toString()
                      .toLowerCase();

                  return name.contains(search);
                }).toList();

                return ListView.builder(
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    final user = filtered[index];
                    final data = user.data() as Map<String, dynamic>;

                    final name =
                        (data['displayName'] ?? data['name'] ?? '').toString();

                    final safeName = name.isNotEmpty ? name : "User";

                    final isSelected = selectedUsers.contains(user.id);

                    return ListTile(
                      leading: CircleAvatar(
                        backgroundColor: Colors.grey[800],
                        child: Text(
                          safeName.isNotEmpty ? safeName[0].toUpperCase() : '?',
                          style: const TextStyle(
                            color: Colors.white,
                          ),
                        ),
                      ),
                      title: Text(
                        safeName,
                        style: const TextStyle(
                          color: Colors.white,
                        ),
                      ),
                      trailing: Icon(
                        isSelected
                            ? Icons.check_circle
                            : Icons.radio_button_unchecked,
                        color: isSelected ? Colors.blue : Colors.grey,
                      ),
                      onTap: () {
                        setState(() {
                          if (isSelected) {
                            selectedUsers.remove(user.id);
                          } else {
                            selectedUsers.add(user.id);
                          }
                        });
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
