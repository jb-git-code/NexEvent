import 'package:animations/animations.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:nexevent/screens/home/event_detail_page.dart';
import 'package:nexevent/ui/utils/app_colors.dart';

class PostCard extends StatelessWidget {
  PostCard({
    super.key,
    required this.context,
    required this.data,
    required this.docId,
    required this.status,
  });

  final BuildContext context;
  final String docId;
  final Map<String, dynamic> data;
  final String status;

  static const _text = Color(0xFF14151A);
  static const _shade900 = Color(0xFF0F2A1D); // darkest
  static const _shade500 = Color(0xFF6B9071);
  static const _primary = _shade900;
  static const _muted = _shade500;

  get eventName => data['name'] ?? 'Untitled Event';
  get venue => data['venue'] ?? 'TBD';
  get imageUrl => data['imageUrl'] ?? '';
  bool get isCancelled => data['isCancelled'] == true;

  // Community/club info — adjust these field names to match your schema.
  get communityName => data['organizerName'] ?? data['clubName'] ?? 'Community';
  get communityLogo => data['organizerLogo'] ?? data['clubLogo'] ?? '';

  String get dateLabel => _formatDate(data['eventDate']);
  String get displayStatus => isCancelled ? 'Cancelled' : status;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: OpenContainer(
        transitionType: ContainerTransitionType.fadeThrough,
        transitionDuration: const Duration(milliseconds: 400),

        closedElevation: 0,
        openElevation: 0,

        closedColor: Colors.transparent,
        openColor: Colors.white,

        openBuilder: (context, _) => EventDetailPage(
          name: eventName,
          eventId: data['eventId'] ?? '',
          venue: venue,
          description: data['description'] ?? '',
          did: docId,
          imageUrl: imageUrl,
          status: status,
          isCancelled: isCancelled,
          eventDateText: dateLabel,
          endDateText: '',
          regisCount: data["regisCount"],
        ),

        closedBuilder: (context, openContainer) {
          return GestureDetector(
            onTap: openContainer,
            child: Container(
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.06),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AspectRatio(
                    aspectRatio: 1,
                    child: imageUrl.isNotEmpty
                        ? CachedNetworkImage(
                            imageUrl: imageUrl,
                            fit: BoxFit.cover,
                          )
                        : Container(color: _text),
                  ),

                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    color: AppColors.primary,
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 12,
                          backgroundColor: Colors.white,
                          backgroundImage: communityLogo.isNotEmpty
                              ? CachedNetworkImageProvider(communityLogo)
                              : null,
                          child: communityLogo.isEmpty
                              ? const Icon(
                                  Icons.groups_rounded,
                                  size: 14,
                                  color: _primary,
                                )
                              : null,
                        ),
                        const SizedBox(width: 10),
                        Text(
                          communityName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                          ),
                        ),
                        Spacer(),
                        Icon(Icons.people, color: Colors.white, size: 24),
                        const SizedBox(width: 4),
                        Text(
                          data["regisCount"].toString(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // ── Meta: date/status + title ─────────────────
                  Padding(
                    padding: const EdgeInsets.fromLTRB(14, 12, 14, 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '$dateLabel | $displayStatus',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: isCancelled ? Colors.red : _muted,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          eventName,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: _text,
                            height: 1.25,
                          ),
                        ),
                        const SizedBox(height: 4),
                        // row can be removed here
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                data['description'] ?? '',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: _muted,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  String _formatDate(dynamic ts) {
    DateTime? dt;
    if (ts is Timestamp) {
      dt = ts.toDate();
    } else if (ts is DateTime) {
      dt = ts;
    }
    if (dt == null) return 'Date TBA';
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final hour12 = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final period = dt.hour >= 12 ? 'PM' : 'AM';
    final minute = dt.minute.toString().padLeft(2, '0');
    return '${months[dt.month - 1]} ${dt.day}, $hour12:$minute $period';
  }
}
