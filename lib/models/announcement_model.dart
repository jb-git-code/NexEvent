import 'package:cloud_firestore/cloud_firestore.dart';

class AnnouncementModel {
  final String id;
  final String channelId;
  final String title;
  final String content;
  final String author;
  final bool isPinned;
  final DateTime? createdAt;

  const AnnouncementModel({
    required this.id,
    required this.channelId,
    required this.title,
    required this.content,
    required this.author,
    required this.isPinned,
    this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      "id": id,
      "title": title,
      "content": content,
      "author": author,
      "createdAt": createdAt,
      "isPinned": isPinned,
      "channelId": channelId,
    };
  }

  factory AnnouncementModel.fromMap(Map<String, dynamic> map) {
    return AnnouncementModel(
      id: map["id"],
      title: map["title"],
      content: map["content"],
      author: map["author"],
      createdAt: map["createdAt"].toDate(),
      isPinned: map["isPinned"] ?? false,
      channelId: map["channelId"] ?? 'announcements',
    );
  }

  factory AnnouncementModel.fromDoc(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? {};
    return AnnouncementModel(
      id: data['id'] as String? ?? doc.id,
      channelId: data['channelId'] as String? ?? '',
      title: data['title'] as String? ?? '',
      content: data['content'] as String? ?? '',
      author: data['author'] as String? ?? '',
      isPinned: data['isPinned'] as bool? ?? false,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
    );
  }
}
