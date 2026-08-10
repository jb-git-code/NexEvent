import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:nexevent/providers/events_provider.dart';
import 'package:nexevent/providers/user_provider.dart';
import 'package:nexevent/services/firestore_service.dart';
import 'package:nexevent/ui/utils/app_colors.dart';
import 'package:nexevent/widgets/post_card.dart';

class EventsPage extends ConsumerStatefulWidget {
  const EventsPage({super.key});

  @override
  ConsumerState<EventsPage> createState() => _EventsPageState();
}

class _EventsPageState extends ConsumerState<EventsPage> {
  static const _text = Color(0xFF14151A);
  static const _shade500 = Color(0xFF6B9071);
  static const _bg = Colors.white;
  static const _muted = _shade500;

  String _query = '';

  @override
  Widget build(BuildContext context) {
    ref.watch(currentUserProvider);

    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: Row(
          children: [
            Row(
              children: [
                Text(
                  'College ',
                  style: GoogleFonts.storyScript(
                    fontSize: 24,

                    fontWeight: FontWeight.bold,

                    color: Colors.black,
                  ),
                ),
                Text(
                  'Feed',
                  style: GoogleFonts.storyScript(
                    fontSize: 24,

                    fontWeight: FontWeight.bold,

                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
            Spacer(),
            ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: Image.asset(
                'assets/images/app_logo2.png',
                width: 40,
                height: 40,
                errorBuilder: (context, error, stackTrace) => Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: const Color(0xFFECECEC),
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: const Icon(
                    Icons.school,
                    color: Color(0xFF1F3A5F),
                    size: 40,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            // _searchBar(),
            // const SizedBox(height: 16),
            Expanded(
              child: StreamBuilder(
                stream: FirestoreService().getEvents("events"),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const Center(
                      child: CircularProgressIndicator(strokeWidth: 2.4),
                    );
                  }

                  final docs = snapshot.data!.docs.where((d) {
                    if (_query.isEmpty) return true;
                    final map = d.data() as Map<String, dynamic>;
                    final name = (map['name'] ?? '').toString().toLowerCase();
                    return name.contains(_query.toLowerCase());
                  }).toList();

                  if (docs.isEmpty) {
                    return const Center(
                      child: Text(
                        'No events found',
                        style: TextStyle(
                          color: _muted,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    );
                  }

                  final events = ref.watch(eventsProvider);

                  return events.when(
                    data: (allEvents) {
                      return ListView.builder(
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
                        physics: const BouncingScrollPhysics(),
                        itemCount: allEvents.length,

                        itemBuilder: (context, i) {
                          final event = allEvents[i];
                          final status = FirestoreService().getStatus(event);
                          return PostCard(
                            context: context,
                            docId: event.eventId,
                            status: status,
                            data: event.toMap(),
                          );
                        },
                      );
                    },

                    loading: () =>
                        const Center(child: CircularProgressIndicator()),

                    error: (error, stack) =>
                        Center(child: Text('Error: $error')),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Widget _searchBar() {
  //   return Padding(
  //     padding: const EdgeInsets.symmetric(horizontal: 20),
  //     child: Container(
  //       padding: const EdgeInsets.symmetric(horizontal: 16),
  //       decoration: BoxDecoration(
  //         color: Colors.white,
  //         borderRadius: BorderRadius.circular(28),
  //         border: Border.all(color: _text, width: 1.4),
  //       ),
  //       child: Row(
  //         children: [
  //           const Icon(Icons.search_rounded, color: _text, size: 20),
  //           const SizedBox(width: 10),
  //           Expanded(
  //             child: TextField(
  //               onChanged: (v) => setState(() => _query = v),
  //               decoration: const InputDecoration(
  //                 border: InputBorder.none,
  //                 hintText: 'Search events...',
  //                 hintStyle: TextStyle(color: AppColors.muted, fontSize: 14),
  //                 isDense: true,
  //                 contentPadding: EdgeInsets.symmetric(vertical: 14),
  //               ),
  //               style: const TextStyle(fontSize: 14, color: _text),
  //             ),
  //           ),
  //         ],
  //       ),
  //     ),
  //   );
  // }
}
