import 'package:flutter/material.dart';
import 'package:nexevent/lost&found/lost_found_page.dart';
import 'package:nexevent/models/service_item.dart';
import 'package:nexevent/quick_links/quick_links.dart';
import 'package:nexevent/screens/community/community_page.dart';
import 'package:nexevent/screens/home/coming_soon.dart';
import 'package:nexevent/ui/utils/app_colors.dart';

class ServiceCard extends StatelessWidget {
  ServiceCard({super.key});

  final items = [
    ServiceItem(
      'Lost & Found',
      'Look for things',
      Icons.data_object,
      // Color.fromARGB(255, 232, 47, 6),
      AppColors.accentStrong,
      false,
      (context) => LostFoundPage(),
    ),

    ServiceItem(
      'Quick Links',
      'Navigate easily',
      Icons.link_sharp,
      AppColors.accentStrong,
      false,
      (context) => QuickLinksPage(),
    ),
    ServiceItem(
      'Announcements',
      'Updates',
      Icons.campaign_rounded,
      AppColors.accentStrong,
      false,
      (context) => AllAnnouncements(),
    ),

    ServiceItem(
      'Creative Corner',
      'Create something',
      Icons.create,
      AppColors.accentStrong,
      false,
      (context) => ComingSoon(),
    ),
  ];

  static const _text = Color(0xFF14151A);
  static const _muted = Color(0xFF6B9071);

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 14,
      crossAxisSpacing: 14,
      childAspectRatio: 1.9,
      children: items.map((it) {
        return GestureDetector(
          onTap: () {
            Navigator.push(context, MaterialPageRoute(builder: it.builder));
          },
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: it.color.withOpacity(0.10),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Stack(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      it.title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: _text,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      it.subtitle,
                      style: const TextStyle(fontSize: 12, color: _muted),
                    ),
                    if (it.badge) ...[
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: it.color,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Text(
                          'New!',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                Positioned(
                  right: 0,
                  bottom: 0,
                  child: Icon(it.icon, size: 26, color: it.color),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}
