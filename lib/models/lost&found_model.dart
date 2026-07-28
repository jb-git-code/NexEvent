import 'package:cloud_firestore/cloud_firestore.dart';

class LostFoundItem {
  final String id;
  final String type;
  final String title;
  final String description;
  final String category;
  final String? imageUrl;
  final String location;
  final String status;
  final String reporterId;
  final String reporterName;
  final String? contactInfo;
  final DateTime? createdAt;

  const LostFoundItem({
    required this.id,
    required this.type,
    required this.title,
    required this.description,
    required this.category,
    required this.location,
    required this.status,
    required this.reporterId,
    required this.reporterName,
    this.imageUrl,
    this.contactInfo,
    this.createdAt,
  });

  factory LostFoundItem.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    return LostFoundItem(
      id: doc.id,
      type: data['type'] as String? ?? 'lost',
      title: data['title'] as String? ?? '',
      description: data['description'] as String? ?? '',
      category: data['category'] as String? ?? 'other',
      imageUrl: data['imageUrl'] as String?,
      location: data['location'] as String? ?? '',
      status: data['status'] as String? ?? 'open',
      reporterId: data['reporterId'] as String? ?? '',
      reporterName: data['reporterName'] as String? ?? 'Unknown',
      contactInfo: data['contactInfo'] as String?,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() => {
    'type': type,
    'title': title,
    'description': description,
    'category': category,
    'imageUrl': imageUrl,
    'location': location,
    'status': status,
    'reporterId': reporterId,
    'reporterName': reporterName,
    'contactInfo': contactInfo,
    'createdAt': FieldValue.serverTimestamp(),
  };
}
