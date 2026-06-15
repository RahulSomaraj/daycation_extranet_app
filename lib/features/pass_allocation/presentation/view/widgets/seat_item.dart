import 'package:flutter/material.dart';

class SeatItem {
  const SeatItem(this.label, this.color, {this.id, this.icon});

  final int? id;
  final String label;
  final Color color;
  final IconData? icon;
}
