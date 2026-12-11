import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../core/app_theme.dart';
import '../models/clinic_content.dart';
import '../services/media_storage_service.dart';

class PublishNewsDialog extends StatefulWidget {
  const PublishNewsDialog({super.key});

  static Future<ClinicNewsItem?> show(BuildContext context) {
    return showDialog<ClinicNewsItem>(
      context: context,
      builder: (_) => const PublishNewsDialog(),
    );
  }

  @override
  State<PublishNewsDialog> createState() => _PublishNewsDialogState();
}

class _PublishNewsDialogState extends State<PublishNewsDialog> {
  final _formKey = GlobalKey<FormState>();
  final _picker = ImagePicker();

  final _titleController = TextEditingController();
  final _labelController = TextEditingController(text: 'أخبار العيادة');
  final _summaryController = TextEditingController();
  final _detailsController = TextEditingController();

  String? _imagePath;
  bool _isSaving = false;

  @override
  void dispose() {
    _titleController.dispose();
    _labelController.dispose();
    _summaryController.dispose();
    _detailsController.dispose();
    super.dispose();
  }

  bool get _hasValidImage {
    if (_imagePath == null || _imagePath!.trim().isEmpty) return false;
    return File(_imagePath!).existsSync();
  }

  Future<void> _pickImage() async {
    final file = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );
    if (file != null && mounted) {
      setState(() => _imagePath = file.path);
    }
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false) || _isSaving) return;

    setState(() => _isSaving = true);

    String? finalImagePath = _imagePath;
    if (_hasValidImage) {
      finalImagePath = await MediaStorageService.persistImage(_imagePath!);
    }

    if (!mounted) return;
    Navigator.pop(
      context,
      ClinicNewsItem(
        title: _titleController.text.trim(),
        dateLabel: _labelController.text.trim(),
        summary: _summaryController.text.trim(),
        fullDetails: _detailsController.text.trim(),
        icon: Icons.campaign_rounded,
        imagePath: finalImagePath,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: AlertDialog(
        title: const Text(
          'نشر خبر جديد',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        content: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextFormField(
                  controller: _titleController,
                  decoration: const InputDecoration(
                    labelText: 'عنوان الخبر',
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'أدخل العنوان' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _labelController,
                  decoration: const InputDecoration(
                    labelText: 'التصنيف (مثال: تقدم طبي)',
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'أدخل التصنيف' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _summaryController,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'ملخص قصير',
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'أدخل الملخص' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _detailsController,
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
                _buildImagePickerRow(),
                if (_hasValidImage) ...[
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.file(
                      File(_imagePath!),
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
            onPressed: _isSaving ? null : () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: ClinicColors.primaryTeal,
              foregroundColor: Colors.white,
            ),
            onPressed: _submit,
            child: _isSaving
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Text('نشر'),
          ),
        ],
      ),
    );
  }

  Widget _buildImagePickerRow() {
    return Row(
      children: [
        OutlinedButton.icon(
          onPressed: _isSaving ? null : _pickImage,
          icon: const Icon(
            Icons.image_outlined,
            color: ClinicColors.primaryTeal,
          ),
          label: Text(
            _imagePath == null ? 'إضافة صورة' : 'تغيير الصورة',
            style: const TextStyle(color: ClinicColors.darkText),
          ),
        ),
        if (_imagePath != null) ...[
          const SizedBox(width: 8),
          IconButton(
            tooltip: 'إزالة الصورة',
            onPressed: _isSaving
                ? null
                : () => setState(() => _imagePath = null),
            icon: const Icon(
              Icons.delete_outline_rounded,
              color: ClinicColors.dangerRed,
            ),
          ),
        ],
      ],
    );
  }
}
