import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:nexevent/models/registration_model.dart';
import 'package:nexevent/providers/registration_provider.dart';
import 'package:nexevent/screens/home/user_registrations.dart';
import 'package:nexevent/services/firestore_service.dart';
import 'package:nexevent/ui/utils/app_colors.dart';

const _kError = Color(0xFFE5484D);
const _kNotch = 12.0;

class _T {
  static const eyebrow = TextStyle(
    fontSize: 11,
    fontWeight: FontWeight.w700,
    letterSpacing: 1.6,
    color: AppColors.muted,
  );
  static const heroTitle = TextStyle(
    fontSize: 26,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.5,
    color: AppColors.text,
    height: 1.1,
  );
  static const eventName = TextStyle(
    fontSize: 16.5,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.2,
    color: AppColors.text,
    height: 1.25,
  );
  static const body = TextStyle(
    fontSize: 13,
    color: AppColors.muted,
    height: 1.4,
  );
  static const caption = TextStyle(
    fontSize: 11,
    fontWeight: FontWeight.w500,
    color: AppColors.muted,
  );
  static const mono = TextStyle(
    fontFamily: 'monospace',
    fontSize: 11,
    fontWeight: FontWeight.w600,
    letterSpacing: 1.2,
    color: AppColors.muted,
  );
  static const stamp = TextStyle(
    fontSize: 10,
    fontWeight: FontWeight.w800,
    letterSpacing: 1.4,
  );
}

class MyEventsPage extends ConsumerWidget {
  const MyEventsPage({super.key});

  Color _categoryColor(String? category) =>
      AppColors.categoryColors[category] ?? AppColors.primary;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: StreamBuilder(
          stream: FirestoreService().getUserRegistrations(),
          builder: (context, snapshot) {
            final loading =
                snapshot.connectionState == ConnectionState.waiting ||
                !snapshot.hasData;
            final docs = snapshot.data?.docs ?? [];

            return CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(
                  child: _Header(count: loading ? null : docs.length),
                ),
                if (loading)
                  const SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(
                      child: CircularProgressIndicator(
                        strokeWidth: 2.4,
                        color: AppColors.primary,
                      ),
                    ),
                  )
                else if (docs.isEmpty)
                  const SliverFillRemaining(
                    hasScrollBody: false,
                    child: _EmptyState(),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate((context, index) {
                        final regData =
                            docs[index].data() as Map<String, dynamic>;
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: _TicketCard(
                            regData: regData,
                            categoryColor: _categoryColor,
                            onCancel: _confirmCancel,
                          ),
                        );
                      }, childCount: docs.length),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  static void _confirmCancel(
    BuildContext context,
    String regId,
    String eventId,
  ) {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _kError.withOpacity(0.12),
                ),
                child: const Icon(
                  LucideIcons.ticketX,
                  color: _kError,
                  size: 22,
                ),
              ),
              const SizedBox(height: 16),
              const Text('Cancel this pass?', style: _T.eventName),
              const SizedBox(height: 8),
              const Text(
                "Once cancelled, this pass won't scan at the gate. This can't be undone.",
                style: _T.body,
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        side: const BorderSide(color: AppColors.border),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () => Navigator.pop(context),
                      child: const Text(
                        'Keep pass',
                        style: TextStyle(
                          color: AppColors.muted,
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _kError,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () async {
                        await FirestoreService().cancelRegistration(
                          regId,
                          eventId,
                        );
                        if (context.mounted) Navigator.pop(context);
                      },
                      child: const Text(
                        'Cancel pass',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Editorial header — the "hero" for this screen.
class _Header extends StatelessWidget {
  const _Header({required this.count});
  final int? count;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 18),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('ADMIT ONE', style: _T.eyebrow),
                const SizedBox(height: 4),
                const Text('Your passes', style: _T.heroTitle),
              ],
            ),
          ),
          if (count != null && count! > 0)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.primaryTint,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                '$count ${count == 1 ? "TICKET" : "TICKETS"}',
                style: _T.stamp.copyWith(color: AppColors.primary),
              ),
            ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CustomPaint(
              painter: _DashedRectPainter(color: AppColors.border, radius: 18),
              child: Container(
                width: 140,
                height: 90,
                alignment: Alignment.center,
                child: const Icon(
                  LucideIcons.ticket,
                  size: 30,
                  color: AppColors.primary,
                ),
              ),
            ),
            const SizedBox(height: 22),
            const Text(
              'Your pass drawer is empty',
              textAlign: TextAlign.center,
              style: _T.eventName,
            ),
            const SizedBox(height: 8),
            const Text(
              'Register for an event and your pass\nlands here, ready to scan at the gate.',
              textAlign: TextAlign.center,
              style: _T.body,
            ),
          ],
        ),
      ),
    );
  }
}

class _TicketCard extends ConsumerWidget {
  const _TicketCard({
    required this.regData,
    required this.categoryColor,
    required this.onCancel,
  });

  final Map<String, dynamic> regData;
  final Color Function(String?) categoryColor;
  final void Function(BuildContext, String, String) onCancel;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final eventId = regData['eventId'];
    final regId = (regData['registrationId'] ?? '') as String;

