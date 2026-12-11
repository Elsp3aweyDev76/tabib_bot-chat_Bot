import 'package:flutter/material.dart';
import '../core/app_theme.dart';
import '../core/clinic_app_controller.dart';
import '../models/staff_request.dart';
import '../models/user_account.dart';
import '../widgets/doctor_fields_section.dart';
import '../widgets/role_option_card.dart';
import 'staff_login_screen.dart';

class StaffRegisterScreen extends StatefulWidget {
  const StaffRegisterScreen({super.key});

  @override
  State<StaffRegisterScreen> createState() => _StaffRegisterScreenState();
}

class _StaffRegisterScreenState extends State<StaffRegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _licenseController = TextEditingController();
  final _notesController = TextEditingController();

  StaffRole _selectedRole = StaffRole.doctor;
  String? _selectedSpecialty = DoctorFieldsSection.specialties.first;
  bool _isSubmitting = false;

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
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _isSubmitting = true);
    final isDoctor = _selectedRole == StaffRole.doctor;

    final request = await ClinicAppController.instance.submitSupportRequest(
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
            'مرحباً ${request.fullName}، تم استلام طلبك بنجاح وهو بانتظار مراجعة الدعم الفني.\n\n'
            'بمجرد الموافقة على الطلب، سيتم إرسال رسالة تحتوي على بيانات الحساب وكلمة المرور إلى (${request.email}).',
            style: const TextStyle(height: 1.6, fontSize: 14),
          ),
          actions: [
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: ClinicColors.primaryTeal,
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

  @override
  Widget build(BuildContext context) {
    final isDoctor = _selectedRole == StaffRole.doctor;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: ClinicColors.scaffoldBg,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          foregroundColor: ClinicColors.darkText,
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
                    color: ClinicColors.softTealBg,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: ClinicColors.primaryTeal.withValues(alpha: 0.25),
                    ),
                  ),
                  child: const Row(
                    children: [
                      Icon(
                        Icons.support_agent_rounded,
                        color: ClinicColors.primaryTeal,
                        size: 28,
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'املأ النموذج التالي لإرسال طلبك إلى الدعم الفني. بعد الموافقة سيتم إرسال رسالة تتضمن الحساب وكلمة المرور.',
                          style: TextStyle(
                            color: ClinicColors.darkText,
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
                    color: ClinicColors.darkText,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: RoleOptionCard(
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
                      child: RoleOptionCard(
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
                  decoration: ClinicTheme.inputDecoration(
                    label: 'الاسم الكامل',
                    hint: 'مثال: د. أحمد منصور أو أ. سارة حسن',
                    icon: Icons.person_outline_rounded,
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
                  decoration: ClinicTheme.inputDecoration(
                    label: 'البريد الإلكتروني لاستلام بيانات الحساب',
                    hint: 'name@clinic.com',
                    icon: Icons.email_outlined,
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
                  decoration: ClinicTheme.inputDecoration(
                    label: 'رقم الهاتف',
                    hint: '01xxxxxxxxx',
                    icon: Icons.phone_outlined,
                  ),
                  validator: (v) => (v == null || v.trim().length < 8)
                      ? 'يرجى إدخال رقم هاتف صحيح'
                      : null,
                ),
                if (isDoctor)
                  DoctorFieldsSection(
                    selectedSpecialty: _selectedSpecialty,
                    licenseController: _licenseController,
                    onSpecialtyChanged: (val) =>
                        setState(() => _selectedSpecialty = val),
                  ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _notesController,
                  maxLines: 3,
                  decoration: ClinicTheme.inputDecoration(
                    label: 'ملاحظات للدعم الفني (اختياري)',
                    hint: 'أي تفاصيل إضافية حول القسم أو مواعيد العمل',
                    icon: Icons.notes_rounded,
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton.icon(
                    onPressed: _isSubmitting ? null : _submitSupportRequest,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: ClinicColors.darkTeal,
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
                      style: TextStyle(
                        color: ClinicColors.mutedText,
                        fontSize: 13.5,
                      ),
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
                          color: ClinicColors.primaryTeal,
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
