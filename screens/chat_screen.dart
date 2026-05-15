import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';

import 'package:zego_uikit_prebuilt_call/zego_uikit_prebuilt_call.dart';
import 'package:zego_uikit/zego_uikit.dart';

import '../services/chat_service.dart';
import '../models/message_model.dart';
import '../widgets/message_bubble.dart';
import '../services/storage_service.dart';

class ChatScreen extends StatefulWidget {
  final String receiverId;
  final String receiverName;
  final bool isGroup;

  const ChatScreen({
    super.key,
    required this.receiverId,
    required this.receiverName,
    this.isGroup = false,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ChatService _chatService = ChatService();
  final StorageService _storageService = StorageService();
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // ======================
  // 📤 SEND MESSAGE
  // ======================
  void sendMessage() async {
    if (_messageController.text.trim().isEmpty) return;

    await _chatService.sendMessage(
      widget.receiverId,
      _messageController.text.trim(),
      MessageType.text,
    );

    _messageController.clear();
  }

  // ======================
  // 🖼 IMAGE PICK
  // ======================
  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      final url = await _storageService.uploadFile(
        File(pickedFile.path),
        'chat_images',
      );

      if (url != null) {
        await _chatService.sendMessage(
          widget.receiverId,
          '[Image]',
          MessageType.image,
          attachmentUrl: url,
        );
      }
    }
  }

  // ======================
  // 📁 FILE PICK
  // ======================
  Future<void> _pickFile() async {
    final result = await FilePicker.platform.pickFiles();

    if (result != null) {
      final file = File(result.files.single.path!);

      final url = await _storageService.uploadFile(
        file,
        'chat_files',
      );

      if (url != null) {
        await _chatService.sendMessage(
          widget.receiverId,
          '[File] ${result.files.single.name}',
          MessageType.file,
          attachmentUrl: url,
          fileName: result.files.single.name,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = _auth.currentUser;

    if (currentUser == null) {
      return const Scaffold(
        body: Center(child: Text("User not logged in")),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FB),
      resizeToAvoidBottomInset: true,

      // ======================
      // 🔝 APP BAR
      // ======================
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        titleSpacing: 0,
        title: Row(
          children: [
            CircleAvatar(
              radius: 18,
              child: Text(widget.receiverName[0].toUpperCase()),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                widget.receiverName,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),

        // ✅ FIXED CALL BUTTONS (NO OVERFLOW)
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                FittedBox(
                  child: ZegoSendCallInvitationButton(
                    isVideoCall: false,
                    resourceID: "zego_uikit_call",
                    invitees: [
                      ZegoUIKitUser(
                        id: widget.receiverId,
                        name: widget.receiverName,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                FittedBox(
                  child: ZegoSendCallInvitationButton(
                    isVideoCall: true,
                    resourceID: "zego_uikit_call",
                    invitees: [
                      ZegoUIKitUser(
                        id: widget.receiverId,
                        name: widget.receiverName,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),

      // ======================
      // 📦 BODY
      // ======================
      body: Column(
        children: [
          // 💬 CHAT LIST
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: _chatService.getMessages(
                currentUser.uid,
                widget.receiverId,
              ),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                }

                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final docs = snapshot.data!.docs;

                if (docs.isEmpty) {
                  return const Center(child: Text("Start the conversation 👋"));
                }

                return ListView.builder(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 12,
                  ),
                  reverse: true,
                  itemCount: docs.length,
                  itemBuilder: (context, index) {
                    final data = docs[index].data() as Map<String, dynamic>;
                    final isMe = data['senderId'] == currentUser.uid;

                    int typeIndex = (data['type'] is int) ? data['type'] : 0;

                    if (typeIndex < 0 ||
                        typeIndex >= MessageType.values.length) {
                      typeIndex = 0;
                    }

                    final messageType = MessageType.values[typeIndex];

                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: MessageBubble(
                        message: data['text'] ?? '',
                        isMe: isMe,
                        type: messageType,
                        attachmentUrl: data['attachmentUrl'],
                        fileName: data['fileName'],
                      ),
                    );
                  },
                );
              },
            ),
          ),

          // ✍️ INPUT
          AnimatedPadding(
            duration: const Duration(milliseconds: 200),
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).viewInsets.bottom,
            ),
            child: _buildMessageInput(),
          ),
        ],
      ),
    );
  }

  // ======================
  // 🧾 INPUT UI
  // ======================
  Widget _buildMessageInput() {
    return SafeArea(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
            )
          ],
        ),
        child: Row(
          children: [
            IconButton(
              icon: const Icon(Icons.add_circle_outline),
              onPressed: () {
                showModalBottomSheet(
                  context: context,
                  shape: const RoundedRectangleBorder(
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(20),
                    ),
                  ),
                  builder: (context) => Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ListTile(
                          leading: const Icon(Icons.image),
                          title: const Text("Send Image"),
                          onTap: () {
                            Navigator.pop(context);
                            _pickImage();
                          },
                        ),
                        ListTile(
                          leading: const Icon(Icons.insert_drive_file),
                          title: const Text("Send File"),
                          onTap: () {
                            Navigator.pop(context);
                            _pickFile();
                          },
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF0F2F5),
                  borderRadius: BorderRadius.circular(25),
                ),
                child: TextField(
                  controller: _messageController,
                  decoration: const InputDecoration(
                    hintText: "Type a message...",
                    border: InputBorder.none,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 6),
            GestureDetector(
              onTap: sendMessage,
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: const BoxDecoration(
                  color: Colors.blue,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.send,
                  color: Colors.white,
                  size: 18,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
