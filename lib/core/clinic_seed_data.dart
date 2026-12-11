import 'package:flutter/material.dart';
import '../models/clinic_content.dart';
import '../models/time_slot.dart';

abstract final class ClinicSeedData {
  static List<TimeSlot> initialSlots() {
    final now = DateTime.now();
    return [
      TimeSlot(
        id: 'slot_1',
        doctorId: 'doc_1',
        doctorName: 'د. أحمد منصور',
        specialty: 'الباطنة والقلب',
        dateTime: DateTime(now.year, now.month, now.day + 1, 11, 0),
      ),
      TimeSlot(
        id: 'slot_2',
        doctorId: 'doc_1',
        doctorName: 'د. أحمد منصور',
        specialty: 'الباطنة والقلب',
        dateTime: DateTime(now.year, now.month, now.day + 1, 13, 30),
      ),
      TimeSlot(
        id: 'slot_3',
        doctorId: 'doc_2',
        doctorName: 'د. سارة حسن',
        specialty: 'التشخيص والمتابعة',
        dateTime: DateTime(now.year, now.month, now.day + 2, 16, 0),
      ),
    ];
  }

  static const List<ClinicNewsItem> defaultNews = [
    ClinicNewsItem(
      title: 'توسعة وحدة المتابعة الذكية للمرضى',
      dateLabel: 'أخبار العيادة',
      summary:
          'إطلاق نظام متابعة دورية للحجوزات والاستفسارات الطبية عبر TabibBot.',
      fullDetails:
          'أطلقت العيادة نظام المتابعة الذكية للمرضى عبر المساعد الطبي TabibBot، مما يتيح للمرضى حجز المواعيد بسهولة، وتلقي إرشادات واضحة قبل الزيارة، ومتابعة استفساراتهم على مدار الساعة دون الحاجة للانتظار.',
      icon: Icons.campaign_rounded,
    ),
    ClinicNewsItem(
      title: 'استقبال حالات جديدة في عيادة الباطنة والقلب',
      dateLabel: 'تقدم طبي',
      summary:
          'تحديث بروتوكولات الفحص المبكر والمتابعة الدورية للحالات المزمنة.',
      fullDetails:
          'تم تحديث بروتوكولات الفحص المبكر في قسم الباطنة والقلب باستخدام أجهزة قياس ومراقبة حديثة، مع تخصيص مواعيد مرنة للمتابعة الدورية لمرضى الضغط والسكري لضمان استقرار حالتهم الصحية.',
      icon: Icons.favorite_rounded,
    ),
  ];

  static const List<ClinicTechItem> technologies = [
    ClinicTechItem(
      name: 'أجهزة سونار وتشخيص رقمي حديثة',
      description:
          'تصوير عالي الدقة يساعد الطبيب على تقييم الحالة بسرعة ووضوح.',
      icon: Icons.biotech_rounded,
    ),
    ClinicTechItem(
      name: 'تخطيط ومراقبة حيوية متقدمة',
      description:
          'قراءات دقيقة لدعم القرار الطبي ومتابعة استجابة المريض للعلاج.',
      icon: Icons.monitor_heart_rounded,
    ),
    ClinicTechItem(
      name: 'ملف إلكتروني منظم للمواعيد',
      description: 'حفظ سجل الزيارات والمواعيد لتسهيل المتابعة في كل مراجعة.',
      icon: Icons.assignment_turned_in_rounded,
    ),
  ];

  static const List<RecoveryCaseItem> recoveryCases = [
    RecoveryCaseItem(
      caseTitle: 'تعافي حالة التهاب مزمن بعد خطة علاجية متكاملة',
      specialty: 'الباطنة',
      outcome: 'تحسن ملحوظ وعودة لممارسة الأنشطة اليومية خلال أسابيع.',
    ),
    RecoveryCaseItem(
      caseTitle: 'استقرار ضغط الدم والمتابعة المنتظمة',
      specialty: 'القلب والباطنة',
      outcome: 'ضبط القراءات وتحسن مستوى النشاط دون مضاعفات.',
    ),
  ];
}
