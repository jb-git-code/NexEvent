import 'package:cloud_firestore/cloud_firestore.dart';

class ChannelModel {
  final String channelId;
  final String name;
  final String description;
  final String icon; 
  final bool isMandatory;
  final int memberCount;
  final String type;
  final String board; 
  final DateTime? createdAt;
  final String? bannerUrl; 
  final String? logoUrl; 

  const ChannelModel({
    required this.channelId,
    required this.name,
    required this.description,
    required this.icon,
    required this.isMandatory,
    required this.memberCount,
    required this.type,
    required this.board,
    this.createdAt,
    this.bannerUrl,
    this.logoUrl,
  });

  factory ChannelModel.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    return ChannelModel(
      channelId: data['channelId'] as String? ?? doc.id,
      name: data['name'] as String? ?? doc.id,
      description: data['description'] as String? ?? '',
      icon: data['icon'] as String? ?? 'groups',
      isMandatory: data['isMandatory'] as bool? ?? false,
      memberCount: data['memberCount'] as int? ?? 0,
      type: data['type'] as String? ?? 'community',
      board: data['board'] as String? ?? 'other',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
      bannerUrl: data['bannerUrl'] as String?,
      logoUrl: data['logoUrl'] as String?,
    );
  }

  String get category => board.isEmpty
      ? 'Other'
      : '${board[0].toUpperCase()}${board.substring(1)}';
}