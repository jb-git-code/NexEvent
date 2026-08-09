import 'package:flutter/material.dart';

class ServiceItem {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final bool badge;
  final WidgetBuilder builder;
  const ServiceItem(
    this.title,
    this.subtitle,
    this.icon,
    this.color,
    this.badge,
    this.builder,
  );
}