import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/shared/widgets/app_card.dart';
import '../../../core/shared/widgets/default_button.dart';
import '../../../core/shared/widgets/default_field.dart';
import '../../../core/theme/app_colors.dart';
import '../../applicants/data/applicant_model.dart';
import '../../applicants/data/applicant_repository.dart';

class RegisterScreen extends StatefulWidget {
  final String gender;
  const RegisterScreen({super.key, required this.gender});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  int _step = 0;
  bool _submitting = false;
  String? _trackingCode;

  final _fullNameCtrl = TextEditingController();
  final _ageCtrl = TextEditingController();
  final _occupationCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _aboutCtrl = TextEditingController();
  final _prefsCtrl = TextEditingController();

  String _nationality = 'سعودي';
  String _city = 'الرياض';
  String _education = 'بكالوريوس';
  String _maritalStatus = 'أعزب / عزباء';
  bool _hasChildren = false;

  final _repo = ApplicantRepository();

  static const _steps = [
    'البيانات الأساسية',
    'التعليم والعمل',
    'الحالة الاجتماعية',
    'نبذة وتفضيلات'
  ];

  bool get _canNext {
    if (_step == 0)
      return _fullNameCtrl.text.isNotEmpty && _ageCtrl.text.isNotEmpty;
    if (_step == 1) return _occupationCtrl.text.isNotEmpty;
    if (_step == 2) return _phoneCtrl.text.isNotEmpty;
    return true;
  }

  Future<void> _submit() async {
    setState(() => _submitting = true);
    try {
      final code = ApplicantModel.generateTrackingCode();
      final applicant = ApplicantModel(
        id: '',
        trackingCode: code,
        gender: widget.gender,
        fullName: _fullNameCtrl.text.trim(),
        age: int.tryParse(_ageCtrl.text) ?? 0,
        city: _city,
        nationality: _nationality,
        educationLevel: _education,
        occupation: _occupationCtrl.text.trim(),
        maritalStatus: _maritalStatus,
        hasChildren: _hasChildren,
        phoneNumber: _phoneCtrl.text.trim(),
        aboutMe: _aboutCtrl.text.trim().isEmpty ? null : _aboutCtrl.text.trim(),
        partnerPreferences:
            _prefsCtrl.text.trim().isEmpty ? null : _prefsCtrl.text.trim(),
        status: 'pending',
        createdAt: DateTime.now(),
      );
      await _repo.createApplicant(applicant);
      setState(() {
        _trackingCode = code;
        _submitting = false;
      });
    } catch (e) {
      setState(() => _submitting = false);
      if (mounted)
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('حدث خطأ: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_trackingCode != null) return _SuccessView(code: _trackingCode!);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: Text(
              widget.gender == 'male' ? 'تسجيل الشباب' : 'تسجيل الفتيات',
              style: GoogleFonts.cairo(fontWeight: FontWeight.w700)),
          leading: IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () => context.go('/')),
        ),
        body: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: Column(
                children: [
                  // Step indicator
                  Row(
                    children: List.generate(_steps.length, (i) {
                      final isActive = i == _step;
                      final isDone = i < _step;
                      return Expanded(
                        child: Row(children: [
                          Column(children: [
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                color: isDone
                                    ? AppColors.matched
                                    : isActive
                                        ? AppColors.primary
                                        : AppColors.border,
                                shape: BoxShape.circle,
                              ),
                              child: Center(
                                  child: isDone
                                      ? const Icon(Icons.check,
                                          color: Colors.white, size: 18)
                                      : Text('${i + 1}',
                                          style: GoogleFonts.cairo(
                                              color: isActive
                                                  ? Colors.white
                                                  : AppColors.textHint,
                                              fontWeight: FontWeight.w700))),
                            ),
                            const SizedBox(height: 4),
                            Text(_steps[i],
                                style: GoogleFonts.cairo(
                                    fontSize: 10,
                                    color: isActive
                                        ? AppColors.primary
                                        : AppColors.textHint)),
                          ]),
                          if (i < _steps.length - 1)
                            Expanded(
                                child: Container(
                                    height: 2,
                                    margin: const EdgeInsets.only(bottom: 20),
                                    color: isDone
                                        ? AppColors.matched
                                        : AppColors.border)),
                        ]),
                      );
                    }),
                  ),
                  const SizedBox(height: 24),
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(_steps[_step],
                            style: GoogleFonts.cairo(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                color: AppColors.primary)),
                        const Divider(height: 24),
                        _buildStep(),
                        const SizedBox(height: 24),
                        Row(children: [
                          if (_step > 0)
                            DefaultButton(
                                label: 'السابق',
                                isOutlined: true,
                                isFullWidth: false,
                                onPressed: () => setState(() => _step--)),
                          const Spacer(),
                          if (_step < _steps.length - 1)
                            DefaultButton(
                                label: 'التالي',
                                isFullWidth: false,
                                onPressed: _canNext
                                    ? () => setState(() => _step++)
                                    : null)
                          else
                            DefaultButton(
                                label: 'إرسال الطلب',
                                isFullWidth: false,
                                isLoading: _submitting,
                                onPressed: _canNext ? _submit : null),
                        ]),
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

