import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:nexevent/models/announcement_model.dart';
import 'package:nexevent/ui/channel_section.dart';

class CommunityRepository {
  final _db = FirebaseFirestore.instance;

  Stream<List<ChannelModel>> channelsStream() {
    return _db
        .collection('channels')
        .snapshots()
        .map((snap) => snap.docs.map(ChannelModel.fromDoc).toList());
  }

  Stream<List<ChannelModel>> channelsByBoardStream(String board) {
    return _db
        .collection('channels')
        .where('board', isEqualTo: board.toLowerCase())
        .snapshots()
        .map((snap) => snap.docs.map(ChannelModel.fromDoc).toList());
  }

  Stream<List<ChannelModel>> channelsByIdsStream(List<String> channelIds) {
    if (channelIds.isEmpty) return Stream.value([]);
    return _db
        .collection('channels')
        .where('channelId', whereIn: channelIds)
        .snapshots()
        .map((snap) => snap.docs.map(ChannelModel.fromDoc).toList());
  }

  Stream<DocumentSnapshot<Map<String, dynamic>>> userDocStream(String uid) {
    return _db.collection('users').doc(uid).snapshots();
  }

  Future<Map<String, AnnouncementModel>> latestAnnouncementsFor(
    List<String> channelIds,
  ) async {
    if (channelIds.isEmpty) return {};
    final snap = await _db
        .collection('announcements')
        .where('channelId', whereIn: channelIds)
        .orderBy('createdAt', descending: true)
        .get();

    final latestByChannel = <String, AnnouncementModel>{};
    for (final doc in snap.docs) {
      final a = AnnouncementModel.fromDoc(doc);
      latestByChannel.putIfAbsent(a.channelId, () => a);
    }
    return latestByChannel;
  }

  Future<int> todaysAnnouncementCount(List<String> channelIds) async {
    if (channelIds.isEmpty) return 0;
    final startOfDay = DateTime.now().let(
      (now) => DateTime(now.year, now.month, now.day),
    );
    final snap = await _db
        .collection('announcements')
        .where('channelId', whereIn: channelIds)
        .where(
          'createdAt',
          isGreaterThanOrEqualTo: Timestamp.fromDate(startOfDay),
        )
        .get();
    return snap.docs.length;
  }
  Future<Map<String, int>> todaysAnnouncementCountByChannel() async {
    final startOfDay = DateTime.now().let(
      (now) => DateTime(now.year, now.month, now.day),
    );
    final snap = await _db
        .collection('announcements')
        .where(
          'createdAt',
          isGreaterThanOrEqualTo: Timestamp.fromDate(startOfDay),
        )
        .get();
    final counts = <String, int>{};
    for (final doc in snap.docs) {
      final channelId = doc.data()['channelId'] as String? ?? '';
      if (channelId.isEmpty) continue;
      counts[channelId] = (counts[channelId] ?? 0) + 1;
    }
    return counts;
  }
}

extension _Let<T> on T {
  R let<R>(R Function(T) f) => f(this);
}