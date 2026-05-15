import 'package:cloud_firestore/cloud_firestore.dart';

enum MessageType { text, image, file }

class MessageModel {
  final String messageId;
  final String senderId;
  final String receiverId;
  final String text;
  final MessageType type;
  final DateTime timestamp;
  final bool isRead;
  final String? attachmentUrl;
  final String? fileName;

  MessageModel({
    required this.messageId,
    required this.senderId,
    required this.receiverId,
    required this.text,
    required this.type,
    required this.timestamp,
    this.isRead = false,
    this.attachmentUrl,
    this.fileName,
  });

  Map<String, dynamic> toMap() {
    return {
      'messageId': messageId,
      'senderId': senderId,
      'receiverId': receiverId,
      'text': text,
      'type': type.index,
      'timestamp': timestamp.millisecondsSinceEpoch,
      'isRead': isRead,
      'attachmentUrl': attachmentUrl,
      'fileName': fileName,
    };
  }

  factory MessageModel.fromMap(Map<String, dynamic> map, String docId) {
    return MessageModel(
      messageId: docId,
      senderId: map['senderId'] ?? '',
      receiverId: map['receiverId'] ?? '',
      text: map['text'] ?? '',
      type: MessageType
          .values[(map['type'] ?? 0).clamp(0, MessageType.values.length - 1)],
      timestamp: map['timestamp'] != null
          ? (map['timestamp'] is Timestamp
              ? map['timestamp'].toDate()
              : DateTime.fromMillisecondsSinceEpoch(map['timestamp']))
          : DateTime.now(),
      attachmentUrl: map['attachmentUrl'],
      fileName: map['fileName'],
    );
  }
}
