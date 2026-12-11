import 'package:flutter/material.dart';
import 'package:naiyo/features/customer/home/data/models/studio_category.dart';

/// Top-level treatment filter tabs shown above the showcase carousel on Home.
enum TreatmentCategory {
  popular('Popular'),
  skinCare('Skin Care'),
  hairCare('Hair Care'),
  treatments('Treatments');

  const TreatmentCategory(this.label);

  final String label;
}

/// Editorial treatment banner displayed in the Home screen showcase carousel.
class TreatmentShowcaseItem {
  const TreatmentShowcaseItem({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.imagePath,
    required this.category,
    required this.backdropColor,
    this.studioCategory = StudioCategory.all,
  });

  final String id;
  final String title;
  final String subtitle;
  final String imagePath;
  final TreatmentCategory category;
  final Color backdropColor;
  final StudioCategory studioCategory;
}
