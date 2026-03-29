// Purpose: Defines visual and semantic metadata for a finance category.
library;

import 'package:flutter/material.dart';

class CategoryModel {
  const CategoryModel({
    required this.key,
    required this.title,
    required this.icon,
    required this.color,
  });

  final String key;
  final String title;
  final IconData icon;
  final Color color;
}
