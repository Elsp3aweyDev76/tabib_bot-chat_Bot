import 'dart:io';
import 'package:flutter/material.dart';
import '../core/app_theme.dart';
import '../models/clinic_content.dart';

class NewsDetailScreen extends StatelessWidget {
  final ClinicNewsItem newsItem;

  const NewsDetailScreen({super.key, required this.newsItem});

  bool get _hasValidImage {
    final path = newsItem.imagePath;
    if (path == null || path.trim().isEmpty) return false;
    return File(path).existsSync();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: ClinicColors.scaffoldBg,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          foregroundColor: ClinicColors.darkText,
          title: const Text(
            'تفاصيل الخبر',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
          ),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: ClinicColors.borderLight),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (_hasValidImage) ...[
                  ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Image.file(
                      File(newsItem.imagePath!),
                      width: double.infinity,
                      height: 200,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(height: 18),
                ],
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: ClinicColors.softTealBg,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        newsItem.icon,
                        color: ClinicColors.primaryTeal,
                        size: 26,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: ClinicColors.softTealBg,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        newsItem.dateLabel,
                        style: const TextStyle(
                          color: ClinicColors.primaryTeal,
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Text(
                  newsItem.title,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: ClinicColors.darkText,
                    height: 1.4,
                  ),
                ),
                const Divider(height: 32, color: ClinicColors.borderLight),
                Text(
                  newsItem.fullDetails,
                  style: const TextStyle(
                    fontSize: 16,
                    height: 1.8,
                    color: ClinicColors.mutedText,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}