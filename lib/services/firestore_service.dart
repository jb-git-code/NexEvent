import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:nexevent/models/event_model.dart';
import 'package:nexevent/models/registration_model.dart';

class FirestoreService {
  final FirebaseFirestore firestore = FirebaseFirestore.instance;

  Stream<QuerySnapshot> getEvents(String eve) {
    return firestore.collection(eve).snapshots();
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> getAllEvents() {
    return firestore
        .collection('events')
        .orderBy("eventDate", descending: true)
        .snapshots();
  }

  Future<void> createEvent(EventModel event) async {
    await FirebaseFirestore.instance
        .collection("events")
        .doc(event.eventId)
        .set(event.toMap());
  }

  Future<void> deleteEvent(String eventId) async {
    await FirebaseFirestore.instance.collection('events').doc(eventId).delete();
  }

  Future<void> deleteAnnouncemnt(String eventId) async {
    await FirebaseFirestore.instance
        .collection('announcements')
        .doc(eventId)
        .delete();
  }

  Future<void> updateEvent(EventModel event, String did) async {
    await FirebaseFirestore.instance
        .collection('events')
        .doc(did)
        .update(event.toMap());
  }

  Future<void> registerEvent(RegistrationModel registration) async {
    await FirebaseFirestore.instance
        .collection("registrations")
        .doc(registration.registrationId)
        .set(registration.toMap());

    await FirebaseFirestore.instance
        .collection('events')
        .doc(registration.eventId)
        .update({"regisCount": FieldValue.increment(1)});
  }

  Future<void> cancelRegistration(String registrationId, String eventId) async {
    await FirebaseFirestore.instance
        .collection("registrations")
        .doc(registrationId)
        .delete();

    await FirebaseFirestore.instance.collection('events').doc(eventId).update({
      "regisCount": FieldValue.increment(-1),
    });
  }

  Stream<QuerySnapshot> getUserRegistrations() {
    return FirebaseFirestore.instance
        .collection("registrations")
        .where("userId", isEqualTo: FirebaseAuth.instance.currentUser!.uid)
        .snapshots();
  }

  Future<void> saveEvent(String usedId, String eventId) async {
    await FirebaseFirestore.instance
        .collection('saved_events')
        .doc(eventId)
        .set({"usedId": usedId, "eventId": eventId});
  }

  Future<void> likeAnnouncement(String announcementId, String uid) async {
    await FirebaseFirestore.instance
        .collection("announcements")
        .doc(announcementId)
        .collection("likes")
        .doc(uid)
        .set({"likedAt": Timestamp.now()});
  }

  Future<void> unlikeAnnouncement(String announcementId, String uid) async {
    await FirebaseFirestore.instance
        .collection("announcements")
        .doc(announcementId)
        .collection("likes")
        .doc(uid)
        .delete();
  }

  String getStatus(EventModel event) {
    final now = DateTime.now();

    if (event.isCancelled) {
      return "Cancelled";
    }

    if (now.isBefore(event.eventDate)) {
      return "Upcoming";
    }

    if (now.isAfter(event.endDate)) {
      return "Completed";
    }

    return "Live";
  }

  Future<void> likePost(String postId, String uid) async {
    final postRef = FirebaseFirestore.instance.collection("posts").doc(postId);

    await postRef.collection("likes").doc(uid).set({
      "likedAt": Timestamp.now(),
    });
    await postRef.update({"likeCount": FieldValue.increment(1)});
  }

  Future<void> unlikePost(String postId, String uid) async {
    final postRef = FirebaseFirestore.instance.collection("posts").doc(postId);

    await postRef.collection("likes").doc(uid).delete();
    await postRef.update({"likeCount": FieldValue.increment(-1)});
  }
}
