import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/shared/widgets/app_card.dart';
import '../../../core/shared/widgets/default_button.dart';
import '../../../core/shared/widgets/status_badge.dart';
import '../../applicants/data/applicant_model.dart';
import '../../applicants/data/applicant_repository.dart';

class TrackScreen extends StatefulWidget {
  const TrackScreen({super.key});

  @override
  State<TrackScreen> createState() => _TrackScreenState();
}

class _TrackScreenState extends State<TrackScreen> {
  final _codeCtrl = TextEditingController();
  bool _loading = false;
  ApplicantModel? _applicant;
  String? _error;
  final _repo = ApplicantRepository();

  Future<void> _search() async {
    final code = _codeCtrl.text.trim().toUpperCase();
    if (code.isEmpty) return;
    setState(() { _loading = true; _error = null; _applicant = null; });
    final result = await _repo.getByTrackingCode(code);
    setState(() {
      _loading = false;
      if (result == null) _error = 'لم يتم العثور على هذا الرمز. تأكد من صحة الرمز وحاول مجدداً.';
      else _applicant = result;
    });
  }

  static const _statusOrder = ['pending', 'reviewing', 'matched'];
  static const _statusLabels = {
    'pending': ('تم الاستلام', 'تم استلام طلبك وسيُراجع قريباً'),
    'reviewing': ('قيد المراجعة', 'فريقنا يراجع بياناتك بعناية'),
    'matched': ('تم التوافق', 'وجدنا لك توافقاً مناسباً، سيتم التواصل معك'),
  };

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: Text('متابعة حالة الطلب', style: GoogleFonts.cairo(fontWeight: FontWeight.w700)),
        ),
        body: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Column(
                children: [
                  AppCard(
                    child: Column(
                      children: [
                        Text('أدخل رمز التتبع', style: GoogleFonts.cairo(fontSize: 18, fontWeight: FontWeight.w700)),
                        const SizedBox(height: 16),
                        TextField(
                          controller: _codeCtrl,
                          textDirection: TextDirection.ltr,
                          textAlign: TextAlign.center,
                          style: GoogleFonts.sourceCodePro(fontSize: 20, fontWeight: FontWeight.w700, letterSpacing: 2),
                          decoration: InputDecoration(
                            hintText: 'SKN-XXXXXXXX',
                            hintStyle: GoogleFonts.sourceCodePro(fontSize: 18, color: AppColors.textHint),
                          ),
                          onSubmitted: (_) => _search(),
                        ),
                        const SizedBox(height: 16),
                        DefaultButton(label: 'بحث', icon: Icons.search, isLoading: _loading, onPressed: _search),
                      ],
                    ),
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 16),
                    AppCard(
                      color: AppColors.rejectedBg,
                      hasBorder: false,
                      child: Row(children: [
                        const Icon(Icons.error_outline, color: AppColors.rejected),
                        const SizedBox(width: 12),
                        Expanded(child: Text(_error!, style: GoogleFonts.cairo(color: AppColors.rejected))),
                      ]),
                    ),
                  ],
                  if (_applicant != null) ...[
                    const SizedBox(height: 20),
                    AppCard(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Row(children: [
                          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text(_applicant!.fullName, style: GoogleFonts.cairo(fontSize: 22, fontWeight: FontWeight.w700)),
                            const SizedBox(height: 4),
                            Text('رمز التتبع: ${_applicant!.trackingCode}',
                                style: GoogleFonts.sourceCodePro(fontSize: 13, color: AppColors.textHint)),
                          ])),
                          StatusBadge(status: _applicant!.status),
                        ]),
                        const Divider(height: 32),
                        // Timeline
                        ...List.generate(_statusOrder.length, (i) {
                          final key = _statusOrder[i];
                          final currentIdx = _statusOrder.indexOf(_applicant!.status);
                          final isDone = i <= currentIdx;
                          final isCurrent = i == currentIdx;
                          final (label, desc) = _statusLabels[key]!;
                          return Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Column(children: [
                                AnimatedContainer(
                                  duration: const Duration(milliseconds: 300),
                                  width: 36, height: 36,
                                  decoration: BoxDecoration(
                                    color: isDone ? AppColors.primary : AppColors.border,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(isDone ? Icons.check : Icons.circle_outlined, color: Colors.white, size: 18),
                                ),
                                if (i < _statusOrder.length - 1)
                                  Container(width: 2, height: 40, color: isDone ? AppColors.primary : AppColors.border),
                              ]),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.only(top: 6, bottom: 24),
                                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                    Text(label, style: GoogleFonts.cairo(fontSize: 15, fontWeight: FontWeight.w600, color: isDone ? AppColors.textPrimary : AppColors.textHint)),
                                    if (isCurrent) ...[
                                      const SizedBox(height: 4),
                                      Text(desc, style: GoogleFonts.cairo(fontSize: 13, color: AppColors.textSecondary)),
                                    ],
                                  ]),
                                ),
                              ),
                            ],
                          );
                        }),
                        Text(
                          'تاريخ التسجيل: ${_formatDate(_applicant!.createdAt)}',
                          style: GoogleFonts.cairo(fontSize: 12, color: AppColors.textHint),
                        ),
                      ]),
                    ),
                    if (_applicant!.status == 'matched') ...[
                      const SizedBox(height: 16),
                      AppCard(
                        color: AppColors.matchedBg,
                        hasBorder: false,
                        child: Row(children: [
                          const Icon(Icons.favorite, color: AppColors.matched, size: 32),
                          const SizedBox(width: 16),
                          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text('بارك الله لكم', style: GoogleFonts.cairo(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.matched)),
                            Text('سيتواصل معك فريق سكن قريباً لاستكمال الإجراءات', style: GoogleFonts.cairo(fontSize: 14, color: AppColors.matched)),
                          ])),
                        ]),
                      ),
                    ],
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  String _formatDate(DateTime d) {
    return '${d.day}/${d.month}/${d.year}';
  }
}
