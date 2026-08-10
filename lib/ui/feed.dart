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
  static const _bg = Colors.white;

  String _query = '';

  @override
  Widget build(BuildContext context) {
    ref.watch(currentUserProvider);
    final events = ref.watch(eventsProvider);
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
            _searchBar(),
            const SizedBox(height: 12),
            Expanded(
              child: events.when(
                data: (allEvents) {
                  final filterEvents = allEvents
                      .where((eve) => eve.name.toLowerCase().contains(_query))
                      .toList();
                  return ListView.builder(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
                    physics: const BouncingScrollPhysics(),
                    itemCount: filterEvents.length,

                    itemBuilder: (context, i) {
                      final event = filterEvents[i];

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

                loading: () => const Center(child: CircularProgressIndicator()),

                error: (error, stack) => Center(child: Text('Error: $error')),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _searchBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: _text, width: 1.4),
        ),
        child: Row(
          children: [
            const Icon(Icons.search_rounded, color: _text, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: TextField(
                onChanged: (v) => setState(() => _query = v),
                decoration: const InputDecoration(
                  border: InputBorder.none,
                  hintText: 'Search events...',
                  hintStyle: TextStyle(color: AppColors.muted, fontSize: 14),
                  isDense: true,
                  contentPadding: EdgeInsets.symmetric(vertical: 14),
                ),
                style: const TextStyle(fontSize: 14, color: _text),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
