import 'package:flutter/material.dart';

class PriorityTask {
  const PriorityTask({
    required this.id,
    required this.title,
    required this.category,
    required this.icon,
    required this.color,
    this.locked = false,
  });

  final String id;
  final String title;
  final String category;
  final IconData icon;
  final Color color;
  final bool locked;
}

class PaletteTile {
  const PaletteTile({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.colors,
    required this.icon,
  });

  final String id;
  final String name;
  final String subtitle;
  final List<Color> colors;
  final IconData icon;
}
