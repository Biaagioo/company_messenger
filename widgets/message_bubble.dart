import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../models/message_model.dart';

class MessageBubble extends StatelessWidget {
  final String message;
  final bool isMe;
  final MessageType type;
  final String? attachmentUrl;
  final String? fileName;

  const MessageBubble({
    super.key,
    required this.message,
    required this.isMe,
    required this.type,
    this.attachmentUrl,
    this.fileName,
  });

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 5, horizontal: 10),
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 15),
        decoration: BoxDecoration(
          color: isMe ? Colors.indigo : Colors.grey[300],
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(12),
            topRight: const Radius.circular(12),
            bottomLeft: isMe ? const Radius.circular(12) : Radius.zero,
            bottomRight: isMe ? Radius.zero : const Radius.circular(12),
          ),
        ),
        child: _buildContent(),
      ),
    );
  }

  Widget _buildContent() {
    if (type == MessageType.image && attachmentUrl != null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CachedNetworkImage(
            imageUrl: attachmentUrl!,
            placeholder: (context, url) => const CircularProgressIndicator(),
            errorWidget: (context, url, error) => const Icon(Icons.error),
            width: 200,
          ),
          if (message != '[Image]') Text(message, style: TextStyle(color: isMe ? Colors.white : Colors.black)),
        ],
      );
    } else if (type == MessageType.file && attachmentUrl != null) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.insert_drive_file, color: isMe ? Colors.white : Colors.black),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              fileName ?? 'File',
              style: TextStyle(color: isMe ? Colors.white : Colors.black),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      );
    } else {
      return Text(
        message,
        style: TextStyle(
          color: isMe ? Colors.white : Colors.black,
        ),
      );
    }
  }
}
