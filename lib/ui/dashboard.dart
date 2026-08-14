import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nexevent/providers/user_provider.dart';
import 'package:nexevent/widgets/mess_menu_card.dart';
import 'package:nexevent/widgets/admin_dashboard.dart';
import 'package:nexevent/widgets/pass_banner.dart';
import 'package:nexevent/widgets/service_card.dart';
import 'package:nexevent/widgets/top_bar.dart';

class NexEventDashboardPoly extends ConsumerStatefulWidget {
  const NexEventDashboardPoly({super.key});

  @override
  ConsumerState<NexEventDashboardPoly> createState() =>
      _NexEventDashboardPolyState();
}

class _NexEventDashboardPolyState extends ConsumerState<NexEventDashboardPoly> {
  static const _text = Color(0xFF14151A);
  static const _bg = Colors.white;

  @override
  Widget build(BuildContext context) {
    final cu = ref.watch(currentUserProvider);
    return (cu == null)
        ? Center(child: CircularProgressIndicator())
        : Scaffold(
            appBar: AppBar(backgroundColor: _bg, title: TopBar()),
            backgroundColor: _bg,
            body: SafeArea(
              child: ListView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 12,
                ),
                children: [
                  MessMenuCard(),
                  const SizedBox(height: 14),
                  _divider(),
                  const SizedBox(height: 24),
                  PassBanner(),
                  const SizedBox(height: 28),
                  _divider(),
                  const SizedBox(height: 16),
                  (cu.role == 'admin') ? AdminDashboard() : const SizedBox(),
                  const Text(
                    'Services',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      color: _text,
                    ),
                  ),
                  const SizedBox(height: 16),
                  ServiceCard(),
                ],
              ),
            ),
          );
  }

  Widget _divider() =>
      const Divider(color: Color(0xFFEDEEF2), thickness: 1.2, height: 1);
}
