import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:nexevent/models/announcement_model.dart';
import 'package:nexevent/models/blog_model.dart';
import 'package:nexevent/repositories/community_repository.dart';
import 'package:nexevent/ui/channel_section.dart' hide ChannelModel;
import 'package:nexevent/ui/utils/app_colors.dart';
import 'package:nexevent/ui/blogs/blog_detail_page.dart';
import 'package:nexevent/ui/blogs/create_blogs.dart';
import 'package:nexevent/ui/clubs/channel_detail_page.dart';
import 'package:nexevent/widgets/blog_card.dart';
import 'package:nexevent/models/channel_model.dart';






const List<String> categoryFilters = [
  'All',
  'Official',
  'Academic',
  'Tech',
  'Cultural',
  'Sports',
];

const Map<String, IconData> _iconMap = {
  'sports_soccer': Icons.sports_soccer,
  'code': Icons.code,
  'music_note': Icons.music_note,
  'theater_comedy': Icons.theater_comedy,
  'camera_alt': Icons.camera_alt,
  'school': Icons.school,
  'work': Icons.work,
  'event': Icons.event,
  'chess': Icons.grid_on,
  'groups': Icons.groups,
};

IconData iconFor(String name) => _iconMap[name] ?? Icons.groups;



class CommunityPage extends StatefulWidget {
  const CommunityPage({super.key});

  @override
  State<CommunityPage> createState() => _CommunityPageState();
}

class _CommunityPageState extends State<CommunityPage> {
  final _repo = CommunityRepository();
  final _searchController = TextEditingController();

  String _query = '';
  String _selectedCategory = 'All';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: Row(
          children: [
            Text(
              'Community',
              style: GoogleFonts.storyScript(
                fontSize: 24,

                fontWeight: FontWeight.bold,

                color: Colors.black,
              ),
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
      body: uid == null
          ? const Center(child: Text('Sign in to view your community'))
          : StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
              stream: _repo.userDocStream(uid),
              builder: (context, userSnap) {
                if (!userSnap.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final userData = userSnap.data!.data() ?? {};
                final joinedChannels = List<String>.from(
                  userData['joinedChannels'] as List? ?? [],
                );
                final role = userData['role'] as String? ?? 'student';

                return StreamBuilder(
                  stream: _repo.channelsStream(),
                  builder: (context, channelSnap) {
                    if (!channelSnap.hasData) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    final allChannels = channelSnap.data!;
                    return _CommunityBody(
                      allChannels: allChannels as List<ChannelModel>,
                      joinedChannels: joinedChannels,
                      isAdmin: role == 'admin',
                      repo: _repo,
                      searchController: _searchController,
                      query: _query,
                      onQueryChanged: (v) => setState(() => _query = v),
                      selectedCategory: _selectedCategory,
                      onCategorySelected: (c) =>
                          setState(() => _selectedCategory = c),
                    );
                  },
                );
              },
            ),
    );
  }
}

class _CommunityBody extends StatelessWidget {
  final List<ChannelModel> allChannels;
  final List<String> joinedChannels;
  final bool isAdmin;
  final CommunityRepository repo;
  final TextEditingController searchController;
  final String query;
  final ValueChanged<String> onQueryChanged;
  final String selectedCategory;
  final ValueChanged<String> onCategorySelected;

  const _CommunityBody({
    required this.allChannels,
    required this.joinedChannels,
    required this.isAdmin,
    required this.repo,
    required this.searchController,
    required this.query,
    required this.onQueryChanged,
    required this.selectedCategory,
    required this.onCategorySelected,
  });

