import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nexevent/models/channel_model.dart';
import 'package:nexevent/ui/comm.dart';

final channelsProvider = FutureProvider<List<ChannelModel>>((ref) async {
  final snapshots = await FirebaseFirestore.instance
      .collection('channels')
      .get();

  return snapshots.docs.map((doc) => ChannelModel.fromDoc(doc)).toList();
});
