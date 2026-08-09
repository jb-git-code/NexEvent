import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nexevent/providers/user_provider.dart';
import 'package:nexevent/services/firestore_service.dart';
import 'package:nexevent/ui/utils/app_colors.dart'; // adjust import path to match your project

class AnnouncementDetailPage extends ConsumerStatefulWidget {
  const AnnouncementDetailPage({
    super.key,
    required this.announcementId,
    required this.title,
    required this.content,
  });

  final String announcementId;
  final String title;
  final String content;

  @override
  ConsumerState<AnnouncementDetailPage> createState() =>
      _AnnouncementDetailPageState();
}

class _AnnouncementDetailPageState
    extends ConsumerState<AnnouncementDetailPage> {
  final TextEditingController commentController = TextEditingController();

  bool isliked = false;

  Future<void> addComment() async {
    if (commentController.text.trim().isEmpty) {
      return;
    }
    final user = ref.read(currentUserProvider);
    final commentId = FirebaseFirestore.instance
        .collection("announcements")
        .doc(widget.announcementId)
        .collection("comments")
        .doc()
        .id;

    await FirebaseFirestore.instance
        .collection("announcements")
        .doc(widget.announcementId)
        .collection("comments")
        .doc(commentId)
        .set({
          "id": commentId,
          "userName": user!.name,
          "userId": user.uid,
          "comment": commentController.text.trim(),
          "branch": user.branch,
          "batch": user.batch,
          "createdAt": Timestamp.now(),
        });

    commentController.clear();
  }

  Future<void> isLiked() async {
    final currentUser = ref.read(currentUserProvider);

    final doc = await FirebaseFirestore.instance
        .collection("announcements")
        .doc(widget.announcementId)
        .collection("likes")
        .doc(currentUser!.uid)
        .get();

    if (doc.exists) {
      setState(() {
        isliked = true;
      });
    }
  }

  Future<void> toggleLike() async {
    final currentUser = ref.read(currentUserProvider);

    if (isliked) {
      await FirestoreService().unlikeAnnouncement(
        widget.announcementId,
        currentUser!.uid,
      );
    } else {
      await FirestoreService().likeAnnouncement(
        widget.announcementId,
        currentUser!.uid,
      );
    }

    setState(() {
      isliked = !isliked;
    });
  }

  @override
  void initState() {
    super.initState();
    isLiked();
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = ref.watch(currentUserProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: AppColors.background,
        elevation: 0,
        foregroundColor: AppColors.text,
        title: const Text(
          "Announcement",
          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 17),
        ),
      ),
      body: Container(
        color: Colors.white,
        child: Column(
          children: [
            // Announcement Card
            Container(
              margin: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.primaryTint,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border, width: 0.8),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.title,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: AppColors.text,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          widget.content,
                          style: TextStyle(
                            fontSize: 14,
                            height: 1.4,
                            color: AppColors.text.withOpacity(0.75),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Column(
                    children: [
                      IconButton(
                        onPressed: toggleLike,
                        visualDensity: VisualDensity.compact,
                        icon: Icon(
                          isliked ? Icons.favorite : Icons.favorite_border,
                          color: isliked
                              ? AppColors.accentDeep
                              : AppColors.primaryDark,
                          size: 22,
                        ),
                      ),
                      StreamBuilder(
                        stream: FirebaseFirestore.instance
                            .collection("announcements")
                            .doc(widget.announcementId)
                            .collection("likes")
                            .snapshots(),
                        builder: (context, snapshot) {
                          final count = snapshot.hasData
                              ? snapshot.data!.docs.length.toString()
                              : "0";
                          return Text(
                            count,
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.muted,
                              fontWeight: FontWeight.w500,
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),

            Divider(height: 1, thickness: 0.8, color: AppColors.border),

            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
              child: Row(
                children: [
                  Text(
                    "Comments",
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: AppColors.text,
                    ),
                  ),
                ],
              ),
            ),

            // Comments List
            Expanded(
              child: StreamBuilder(
                stream: FirebaseFirestore.instance
                    .collection("announcements")
                    .doc(widget.announcementId)
                    .collection("comments")
                    .orderBy("createdAt", descending: true)
                    .snapshots(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return Center(
                      child: CircularProgressIndicator(
                        color: AppColors.primary,
                        strokeWidth: 2,
                      ),
                    );
                  }

                  final docs = snapshot.data!.docs;

                  if (docs.isEmpty) {
                    return Center(
                      child: Text(
                        "No comments yet",
                        style: TextStyle(color: AppColors.muted, fontSize: 13),
                      ),
                    );
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 6, 16, 6),
                    itemCount: docs.length,
                    itemBuilder: (context, index) {
                      final data = docs[index].data();

                      return Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.fromLTRB(12, 10, 10, 10),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: AppColors.border,
                            width: 0.8,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                CircleAvatar(
                                  radius: 15,
                                  backgroundColor: AppColors.primary,
                                  child: Text(
                                    data["userName"][0].toUpperCase(),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        data["userName"],
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w600,
                                          fontSize: 13.5,
                                          color: AppColors.text,
                                        ),
                                      ),
                                      Text(
                                        "${data["branch"]} • ${data["batch"]}",
                                        style: TextStyle(
                                          color: AppColors.muted,
                                          fontSize: 11,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                if (data["userId"] == currentUser!.uid ||
                                    currentUser.role == "admin")
                                  InkWell(
                                    borderRadius: BorderRadius.circular(20),
                                    onTap: () {
                                      showDialog(
                                        context: context,
                                        builder: (_) => AlertDialog(
                                          backgroundColor: AppColors.background,
                                          title: const Text(
                                            "Delete Comment?",
                                            style: TextStyle(
                                              color: AppColors.text,
                                            ),
                                          ),
                                          content: Text(
                                            "Are you sure you want to permanently delete this comment?",
                                            style: TextStyle(
                                              color: AppColors.text.withOpacity(
                                                0.75,
                                              ),
                                            ),
                                          ),
                                          actions: [
                                            TextButton(
                                              onPressed: () =>
                                                  Navigator.pop(context),
                                              child: Text(
                                                "Cancel",
                                                style: TextStyle(
                                                  color: AppColors.muted,
                                                ),
                                              ),
                                            ),
                                            TextButton(
                                              onPressed: () async {
                                                await FirebaseFirestore.instance
                                                    .collection("announcements")
                                                    .doc(widget.announcementId)
                                                    .collection("comments")
                                                    .doc(data["id"])
                                                    .delete();
                                                if (context.mounted) {
                                                  Navigator.pop(context);
                                                }
                                              },
                                              child: const Text(
                                                "Delete",
                                                style: TextStyle(
                                                  color: Colors.redAccent,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      );
                                    },
                                    child: Padding(
                                      padding: const EdgeInsets.all(8.0),
                                      child: Icon(
                                        Icons.delete_outline_rounded,
                                        color: Colors.redAccent.withOpacity(
                                          0.85,
                                        ),
                                        size: 19,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              data["comment"],
                              style: TextStyle(
                                fontSize: 13.5,
                                height: 1.35,
                                color: AppColors.text.withOpacity(0.85),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  );
                },
              ),
            ),

            // Comment Box
            Container(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border(
                  top: BorderSide(color: AppColors.border, width: 0.8),
                ),
              ),
              child: SafeArea(
                top: false,
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: commentController,
                        style: const TextStyle(
                          fontSize: 14,
                          color: AppColors.text,
                        ),
                        decoration: InputDecoration(
                          hintText: "Write a comment...",
                          hintStyle: TextStyle(color: AppColors.muted),
                          filled: true,
                          fillColor: AppColors.card,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(24),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Material(
                      color: AppColors.primary,
                      shape: const CircleBorder(),
                      child: IconButton(
                        onPressed: addComment,
                        icon: const Icon(
                          Icons.send_rounded,
                          color: Colors.white,
                          size: 19,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
