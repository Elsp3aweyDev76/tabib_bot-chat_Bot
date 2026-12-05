import 'dart:io';
import 'package:flutter/material.dart';
import 'home_screen.dart';

class NewsDetailScreen extends StatelessWidget {
  final ClinicNewsItem newsItem;

  const NewsDetailScreen({super.key, required this.newsItem});

  @override
  Widget build(BuildContext context) {
    const primaryTeal = Color(0xFF0D9488);
    const softTealBg = Color(0xFFE8F5F3);
    const darkText = Color(0xFF0F172A);
    const mutedText = Color(0xFF475569);

    final hasImage =
        newsItem.imagePath != null &&
        newsItem.imagePath!.trim().isNotEmpty &&
        File(newsItem.imagePath!).existsSync();

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFFF8FAFC),
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          foregroundColor: darkText,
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
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (hasImage) ...[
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
                        color: softTealBg,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(newsItem.icon, color: primaryTeal, size: 26),
                    ),
                    const SizedBox(width: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: softTealBg,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        newsItem.dateLabel,
                        style: const TextStyle(
                          color: primaryTeal,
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
                    color: darkText,
                    height: 1.4,
                  ),
                ),
                const Divider(height: 32, color: Color(0xFFE2E8F0)),
                Text(
                  newsItem.fullDetails,
                  style: const TextStyle(
                    fontSize: 16,
                    height: 1.8,
                    color: mutedText,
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
