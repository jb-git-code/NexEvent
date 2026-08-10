import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nexevent/models/event_model.dart';
import 'package:nexevent/services/firestore_service.dart';

final eventsProvider = StreamProvider<List<EventModel>>((ref) {
  final snapshots = FirestoreService().getAllEvents();
  return snapshots.map((snaphot) {
    return snaphot.docs.map((doc) => EventModel.fromDoc(doc)).toList();
  });
});

