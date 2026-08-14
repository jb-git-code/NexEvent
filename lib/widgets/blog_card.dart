import 'package:flutter/material.dart';
import 'package:nexevent/models/blog_model.dart';
import 'package:nexevent/ui/blogs/blog_detail_page.dart';
import 'package:nexevent/ui/comm.dart';
import 'package:nexevent/ui/utils/app_colors.dart';

class BlogCard extends StatelessWidget {
  final BlogPost post;
  const BlogCard({required this.post});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) =>
                BlogDetailPage(blog: BlogModel.fromMap(post.toMap(), post.id)),
          ),
        );
      },
      child: Container(
        width: 220,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 70,
              width: double.infinity,
              decoration: BoxDecoration(
                color: const Color(0xFFECECEC),
                borderRadius: BorderRadius.circular(10),
              ),
              child: post.imageUrl != null
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Image.network(post.imageUrl!, fit: BoxFit.cover),
                    )
                  : const Icon(
                      Icons.article_outlined,
                      color: Color(0xFF1F3A5F),
                    ),
            ),
            const SizedBox(height: 10),
            Text(
              post.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                height: 1.2,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              post.author,
              style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
            ),
          ],
        ),
      ),
    );
  }
}
