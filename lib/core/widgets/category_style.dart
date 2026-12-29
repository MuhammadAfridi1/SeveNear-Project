import 'package:flutter/material.dart';

/// Icon, colour and readable name for a category `iconKey`.
///
/// Firestore stores only the key (e.g. `"plumbing"`); this class turns it
/// into visuals. Unknown keys fall back to the "general" style.
class CategoryStyle {
  const CategoryStyle(this.icon, this.color, this.name);

  final IconData icon;
  final Color color;
  final String name;

  static const Map<String, CategoryStyle> _styles = {
    'electrical':
        CategoryStyle(Icons.bolt_rounded, Color(0xFFE88A00), 'Electrical'),
    'plumbing':
        CategoryStyle(Icons.water_drop_rounded, Color(0xFF0B8FD6), 'Plumbing'),
    'ac': CategoryStyle(Icons.ac_unit_rounded, Color(0xFF0D9C8E), 'AC & cooling'),
    'cleaning': CategoryStyle(
        Icons.cleaning_services_rounded, Color(0xFF8B5CF6), 'Cleaning'),
    'painting':
        CategoryStyle(Icons.format_paint_rounded, Color(0xFFE0457B), 'Painting'),
    'appliance':
        CategoryStyle(Icons.kitchen_rounded, Color(0xFF5468E8), 'Appliances'),
    'general':
        CategoryStyle(Icons.handyman_rounded, Color(0xFF5A3DF5), 'General'),
  };

  /// Keys offered when an admin creates or edits a category.
  static List<String> get keys => _styles.keys.toList();

  static CategoryStyle of(String key) => _styles[key] ?? _styles['general']!;
}
