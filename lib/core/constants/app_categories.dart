// Purpose: Stores the default finance categories used across the app.
library;

import 'package:flutter/material.dart';

import '../../data/models/category_model.dart';

class AppCategories {
  const AppCategories._();

  static final List<CategoryModel> items = <CategoryModel>[
    const CategoryModel(
      key: 'ovqat',
      title: 'Ovqat',
      icon: Icons.restaurant_rounded,
      color: Color(0xFFF59E0B),
    ),
    const CategoryModel(
      key: 'transport',
      title: 'Transport',
      icon: Icons.directions_bus_rounded,
      color: Color(0xFF3B82F6),
    ),
    const CategoryModel(
      key: 'kommunal',
      title: 'Kommunal',
      icon: Icons.home_work_rounded,
      color: Color(0xFF10B981),
    ),
    const CategoryModel(
      key: 'oqish',
      title: 'O‘qish',
      icon: Icons.school_rounded,
      color: Color(0xFF8B5CF6),
    ),
    const CategoryModel(
      key: 'sogliq',
      title: 'Sog‘liq',
      icon: Icons.favorite_rounded,
      color: Color(0xFFEF4444),
    ),
    const CategoryModel(
      key: 'kiyim',
      title: 'Kiyim',
      icon: Icons.checkroom_rounded,
      color: Color(0xFFEC4899),
    ),
    const CategoryModel(
      key: 'oyin_kulgi',
      title: 'O‘yin-kulgi',
      icon: Icons.sports_esports_rounded,
      color: Color(0xFF06B6D4),
    ),
    const CategoryModel(
      key: 'boshqa',
      title: 'Boshqa',
      icon: Icons.category_rounded,
      color: Color(0xFF64748B),
    ),
  ];

  static CategoryModel byKey(String key) {
    return items.firstWhere(
      (CategoryModel category) => category.key == key,
      orElse: () => items.last,
    );
  }
}