  Widget _buildStep() {
    switch (_step) {
      case 0:
        return Wrap(spacing: 16, runSpacing: 16, children: [
          SizedBox(
              width: double.infinity,
              child: DefaultField(
                  label: 'الاسم الكامل *',
                  hint: 'أدخل اسمك الكامل',
                  controller: _fullNameCtrl)),
          SizedBox(
              width: 200,
              child: DefaultField(
                  label: 'العمر *',
                  hint: '25',
                  controller: _ageCtrl,
                  keyboardType: TextInputType.number)),
          _dropdownField(
              'الجنسية *',
              _nationality,
              [
                'سعودي',
                'إماراتي',
                'كويتي',
                'قطري',
                'بحريني',
                'عماني',
                'يمني',
                'مصري',
                'سوري',
                'أردني',
                'عراقي',
                'أخرى'
              ],
              (v) => setState(() => _nationality = v!)),
          _dropdownField(
              'المدينة *',
              _city,
              [
                'الرياض',
                'جدة',
                'مكة المكرمة',
                'المدينة المنورة',
                'الدمام',
                'الخبر',
                'الطائف',
                'تبوك',
                'القصيم',
                'أبها',
                'أخرى'
              ],
              (v) => setState(() => _city = v!)),
        ]);
      case 1:
        return Wrap(spacing: 16, runSpacing: 16, children: [
          _dropdownField(
              'المستوى التعليمي *',
              _education,
              [
                'ابتدائي',
                'متوسط',
                'ثانوي',
                'دبلوم',
                'بكالوريوس',
                'ماجستير',
                'دكتوراه'
              ],
              (v) => setState(() => _education = v!)),
          SizedBox(
              width: double.infinity,
              child: DefaultField(
                  label: 'المهنة *',
                  hint: 'مثال: معلم، مهندس، طبيب...',
                  controller: _occupationCtrl)),
        ]);
      case 2:
        return Wrap(spacing: 16, runSpacing: 16, children: [
          _dropdownField(
              'الحالة الاجتماعية *',
              _maritalStatus,
              ['أعزب / عزباء', 'مطلق / مطلقة', 'أرمل / أرملة'],
              (v) => setState(() => _maritalStatus = v!)),
          _dropdownField('لديك أطفال؟', _hasChildren ? 'نعم' : 'لا',
              ['لا', 'نعم'], (v) => setState(() => _hasChildren = v == 'نعم')),
          SizedBox(
              width: double.infinity,
              child: DefaultField(
                  label: 'رقم واتساب *',
                  hint: '05xxxxxxxx',
                  controller: _phoneCtrl,
                  keyboardType: TextInputType.phone)),
        ]);
      default:
        return Column(children: [
          DefaultField(
              label: 'نبذة مختصرة عنك (اختياري)',
              hint: 'اكتب عن نفسك...',
              controller: _aboutCtrl,
              maxLines: 4),
          const SizedBox(height: 16),
          DefaultField(
              label: 'تفضيلات الشريك (اختياري)',
              hint: 'صف الشريك المناسب...',
              controller: _prefsCtrl,
              maxLines: 4),
        ]);
    }
  }

  Widget _dropdownField(String label, String value, List<String> options,
      void Function(String?) onChanged) {
    return SizedBox(
      width: 260,
      child: DefaultDropdown<String>(
        label: label,
        value: value,
        items: options
            .map((o) => DropdownMenuItem(
                value: o,
                child: Text(o, style: GoogleFonts.cairo(fontSize: 14))))
            .toList(),
        onChanged: onChanged,
      ),
    );
  }
}

class _SuccessView extends StatelessWidget {
  final String code;
  const _SuccessView({required this.code});

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: AppCard(
                child: Column(children: [
                  const Icon(Icons.check_circle,
                      size: 80, color: AppColors.matched),
                  const SizedBox(height: 16),
                  Text('تم التسجيل بنجاح',
                      style: GoogleFonts.cairo(
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary)),
                  const SizedBox(height: 8),
                  Text(
                      'شكراً لتسجيلك في منصة سكن، سيتم التواصل معك قريباً بإذن الله',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.cairo(
                          fontSize: 15,
                          color: AppColors.textSecondary,
                          height: 1.6)),
                  const SizedBox(height: 24),
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                        color: AppColors.surfaceVariant,
                        borderRadius: BorderRadius.circular(16)),
                    child: Column(children: [
                      Text('رمز التتبع الخاص بك',
                          style: GoogleFonts.cairo(
                              fontSize: 13, color: AppColors.textHint)),
                      const SizedBox(height: 8),
                      Text(code,
                          style: GoogleFonts.sourceCodePro(
                              fontSize: 28,
                              fontWeight: FontWeight.w800,
                              color: AppColors.primary,
                              letterSpacing: 2)),
                      const SizedBox(height: 4),
                      Text('احتفظ بهذا الرمز لمتابعة طلبك',
                          style: GoogleFonts.cairo(
                              fontSize: 12, color: AppColors.textHint)),
                    ]),
                  ),
                  const SizedBox(height: 20),
                  DefaultButton(
                      label: 'متابعة حالة الطلب',
                      icon: Icons.track_changes,
                      onPressed: () => context.go('/track')),
                  const SizedBox(height: 12),
                  DefaultButton(
                      label: 'العودة للرئيسية',
                      isOutlined: true,
                      onPressed: () => context.go('/')),
                ]),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
