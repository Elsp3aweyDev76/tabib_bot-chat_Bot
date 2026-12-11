import 'package:flutter/material.dart';
import '../core/app_theme.dart';
import '../models/clinic_content.dart';

class HomeHeroCard extends StatelessWidget {
  final VoidCallback? onOpenChat;

  const HomeHeroCard({super.key, this.onOpenChat});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [ClinicColors.primaryTeal, ClinicColors.darkTeal],
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'أهلاً بك في العيادة',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'تحدث مع المساعد الذكي لحجز موعد أو الاستفسار عن الخدمات والتقنيات المتاحة.',
            style: TextStyle(
              color: Color(0xFFE6FFFA),
              fontSize: 14,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 16),
          Align(
            alignment: Alignment.centerRight,
            child: ElevatedButton.icon(
              onPressed: onOpenChat,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: ClinicColors.darkTeal,
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 2,
              ),
              icon: const Icon(Icons.chat_bubble_rounded, size: 20),
              label: const Text(
                'ابدأ المحادثة واحجز الآن',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class TechItemCard extends StatelessWidget {
  final ClinicTechItem tech;

  const TechItemCard({super.key, required this.tech});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: ClinicColors.borderLight),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: ClinicColors.softTealBg,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(tech.icon, color: ClinicColors.primaryTeal, size: 24),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tech.name,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                    color: ClinicColors.darkText,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  tech.description,
                  style: const TextStyle(
                    fontSize: 13,
                    height: 1.4,
                    color: ClinicColors.mutedText,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class RecoveryCaseCard extends StatelessWidget {
  final RecoveryCaseItem recovery;

  const RecoveryCaseCard({super.key, required this.recovery});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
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
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: ClinicColors.softTealBg,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  recovery.specialty,
                  style: const TextStyle(
                    color: ClinicColors.primaryTeal,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const Icon(
                Icons.verified_rounded,
                color: ClinicColors.primaryTeal,
                size: 20,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            recovery.caseTitle,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 15,
              color: ClinicColors.darkText,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            recovery.outcome,
            style: const TextStyle(
              fontSize: 13,
              height: 1.4,
              color: ClinicColors.mutedText,
            ),
          ),
        ],
      ),
    );
  }
}