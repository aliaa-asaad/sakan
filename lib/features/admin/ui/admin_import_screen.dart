import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/shared/widgets/app_card.dart';
import '../../../core/shared/widgets/default_button.dart';
import '../../../features/applicants/data/applicant_repository.dart';

class AdminImportScreen extends StatefulWidget {
  const AdminImportScreen({super.key});

  @override
  State<AdminImportScreen> createState() => _AdminImportScreenState();
}

class _AdminImportScreenState extends State<AdminImportScreen> {
  String? _fileName;
  String? _csvContent;
  bool _importing = false;
  int _done = 0;
  int _total = 0;
  String? _result;
  bool _error = false;

  final _repo = ApplicantRepository();

  Future<void> _pickFile() async {
    final result = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['csv'],
      withData: true,
    );
    if (result == null || result.files.isEmpty) return;
    final file = result.files.first;
    final bytes = file.bytes;
    if (bytes == null) return;
    setState(() {
      _fileName = file.name;
      _csvContent = String.fromCharCodes(bytes);
      _result = null;
      _done = 0;
      _total = 0;
    });
  }

  Future<void> _startImport() async {
    if (_csvContent == null) return;
    setState(() { _importing = true; _result = null; _error = false; });
    try {
      await for (final (done, total) in _repo.importFromCsv(_csvContent!)) {
        setState(() { _done = done; _total = total; });
      }
      setState(() { _result = 'تم استيراد $_done سجل بنجاح'; _importing = false; });
    } catch (e) {
      setState(() { _result = 'خطأ أثناء الاستيراد: $e'; _error = true; _importing = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: Text('استيراد بيانات CSV', style: GoogleFonts.cairo(fontWeight: FontWeight.w700)),
          leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => context.go('/admin/applicants')),
        ),
        body: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('تعليمات الاستيراد', style: GoogleFonts.cairo(fontSize: 18, fontWeight: FontWeight.w700)),
                        const SizedBox(height: 12),
                        _instruction('1', 'قم بتصدير بياناتك من Google Sheets كملف CSV'),
                        _instruction('2', 'يجب أن يحتوي الملف على الأعمدة: full_name, gender, age, city, phone_number'),
                        _instruction('3', 'اختياري: nationality, education_level, occupation, marital_status, has_children'),
                        _instruction('4', 'سيتم رفع البيانات دفعة دفعة (WriteBatch) لضمان الكفاءة'),
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceVariant,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Text(
                            'full_name,gender,age,city,phone_number,nationality\nمحمد العمري,male,28,الرياض,0501234567,سعودي',
                            style: GoogleFonts.sourceCodePro(fontSize: 12, color: AppColors.textSecondary),
                            textDirection: TextDirection.ltr,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  AppCard(
                    child: Column(
                      children: [
                        GestureDetector(
                          onTap: _importing ? null : _pickFile,
                          child: Container(
                            width: double.infinity,
                            height: 120,
                            decoration: BoxDecoration(
                              color: _fileName != null ? AppColors.matchedBg : AppColors.surfaceVariant,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: _fileName != null ? AppColors.matched : AppColors.border,
                                width: 2,
                                style: BorderStyle.solid,
                              ),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  _fileName != null ? Icons.check_circle : Icons.upload_file,
                                  size: 36,
                                  color: _fileName != null ? AppColors.matched : AppColors.textHint,
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  _fileName ?? 'اضغط لاختيار ملف CSV',
                                  style: GoogleFonts.cairo(
                                    color: _fileName != null ? AppColors.matched : AppColors.textHint,
                                    fontWeight: _fileName != null ? FontWeight.w600 : FontWeight.w400,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        if (_importing) ...[
                          const SizedBox(height: 16),
                          LinearProgressIndicator(
                            value: _total > 0 ? _done / _total : null,
                            backgroundColor: AppColors.border,
                            valueColor: const AlwaysStoppedAnimation(AppColors.primary),
                            borderRadius: BorderRadius.circular(8),
                            minHeight: 8,
                          ),
                          const SizedBox(height: 8),
                          Text('جارٍ رفع $_done من $_total سجل...',
                              style: GoogleFonts.cairo(fontSize: 14, color: AppColors.textSecondary)),
                        ],
                        if (_result != null) ...[
                          const SizedBox(height: 12),
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: _error ? AppColors.rejectedBg : AppColors.matchedBg,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(children: [
                              Icon(_error ? Icons.error_outline : Icons.check_circle,
                                  color: _error ? AppColors.rejected : AppColors.matched, size: 20),
                              const SizedBox(width: 8),
                              Expanded(child: Text(_result!, style: GoogleFonts.cairo(color: _error ? AppColors.rejected : AppColors.matched, fontWeight: FontWeight.w600))),
                            ]),
                          ),
                        ],
                        const SizedBox(height: 16),
                        DefaultButton(
                          label: 'بدء الاستيراد',
                          icon: Icons.cloud_upload,
                          isLoading: _importing,
                          onPressed: _csvContent != null && !_importing ? _startImport : null,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _instruction(String num, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 24, height: 24,
            decoration: BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
            child: Center(child: Text(num, style: GoogleFonts.cairo(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700))),
          ),
          const SizedBox(width: 12),
          Expanded(child: Text(text, style: GoogleFonts.cairo(fontSize: 14, color: AppColors.textSecondary))),
        ],
      ),
    );
  }
}
