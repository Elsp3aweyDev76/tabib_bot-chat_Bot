import 'dart:io';
import 'package:flutter/material.dart';
import '../core/app_theme.dart';
import '../models/clinic_content.dart';
import '../screens/news_detail_screen.dart';

class NewsCardWidget extends StatelessWidget {
  final ClinicNewsItem item;

  const NewsCardWidget({super.key, required this.item});

  bool get _hasImage =>
      item.imagePath != null &&
      item.imagePath!.trim().isNotEmpty &&
      File(item.imagePath!).existsSync();

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => NewsDetailScreen(newsItem: item)),
      ),
      child: Container(
        width: 270,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: ClinicColors.borderLight),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                if (_hasImage)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.file(
                      File(item.imagePath!),
                      width: 34,
                      height: 34,
                      fit: BoxFit.cover,
                    ),
                  )
                else
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: ClinicColors.softTealBg,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      item.icon,
                      color: ClinicColors.primaryTeal,
                      size: 20,
                    ),
                  ),
                const SizedBox(width: 8),
                Text(
                  item.dateLabel,
                  style: const TextStyle(
                    color: ClinicColors.primaryTeal,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
                const Spacer(),
                const Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 14,
                  color: ClinicColors.mutedText,
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              item.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 15,
                color: ClinicColors.darkText,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              item.summary,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 13,
                height: 1.4,
                color: ClinicColors.mutedText,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
