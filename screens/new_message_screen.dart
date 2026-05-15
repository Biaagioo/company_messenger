import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'chat_screen.dart';
import 'group_chat_screen.dart';

class NewMessageScreen extends StatefulWidget {
  const NewMessageScreen({super.key});

  @override
  State<NewMessageScreen> createState() => _NewMessageScreenState();
}

class _NewMessageScreenState extends State<NewMessageScreen> {
  String search = "";

  @override
  Widget build(BuildContext context) {
    final currentUser = FirebaseAuth.instance.currentUser!;

    return Scaffold(
      backgroundColor: Colors.black,

      // ================= APP BAR (Messenger style) =================
      appBar: AppBar(
        backgroundColor: const Color(0xFF1C1C1E),
        elevation: 0,
        leading: Padding(
          padding: const EdgeInsets.only(left: 8),
          child: TextButton(
            style: TextButton.styleFrom(
              padding: EdgeInsets.zero,
              minimumSize: Size.zero, // 🔥 removes default button size
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            onPressed: () => Navigator.pop(context),
            child: const Text(
              "Cancel",
              style: TextStyle(color: Colors.blue, fontSize: 16),
            ),
          ),
        ),
        leadingWidth: 80, // 🔥 important: gives space so it's not cut
        centerTitle: true,
        title: const Text(
          "New message",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        ),
      ),

      // ================= BODY =================
      body: Column(
        children: [
          // ================= TO FIELD =================
          Container(
            color: const Color(0xFF1C1C1E),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              children: [
                const Text(
                  "To:",
                  style: TextStyle(color: Colors.grey, fontSize: 16),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    onChanged: (value) {
                      setState(() {
                        search = value.toLowerCase();
                      });
                    },
                    style: const TextStyle(color: Colors.white),
                    decoration: const InputDecoration(
                      border: InputBorder.none,
                      hintText: "Search",
                      hintStyle: TextStyle(color: Colors.grey),
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 10),

          // ================= QUICK ACTIONS =================

          _ActionTile(
            icon: Icons.group,
            title: "Group chat",
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const CreateGroupScreen(),
                ),
              );
            },
          ),
          const SizedBox(height: 10),

          // ================= SUGGESTED =================
          const Padding(
            padding: EdgeInsets.only(left: 12, bottom: 8),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                "Suggested",
                style: TextStyle(color: Colors.grey),
              ),
            ),
          ),

          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('users')
                  .limit(50)
                  .snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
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

                if (search.isNotEmpty && filtered.isEmpty) {
                  return const Center(
                    child: Text(
                      "No users found",
                      style: TextStyle(color: Colors.grey),
                    ),
                  );
                }

                return ListView.builder(
                  itemCount: search.isEmpty ? users.length : filtered.length,
                  itemBuilder: (context, index) {
                    final user =
                        (search.isEmpty ? users[index] : filtered[index]);

                    final data = user.data() as Map<String, dynamic>;
                    final name = data['displayName'] ?? data['name'] ?? 'User';

                    return ListTile(
                      leading: CircleAvatar(
                        backgroundColor: Colors.grey[800],
                        child: Text(
                          name.isNotEmpty ? name[0].toUpperCase() : '?',
                          style: const TextStyle(color: Colors.white),
                        ),
                      ),
                      title: Text(
                        name,
                        style: const TextStyle(color: Colors.white),
                      ),
                      onTap: () {
                        Navigator.pop(context);

                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ChatScreen(
                              receiverId: user.id,
                              receiverName: name,
                            ),
                          ),
                        );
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

// ================= ACTION TILE =================
class _ActionTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;

  const _ActionTile({
    required this.icon,
    required this.title,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: const Color(0xFF2C2C2E),
        child: Icon(icon, color: Colors.white),
      ),
      title: Text(title, style: const TextStyle(color: Colors.white)),
      trailing:
          const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey),
      onTap: onTap,
    );
  }
}