  @override
  Widget build(BuildContext context) {
    final mandatoryChannels = allChannels.where((c) => c.isMandatory).toList();

    final filtered = allChannels.where((c) {
      final matchesSearch =
          query.isEmpty || c.name.toLowerCase().contains(query.toLowerCase());
      final matchesCategory =
          selectedCategory == 'All' || c.category == selectedCategory;
      return matchesSearch && matchesCategory && !c.isMandatory;
    }).toList();

    final joinedBoards = allChannels
        .where((c) => joinedChannels.contains(c.channelId))
        .map((c) => c.board)
        .toSet();

    return FutureBuilder<_ActivityData>(
      future: _loadActivity(
        allChannels.map((c) => c.channelId).toList(),
        joinedChannels,
      ),
      builder: (context, activitySnap) {
        final latestByChannel = activitySnap.data?.latestByChannel ?? {};
        final todaysCount = activitySnap.data?.todaysCount ?? 0;
        final todaysCountByChannel =
            activitySnap.data?.todaysCountByChannel ?? {};

        final trending = List<ChannelModel>.from(allChannels)
          ..sort((a, b) {
            final countA = todaysCountByChannel[a.channelId] ?? 0;
            final countB = todaysCountByChannel[b.channelId] ?? 0;
            if (countA != countB) return countB.compareTo(countA);
            return b.memberCount.compareTo(a.memberCount);
          });
        final trendingTop = trending.take(6).toList();
        final unjoined = allChannels
            .where((c) => !joinedChannels.contains(c.channelId))
            .toList();
        var recommended = unjoined
            .where((c) => joinedBoards.contains(c.board))
            .toList();
        if (recommended.isEmpty) {
          recommended = List<ChannelModel>.from(unjoined);
        }
        recommended.sort((a, b) => b.memberCount.compareTo(a.memberCount));
        final recommendedTop = recommended.take(6).toList();

        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            // _SearchBar(controller: searchController, onChanged: onQueryChanged),
            // const SizedBox(height: 12),
            // _StatsStrip(
            //   joinedCount: joinedChannels.length,
            //   activeTodayCount: todaysCount,
            // ),
            if (trendingTop.isNotEmpty) ...[
              const _SectionHeading(text: 'Trending Clubs'),
              const SizedBox(height: 10),
              _HorizontalClubRow(channels: trendingTop),
              const SizedBox(height: 20),
            ],
            if (recommendedTop.isNotEmpty) ...[
              const _SectionHeading(text: 'Recommended For You'),
              const SizedBox(height: 10),
              _HorizontalClubRow(channels: recommendedTop),
              const SizedBox(height: 20),
            ],

            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const _SectionHeading(text: 'Blogs'),
                TextButton.icon(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const CreateBlogPage()),
                    );
                  },
                  icon: const Icon(
                    Icons.edit_outlined,
                    size: 18,
                    color: Color(0xFF3D5AFE),
                  ),
                  label: const Text(
                    'Write Your Blog',
                    style: TextStyle(color: Color(0xFF3D5AFE)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            const _BlogSection(),
          ],
        );
      },
    );
  }

  Future<_ActivityData> _loadActivity(
    List<String> allChannelIds,
    List<String> joinedChannelIds,
  ) async {
    final latest = await repo.latestAnnouncementsFor(allChannelIds);
    final todaysCount = await repo.todaysAnnouncementCount(joinedChannelIds);
    final todaysByChannel = await repo.todaysAnnouncementCountByChannel();
    return _ActivityData(
      latestByChannel: latest,
      todaysCount: todaysCount,
      todaysCountByChannel: todaysByChannel,
    );
  }
}

class _ActivityData {
  final Map<String, AnnouncementModel> latestByChannel;
  final int todaysCount;
  final Map<String, int> todaysCountByChannel;
  _ActivityData({
    required this.latestByChannel,
    required this.todaysCount,
    required this.todaysCountByChannel,
  });
}
class _HorizontalClubRow extends StatelessWidget {
  final List<ChannelModel> channels;
  const _HorizontalClubRow({required this.channels});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 150,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: channels.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (context, i) => _ClubMiniCard(channel: channels[i]),
      ),
    );
  }
}

class _ClubMiniCard extends StatelessWidget {
  final ChannelModel channel;
  const _ClubMiniCard({required this.channel});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => ChannelDetailPage(channel: channel),
          ),
        );
      },
      child: Container(
        width: 130,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: SizedBox(
                width: 44,
                height: 44,
                child: channel.logoUrl != null
                    ? Image.network(channel.logoUrl!, fit: BoxFit.cover)
                    : Container(
                        color: const Color(0xFF14202E),
                        child: Icon(
                          iconFor(channel.icon),
                          color: Colors.white,
                          size: 22,
                        ),
                      ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              channel.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 2),
            Text(
              channel.category,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 11, color: AppColors.text),
            ),
            const Spacer(),
            Row(
              children: [
                Icon(Icons.people_alt, size: 13, color: AppColors.navBg),
                const SizedBox(width: 3),
                Text(
                  '${channel.memberCount}',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.navBg,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionHeading extends StatelessWidget {
  final String text;
  const _SectionHeading({required this.text});

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.w700,
        color: Color(0xFF1F3A5F),
      ),
    );
  }
}

class BlogPost {
  final String id;
  final String title;
  final String description;
  final String author;
  final String? imageUrl;
  final DateTime? createdAt;

  const BlogPost({
    required this.id,
    required this.title,
    required this.description,
    required this.author,
    this.imageUrl,
    this.createdAt,
  });

  factory BlogPost.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    return BlogPost(
      id: doc.id,
      title: data['title'] as String? ?? '',
      description: data['description'] as String? ?? '',
      author: data['author'] as String? ?? 'Unknown',
      imageUrl: data['imageUrl'] as String?,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,

      'description': description,

      'author': author,

      'imageUrl': imageUrl,

      'createdAt': createdAt == null ? null : Timestamp.fromDate(createdAt!),
    };
  }
}

class _BlogSection extends StatelessWidget {
  const _BlogSection();

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('blogs')
          .orderBy('createdAt', descending: true)
          .limit(20)
          .snapshots(),
      builder: (context, snap) {
        if (!snap.hasData) {
          return const SizedBox(
            height: 190,
            child: Center(child: CircularProgressIndicator()),
          );
        }
        final posts = snap.data!.docs.map(BlogPost.fromDoc).toList();
        if (posts.isEmpty) {
          return SizedBox(
            height: 80,
            child: Center(
              child: Text(
                'No blogs yet — be the first to write one!',
                style: TextStyle(color: Colors.grey.shade600),
              ),
            ),
          );
        }
        return SizedBox(
          height: 190,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: posts.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (context, i) => BlogCard(post: posts[i]),
          ),
        );
      },
    );
  }
}

