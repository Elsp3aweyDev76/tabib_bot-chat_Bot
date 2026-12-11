import 'package:flutter/material.dart';
import '../core/app_theme.dart';

class DoctorFieldsSection extends StatelessWidget {
  static const specialties = [
    'الباطنة والقلب',
    'التشخيص والمتابعة',
    'الأطفال',
    'العظام',
    'الجلدية',
  ];

  final String? selectedSpecialty;
  final TextEditingController licenseController;
  final ValueChanged<String?> onSpecialtyChanged;

  const DoctorFieldsSection({
    super.key,
    required this.selectedSpecialty,
    required this.licenseController,
    required this.onSpecialtyChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: 14),
        DropdownButtonFormField<String>(
          initialValue: selectedSpecialty,
          decoration: ClinicTheme.inputDecoration(
            label: 'التخصص الطبي',
            hint: 'اختر التخصص',
            icon: Icons.local_hospital_outlined,
          ),
          items: specialties
              .map(
                (spec) =>
                    DropdownMenuItem<String>(value: spec, child: Text(spec)),
              )
              .toList(),
          onChanged: onSpecialtyChanged,
        ),
        const SizedBox(height: 14),
        TextFormField(
          controller: licenseController,
          textInputAction: TextInputAction.next,
          decoration: ClinicTheme.inputDecoration(
            label: 'رقم الترخيص / القيد الطبي',
            hint: 'أدخل رقم الترخيص المهني',
            icon: Icons.verified_user_outlined,
          ),
          validator: (v) => (v == null || v.trim().isEmpty)
              ? 'يرجى إدخال رقم الترخيص الطبي'
              : null,
        ),
      ],
    );
  }
}
