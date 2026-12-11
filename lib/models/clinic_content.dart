import 'package:flutter/material.dart';

class ClinicNewsItem {
  final String title;
  final String dateLabel;
  final String summary;
  final String fullDetails;
  final IconData icon;
  final String? imagePath;

  const ClinicNewsItem({
    required this.title,
    required this.dateLabel,
    required this.summary,
    required this.fullDetails,
    required this.icon,
    this.imagePath,
  });
}

class ClinicTechItem {
  final String name;
  final String description;
  final IconData icon;

  const ClinicTechItem({
    required this.name,
    required this.description,
    required this.icon,
  });
}

class RecoveryCaseItem {
  final String caseTitle;
  final String specialty;
  final String outcome;

  const RecoveryCaseItem({
    required this.caseTitle,
    required this.specialty,
    required this.outcome,
  });
}
