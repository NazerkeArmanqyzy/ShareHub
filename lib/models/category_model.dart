// lib/models/category_model.dart
// Represents an item category

import 'package:flutter/material.dart';

class CategoryModel {
  final String id;
  final String name;
  final IconData icon;
  final Color color;
  final int itemCount;

  const CategoryModel({
    required this.id,
    required this.name,
    required this.icon,
    required this.color,
    this.itemCount = 0,
  });
}