    return FutureBuilder<DocumentSnapshot>(
      future: FirebaseFirestore.instance
          .collection('events')
          .doc(eventId)
          .get(),
      builder: (context, snapshot) {
        if (!snapshot.hasData || !snapshot.data!.exists)
          return const SizedBox();

        final event = snapshot.data!.data() as Map<String, dynamic>;
        final eventName = event['name'] ?? 'Untitled Event';
        final category = event['category'] as String?;
        final venue = event['venue'] as String?;
        final accent = categoryColor(category);
        final code = regId.isEmpty
            ? '------'
            : regId
                  .substring(0, regId.length < 6 ? regId.length : 6)
                  .toUpperCase();

        return GestureDetector(
          onTap: () {
            ref
                .read(currentRegProvider.notifier)
                .setUser(RegistrationModel.fromMap(regData));
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => UserRegistrations(evId: regId)),
            );
          },
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: AppColors.text.withOpacity(0.08),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Torn corner — cancel affordance
                  Expanded(
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(18, 18, 12, 16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (category != null)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    border: Border.all(
                                      color: accent.withOpacity(0.55),
                                      width: 1.1,
                                    ),
                                    borderRadius: BorderRadius.circular(5),
                                  ),
                                  child: Text(
                                    category.toUpperCase(),
                                    style: _T.stamp.copyWith(color: accent),
                                  ),
                                ),
                              const SizedBox(height: 10),
                              Text(
                                eventName,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: _T.eventName,
                              ),
                              if (venue != null) ...[
                                const SizedBox(height: 6),
                                Row(
                                  children: [
                                    const Icon(
                                      LucideIcons.mapPin,
                                      size: 12,
                                      color: AppColors.muted,
                                    ),
                                    const SizedBox(width: 4),
                                    Expanded(
                                      child: Text(
                                        venue,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: _T.caption,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ],
                          ),
                        ),
                        Positioned(
                          top: 0,
                          right: 0,
                          child: _TornCorner(
                            onTap: () => onCancel(context, regId, eventId),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Perforation seam
                  SizedBox(
                    width: 20,
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Positioned.fill(
                          child: Center(
                            child: _DashedDivider(color: AppColors.border),
                          ),
                        ),
                        Positioned(
                          top: -_kNotch / 2,
                          left: 20 / 2 - _kNotch / 2,
                          child: const _NotchDot(),
                        ),
                        Positioned(
                          bottom: -_kNotch / 2,
                          left: 20 / 2 - _kNotch / 2,
                          child: const _NotchDot(),
                        ),
                      ],
                    ),
                  ),

                  // Gate stub
                  Container(
                    width: 92,
                    padding: const EdgeInsets.symmetric(
                      vertical: 16,
                      horizontal: 10,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          LucideIcons.qrCode,
                          size: 26,
                          color: AppColors.navBg,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'TAP TO VIEW',
                          textAlign: TextAlign.center,
                          style: _T.caption.copyWith(
                            fontSize: 9.5,
                            letterSpacing: 1,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text('#$code', style: _T.mono),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Small punched notch — reads as a die-cut hole against the page background.
class _NotchDot extends StatelessWidget {
  const _NotchDot();
  @override
  Widget build(BuildContext context) {
    return Container(
      width: _kNotch,
      height: _kNotch,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.background,
      ),
    );
  }
}

class _DashedDivider extends StatelessWidget {
  const _DashedDivider({required this.color});
  final Color color;
  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) => CustomPaint(
        size: Size(1.4, c.maxHeight),
        painter: _VerticalDashPainter(color),
      ),
    );
  }
}

class _VerticalDashPainter extends CustomPainter {
  _VerticalDashPainter(this.color);
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.4;
    const dash = 4.0, gap = 4.0;
    double y = 0;
    while (y < size.height) {
      canvas.drawLine(
        Offset(0, y),
        Offset(0, min(y + dash, size.height)),
        paint,
      );
      y += dash + gap;
    }
  }

  @override
  bool shouldRepaint(covariant _VerticalDashPainter old) => old.color != color;
}

/// Folded paper corner used as the cancel affordance.
class _TornCorner extends StatelessWidget {
  const _TornCorner({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: ClipPath(
        clipper: _CornerClipper(),
        child: Container(
          width: 34,
          height: 34,
          color: const Color(0xFFF3F1EC),
          child: Align(
            alignment: Alignment.topRight,
            child: Padding(
              padding: const EdgeInsets.only(top: 5, right: 5),
              child: Icon(
                LucideIcons.x,
                size: 12,
                color: _kError.withOpacity(0.85),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CornerClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    return Path()
      ..moveTo(size.width, 0)
      ..lineTo(size.width, size.height)
      ..lineTo(0, 0)
      ..close();
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}

/// Dashed rounded-rect outline for the empty state (die-cut card shape).
class _DashedRectPainter extends CustomPainter {
  _DashedRectPainter({required this.color, this.radius = 16});
  final Color color;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final rrect = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(radius),
    );
    final path = Path()..addRRect(rrect);
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;

    for (final metric in path.computeMetrics()) {
      double distance = 0;
      const dash = 5.0, gap = 4.0;
      while (distance < metric.length) {
        final next = min(distance + dash, metric.length);
        canvas.drawPath(metric.extractPath(distance, next), paint);
        distance = next + gap;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedRectPainter old) => false;
}
