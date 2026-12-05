import 'package:flutter/material.dart';
import '../core/hive_support_storage.dart';
import '../models/user_account.dart';
import 'staff_login_screen.dart';

enum StaffRole { doctor, staff }

class StaffRegisterScreen extends StatefulWidget {
  const StaffRegisterScreen({super.key});

  @override
  State<StaffRegisterScreen> createState() => _StaffRegisterScreenState();
}

class _StaffRegisterScreenState extends State<StaffRegisterScreen> {
  static const primaryTeal = Color(0xFF0D9488);
  static const darkTeal = Color(0xFF0F766E);
  static const softTealBg = Color(0xFFE8F5F3);
  static const darkText = Color(0xFF0F172A);
  static const mutedText = Color(0xFF475569);

  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _licenseController = TextEditingController();
  final _notesController = TextEditingController();

  StaffRole _selectedRole = StaffRole.doctor;
  String? _selectedSpecialty = 'الباطنة والقلب';
  bool _isSubmitting = false;

  final List<String> _specialties = const [
    'الباطنة والقلب',
    'التشخيص والمتابعة',
    'الأطفال',
    'العظام',
    'الجلدية',
  ];

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _licenseController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _submitSupportRequest() async {
    final form = _formKey.currentState;
    if (form == null || !form.validate()) return;

    setState(() => _isSubmitting = true);

    final isDoctor = _selectedRole == StaffRole.doctor;
    final created = await HiveSupportStorage.instance.submitRequest(
      fullName: _nameController.text,
      email: _emailController.text,
      phone: _phoneController.text,
      role: isDoctor ? UserRole.doctor : UserRole.staff,
      specialty: isDoctor ? _selectedSpecialty : null,
      licenseNumber: isDoctor ? _licenseController.text : null,
      notes: _notesController.text,
    );

    if (!mounted) return;
    setState(() => _isSubmitting = false);

    await showDialog<void>(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: const Text(
            'تم إرسال الطلب للدعم الفني',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
          ),
          content: Text(
            'مرحباً ${created.fullName}، تم استلام طلبك بنجاح وهو بانتظار مراجعة الدعم الفني.\n\n'
            'بمجرد الموافقة على الطلب، سيتم إرسال رسالة تحتوي على بيانات الحساب وكلمة المرور إلى (${created.email}).',
            style: const TextStyle(height: 1.6, fontSize: 14),
          ),
          actions: [
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryTeal,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                Navigator.pop(ctx);
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (_) => const StaffLoginScreen()),
                );
              },
              child: const Text('العودة لتسجيل الدخول'),
            ),
          ],
        ),
      ),
    );
  }

  InputDecoration _fieldDecoration({
    required String label,
    required String hint,
    required IconData prefixIcon,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      labelStyle: const TextStyle(color: mutedText, fontSize: 13.5),
      hintStyle: const TextStyle(color: Color(0xFF94A3B8), fontSize: 13),
      prefixIcon: Icon(prefixIcon, color: primaryTeal, size: 20),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: primaryTeal, width: 1.6),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFDC2626)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDoctor = _selectedRole == StaffRole.doctor;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFFF8FAFC),
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          foregroundColor: darkText,
          title: const Text(
            'طلب حساب من الدعم الفني',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
          ),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: softTealBg,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: primaryTeal.withOpacity(0.25)),
                  ),
                  child: const Row(
                    children: [
                      Icon(
                        Icons.support_agent_rounded,
                        color: primaryTeal,
                        size: 28,
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'املأ النموذج التالي لإرسال طلبك إلى الدعم الفني. بعد الموافقة سيتم إرسال رسالة تتضمن الحساب وكلمة المرور.',
                          style: TextStyle(
                            color: darkText,
                            fontSize: 13.5,
                            height: 1.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'اختر الصفة الوظيفية',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: darkText,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: _RoleOptionCard(
                        title: 'طبيب',
                        subtitle: 'كشف ومتابعة طبية',
                        icon: Icons.medical_information_rounded,
                        selected: isDoctor,
                        onTap: () =>
                            setState(() => _selectedRole = StaffRole.doctor),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _RoleOptionCard(
                        title: 'عامل بالعيادة',
                        subtitle: 'استقبال وإدارة مواعيد',
                        icon: Icons.badge_rounded,
                        selected: !isDoctor,
                        onTap: () =>
                            setState(() => _selectedRole = StaffRole.staff),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                TextFormField(
                  controller: _nameController,
                  textInputAction: TextInputAction.next,
                  decoration: _fieldDecoration(
                    label: 'الاسم الكامل',
                    hint: 'مثال: د. أحمد منصور أو أ. سارة حسن',
                    prefixIcon: Icons.person_outline_rounded,
                  ),
                  validator: (v) => (v == null || v.trim().length < 3)
                      ? 'يرجى إدخال الاسم الكامل'
                      : null,
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  decoration: _fieldDecoration(
                    label: 'البريد الإلكتروني لاستلام بيانات الحساب',
                    hint: 'name@clinic.com',
                    prefixIcon: Icons.email_outlined,
                  ),
                  validator: (v) {
                    final text = v?.trim() ?? '';
                    if (text.isEmpty ||
                        !text.contains('@') ||
                        !text.contains('.')) {
                      return 'يرجى إدخال بريد إلكتروني صحيح';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                  textInputAction: TextInputAction.next,
                  decoration: _fieldDecoration(
                    label: 'رقم الهاتف',
                    hint: '01xxxxxxxxx',
                    prefixIcon: Icons.phone_outlined,
                  ),
                  validator: (v) => (v == null || v.trim().length < 8)
                      ? 'يرجى إدخال رقم هاتف صحيح'
                      : null,
                ),
                if (isDoctor) ...[
                  const SizedBox(height: 14),
                  DropdownButtonFormField<String>(
                    initialValue: _selectedSpecialty,
                    decoration: _fieldDecoration(
                      label: 'التخصص الطبي',
                      hint: 'اختر التخصص',
                      prefixIcon: Icons.local_hospital_outlined,
                    ),
                    items: _specialties
                        .map(
                          (spec) => DropdownMenuItem<String>(
                            value: spec,
                            child: Text(spec),
                          ),
                        )
                        .toList(),
                    onChanged: (val) =>
                        setState(() => _selectedSpecialty = val),
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _licenseController,
                    textInputAction: TextInputAction.next,
                    decoration: _fieldDecoration(
                      label: 'رقم الترخيص / القيد الطبي',
                      hint: 'أدخل رقم الترخيص المهني',
                      prefixIcon: Icons.verified_user_outlined,
                    ),
                    validator: (v) =>
                        (isDoctor && (v == null || v.trim().isEmpty))
                        ? 'يرجى إدخال رقم الترخيص الطبي'
                        : null,
                  ),
                ],
                const SizedBox(height: 14),
                TextFormField(
                  controller: _notesController,
                  maxLines: 3,
                  decoration: _fieldDecoration(
                    label: 'ملاحظات للدعم الفني (اختياري)',
                    hint: 'أي تفاصيل إضافية حول القسم أو مواعيد العمل',
                    prefixIcon: Icons.notes_rounded,
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton.icon(
                    onPressed: _isSubmitting ? null : _submitSupportRequest,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: darkTeal,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    icon: const Icon(Icons.send_rounded, size: 20),
                    label: _isSubmitting
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.4,
                              color: Colors.white,
                            ),
                          )
                        : const Text(
                            'إرسال الطلب للدعم الفني',
                            style: TextStyle(
                              fontSize: 15.5,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      'تم استلام بيانات حسابك؟',
                      style: TextStyle(color: mutedText, fontSize: 13.5),
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const StaffLoginScreen(),
                          ),
                        );
                      },
                      child: const Text(
                        'تسجيل الدخول',
                        style: TextStyle(
                          color: primaryTeal,
                          fontWeight: FontWeight.bold,
                          fontSize: 13.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RoleOptionCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _RoleOptionCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  static const primaryTeal = Color(0xFF0D9488);
  static const softTealBg = Color(0xFFE8F5F3);
  static const darkText = Color(0xFF0F172A);
  static const mutedText = Color(0xFF475569);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: selected ? softTealBg : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? primaryTeal : const Color(0xFFE2E8F0),
            width: selected ? 1.8 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: selected ? primaryTeal : mutedText, size: 24),
            const SizedBox(height: 8),
            Text(
              title,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 15,
                color: selected ? primaryTeal : darkText,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: const TextStyle(fontSize: 12, color: mutedText),
            ),
          ],
        ),
      ),
    );
  }
}
