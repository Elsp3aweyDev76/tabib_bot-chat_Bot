import 'package:flutter/material.dart';
import '../core/app_theme.dart';
import '../core/clinic_app_controller.dart';
import '../models/user_account.dart';
import 'staff_register_screen.dart';
import 'support_requests_screen.dart';

class StaffLoginScreen extends StatefulWidget {
  final ValueChanged<UserAccount>? onLoginSuccess;

  const StaffLoginScreen({super.key, this.onLoginSuccess});

  @override
  State<StaffLoginScreen> createState() => _StaffLoginScreenState();
}

class _StaffLoginScreenState extends State<StaffLoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _obscurePassword = true;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  String _roleLabel(UserRole role) => switch (role) {
    UserRole.doctor => 'طبيب',
    UserRole.staff => 'عامل بالعيادة',
    UserRole.patient => 'مستخدم',
  };

  void _showSnack(String msg, {required bool isError}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: isError
            ? ClinicColors.dangerRed
            : ClinicColors.darkTeal,
        behavior: SnackBarBehavior.floating,
        content: Text(msg, style: const TextStyle(color: Colors.white)),
      ),
    );
  }

  Future<void> _submitLogin() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _isSubmitting = true);

    final account = await ClinicAppController.instance.login(
      email: _emailController.text,
      plainPassword: _passwordController.text,
    );

    if (!mounted) return;
    setState(() => _isSubmitting = false);

    if (account == null) {
      _showSnack('البريد الإلكتروني أو كلمة المرور غير صحيحة.', isError: true);
      return;
    }

    _showSnack(
      'مرحباً ${account.fullName} (${_roleLabel(account.role)}) — تم تسجيل الدخول بنجاح.',
      isError: false,
    );
    widget.onLoginSuccess?.call(account);
    Navigator.pop(context, account);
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
            'تسجيل دخول طاقم العيادة',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
          ),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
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
                        Icons.login_rounded,
                        color: ClinicColors.primaryTeal,
                        size: 28,
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'سجّل دخولك بحسابك المسجل في العيادة للوصول إلى أدوات الطبيب أو فريق العمل.',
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
                const SizedBox(height: 22),
                TextFormField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  decoration: ClinicTheme.inputDecoration(
                    label: 'البريد الإلكتروني',
                    hint: 'name@clinic.com',
                    icon: Icons.email_outlined,
                  ),
                  validator: (v) {
                    final t = v?.trim() ?? '';
                    if (t.isEmpty || !t.contains('@') || !t.contains('.')) {
                      return 'يرجى إدخال بريد إلكتروني صحيح';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _passwordController,
                  obscureText: _obscurePassword,
                  textInputAction: TextInputAction.done,
                  onFieldSubmitted: (_) => _submitLogin(),
                  decoration: ClinicTheme.inputDecoration(
                    label: 'كلمة المرور',
                    hint: 'أدخل كلمة المرور',
                    icon: Icons.lock_outline_rounded,
                    suffix: IconButton(
                      onPressed: () =>
                          setState(() => _obscurePassword = !_obscurePassword),
                      icon: Icon(
                        _obscurePassword
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                        color: ClinicColors.mutedText,
                        size: 20,
                      ),
                    ),
                  ),
                  validator: (v) => (v == null || v.isEmpty)
                      ? 'يرجى إدخال كلمة المرور'
                      : null,
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: _isSubmitting ? null : _submitLogin,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: ClinicColors.primaryTeal,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: _isSubmitting
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.4,
                              color: Colors.white,
                            ),
                          )
                        : const Text(
                            'تسجيل الدخول',
                            style: TextStyle(
                              fontSize: 15.5,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      'ليس لديك حساب بعد؟',
                      style: TextStyle(
                        color: ClinicColors.mutedText,
                        fontSize: 13.5,
                      ),
                    ),
                    TextButton(
                      onPressed: () => Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const StaffRegisterScreen(),
                        ),
                      ),
                      child: const Text(
                        'اطلب حساباً من الدعم الفني',
                        style: TextStyle(
                          color: ClinicColors.primaryTeal,
                          fontWeight: FontWeight.bold,
                          fontSize: 13.5,
                        ),
                      ),
                    ),
                  ],
                ),
                TextButton.icon(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const SupportRequestsScreen(),
                    ),
                  ),
                  icon: const Icon(
                    Icons.admin_panel_settings_outlined,
                    size: 18,
                    color: ClinicColors.darkTeal,
                  ),
                  label: const Text(
                    'مراجعة طلبات انضمام الطاقم (الدعم الفني)',
                    style: TextStyle(
                      color: ClinicColors.darkTeal,
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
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
