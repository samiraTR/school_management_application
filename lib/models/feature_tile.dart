import 'package:flutter/material.dart';

class FeatureTile {
  final String label;
  final IconData icon;
  final Color color;
  final Color iconColor;
  final String? badge;

  const FeatureTile({
    required this.label,
    required this.icon,
    required this.color,
    required this.iconColor,
    this.badge,
  });
}
