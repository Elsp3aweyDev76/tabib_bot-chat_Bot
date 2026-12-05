import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../core/hive_user_storage.dart';
import '../models/user_account.dart';
import 'news_detail_screen.dart';
import 'staff_login_screen.dart';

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

class HomeScreen extends StatefulWidget {
  final VoidCallback? onOpenChat;
  final VoidCallback? onOpenAppointments;

  const HomeScreen({super.key, this.onOpenChat, this.onOpenAppointments});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const primaryTeal = Color(0xFF0D9488);
  static const darkTeal = Color(0xFF0F766E);
  static const softTealBg = Color(0xFFE8F5F3);
  static const darkText = Color(0xFF0F172A);
  static const mutedText = Color(0xFF475569);

  final ImagePicker _imagePicker = ImagePicker();
  UserAccount? _currentUser;

  late List<ClinicNewsItem> _newsList;

  static const List<ClinicTechItem> _techList = [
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

  static const List<RecoveryCaseItem> _recoveryCases = [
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

  @override
  void initState() {
    super.initState();
    _newsList = [
      const ClinicNewsItem(
        title: 'توسعة وحدة المتابعة الذكية للمرضى',
        dateLabel: 'أخبار العيادة',
        summary:
            'إطلاق نظام متابعة دورية للحجوزات والاستفسارات الطبية عبر TabibBot.',
        fullDetails:
            'أطلقت العيادة نظام المتابعة الذكية للمرضى عبر المساعد الطبي TabibBot، مما يتيح للمرضى حجز المواعيد بسهولة، وتلقي إرشادات واضحة قبل الزيارة، ومتابعة استفساراتهم على مدار الساعة دون الحاجة للانتظار.',
        icon: Icons.campaign_rounded,
      ),
      const ClinicNewsItem(
        title: 'استقبال حالات جديدة في عيادة الباطنة والقلب',
        dateLabel: 'تقدم طبي',
        summary:
            'تحديث بروتوكولات الفحص المبكر والمتابعة الدورية للحالات المزمنة.',
        fullDetails:
            'تم تحديث بروتوكولات الفحص المبكر في قسم الباطنة والقلب باستخدام أجهزة قياس ومراقبة حديثة، مع تخصيص مواعيد مرنة للمتابعة الدورية لمرضى الضغط والسكري لضمان استقرار حالتهم الصحية.',
        icon: Icons.favorite_rounded,
      ),
    ];
    _refreshCurrentUser();
  }

  void _refreshCurrentUser() {
    setState(() {
      _currentUser = HiveUserStorage.instance.getCurrentUser();
    });
  }

  bool get _canPublishNews {
    final user = _currentUser;
    if (user == null) return false;
    return user.role == UserRole.doctor || user.role == UserRole.staff;
  }

  Future<void> _openStaffAuth() async {
    if (_currentUser == null) {
      await Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const StaffLoginScreen()),
      );
      _refreshCurrentUser();
      return;
    }

    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: const Text('حساب طاقم العيادة'),
          content: Text('أنت مسجل حالياً باسم: ${_currentUser!.fullName}'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('إغلاق'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text(
                'تسجيل الخروج',
                style: TextStyle(color: Color(0xFFDC2626)),
              ),
            ),
          ],
        ),
      ),
    );

    if (shouldLogout == true) {
      await HiveUserStorage.instance.logout();
      _refreshCurrentUser();
    }
  }

  Future<void> _showPublishNewsDialog() async {
    if (!_canPublishNews) return;

    final formKey = GlobalKey<FormState>();
    final titleController = TextEditingController();
    final labelController = TextEditingController(text: 'أخبار العيادة');
    final summaryController = TextEditingController();
    final detailsController = TextEditingController();
    String? pickedImagePath;

    final createdItem = await showDialog<ClinicNewsItem>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (dialogContext, setDialogState) {
          Future<void> pickFromGallery() async {
            final XFile? file = await _imagePicker.pickImage(
              source: ImageSource.gallery,
              imageQuality: 80,
            );
            if (file != null) {
              setDialogState(() {
                pickedImagePath = file.path;
              });
            }
          }

          return Directionality(
            textDirection: TextDirection.rtl,
            child: AlertDialog(
              title: const Text(
                'نشر خبر جديد',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
              ),
              content: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TextFormField(
                        controller: titleController,
                        decoration: const InputDecoration(
                          labelText: 'عنوان الخبر',
                          border: OutlineInputBorder(),
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'أدخل العنوان'
                            : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: labelController,
                        decoration: const InputDecoration(
                          labelText: 'التصنيف (مثال: تقدم طبي)',
                          border: OutlineInputBorder(),
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'أدخل التصنيف'
                            : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: summaryController,
                        maxLines: 2,
                        decoration: const InputDecoration(
                          labelText: 'ملخص قصير',
                          border: OutlineInputBorder(),
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'أدخل الملخص'
                            : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: detailsController,
                        maxLines: 4,
                        decoration: const InputDecoration(
                          labelText: 'التفاصيل الكاملة',
                          border: OutlineInputBorder(),
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'أدخل التفاصيل الكاملة'
                            : null,
                      ),
                      const SizedBox(height: 12),

                      // زر اختيار صورة للخبر
                      Row(
                        children: [
                          OutlinedButton.icon(
                            onPressed: pickFromGallery,
                            icon: const Icon(
                              Icons.image_outlined,
                              color: primaryTeal,
                            ),
                            label: Text(
                              pickedImagePath == null
                                  ? 'إضافة صورة'
                                  : 'تغيير الصورة',
                              style: const TextStyle(color: darkText),
                            ),
                          ),
                          if (pickedImagePath != null) ...[
                            const SizedBox(width: 8),
                            IconButton(
                              tooltip: 'إزالة الصورة',
                              onPressed: () {
                                setDialogState(() {
                                  pickedImagePath = null;
                                });
                              },
                              icon: const Icon(
                                Icons.delete_outline_rounded,
                                color: Color(0xFFDC2626),
                              ),
                            ),
                          ],
                        ],
                      ),

                      if (pickedImagePath != null) ...[
                        const SizedBox(height: 10),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.file(
                            File(pickedImagePath!),
                            width: double.infinity,
                            height: 130,
                            fit: BoxFit.cover,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('إلغاء'),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryTeal,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () {
                    if (!formKey.currentState!.validate()) return;
                    Navigator.pop(
                      ctx,
                      ClinicNewsItem(
                        title: titleController.text.trim(),
                        dateLabel: labelController.text.trim(),
                        summary: summaryController.text.trim(),
                        fullDetails: detailsController.text.trim(),
                        icon: Icons.campaign_rounded,
                        imagePath: pickedImagePath,
                      ),
                    );
                  },
                  child: const Text('نشر'),
                ),
              ],
            ),
          );
        },
      ),
    );

    if (createdItem != null) {
      setState(() {
        _newsList.insert(0, createdItem);
      });
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: darkTeal,
          behavior: SnackBarBehavior.floating,
          content: Text('تم نشر الخبر بنجاح في الشاشة الرئيسية.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFFF8FAFC),
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          title: const Row(
            children: [
              Icon(Icons.medical_services_rounded, color: primaryTeal),
              SizedBox(width: 8),
              Text(
                'TabibBot',
                style: TextStyle(fontWeight: FontWeight.bold, color: darkText),
              ),
            ],
          ),
          actions: [
            IconButton(
              tooltip: _currentUser == null
                  ? 'دخول طاقم العيادة'
                  : 'حساب الطاقم (${_currentUser!.fullName})',
              onPressed: _openStaffAuth,
              icon: Icon(
                _canPublishNews
                    ? Icons.verified_user_rounded
                    : Icons.badge_outlined,
                color: primaryTeal,
              ),
            ),
            IconButton(
              tooltip: 'مواعيدي',
              onPressed: widget.onOpenAppointments,
              icon: const Icon(Icons.calendar_month_rounded, color: darkText),
            ),
          ],
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // بطاقة الوصول السريع للشات بوت
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [primaryTeal, darkTeal],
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
                        onPressed: widget.onOpenChat,
                        style: ButtonStyle(
                          backgroundColor: WidgetStateProperty.all(
                            Colors.white,
                          ),
                          foregroundColor: WidgetStateProperty.all(darkTeal),
                          padding: WidgetStateProperty.all(
                            const EdgeInsets.symmetric(
                              horizontal: 18,
                              vertical: 12,
                            ),
                          ),
                          shape: WidgetStateProperty.all(
                            RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          elevation: WidgetStateProperty.all(2),
                        ),
                        icon: const Icon(
                          Icons.chat_bubble_rounded,
                          color: darkTeal,
                          size: 20,
                        ),
                        label: const Text(
                          'ابدأ المحادثة واحجز الآن',
                          style: TextStyle(
                            color: darkTeal,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // 1. أخبار التقدم الطبي في العيادة + زر النشر للأعضاء فقط
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Expanded(
                    child: Text(
                      'أخبار التقدم الطبي في العيادة',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: darkText,
                      ),
                    ),
                  ),
                  if (_canPublishNews)
                    TextButton.icon(
                      onPressed: _showPublishNewsDialog,
                      style: TextButton.styleFrom(
                        foregroundColor: primaryTeal,
                        backgroundColor: softTealBg,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      icon: const Icon(Icons.add_rounded, size: 18),
                      label: const Text(
                        'نشر خبر',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 195,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _newsList.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 12),
                  itemBuilder: (context, index) {
                    final item = _newsList[index];
                    final hasImage =
                        item.imagePath != null &&
                        item.imagePath!.trim().isNotEmpty &&
                        File(item.imagePath!).existsSync();

                    return GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => NewsDetailScreen(newsItem: item),
                          ),
                        );
                      },
                      child: Container(
                        width: 270,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: const Color(0xFFE2E8F0)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                if (hasImage)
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
                                      color: softTealBg,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Icon(
                                      item.icon,
                                      color: primaryTeal,
                                      size: 20,
                                    ),
                                  ),
                                const SizedBox(width: 8),
                                Text(
                                  item.dateLabel,
                                  style: const TextStyle(
                                    color: primaryTeal,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 12,
                                  ),
                                ),
                                const Spacer(),
                                const Icon(
                                  Icons.arrow_forward_ios_rounded,
                                  size: 14,
                                  color: mutedText,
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
                                color: darkText,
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
                                color: mutedText,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: 24),

              // 2. التقنيات الحديثة المستخدمة في العيادة
              const Text(
                'التقنيات الحديثة المستخدمة',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: darkText,
                ),
              ),
              const SizedBox(height: 12),
              ..._techList.map(
                (tech) => Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: softTealBg,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(tech.icon, color: primaryTeal, size: 24),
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
                                color: darkText,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              tech.description,
                              style: const TextStyle(
                                fontSize: 13,
                                height: 1.4,
                                color: mutedText,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 14),

              // 3. الحالات التي تم تعافيها
              const Text(
                'حالات تم تعافيها في العيادة',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: darkText,
                ),
              ),
              const SizedBox(height: 12),
              ..._recoveryCases.map(
                (recovery) => Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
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
                              color: softTealBg,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              recovery.specialty,
                              style: const TextStyle(
                                color: primaryTeal,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          const Icon(
                            Icons.verified_rounded,
                            color: primaryTeal,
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
                          color: darkText,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        recovery.outcome,
                        style: const TextStyle(
                          fontSize: 13,
                          height: 1.4,
                          color: mutedText,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
