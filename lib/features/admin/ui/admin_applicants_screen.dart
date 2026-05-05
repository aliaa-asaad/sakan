import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/shared/widgets/app_card.dart';
import '../../../core/shared/widgets/default_button.dart';
import '../../../core/shared/widgets/shimmer_card.dart';
import '../../../core/shared/widgets/status_badge.dart';
import '../../../core/theme/app_colors.dart';
import '../../../features/applicants/data/applicant_model.dart';
import '../../../features/applicants/data/applicant_repository.dart';
import '../cubit/applicants_cubit.dart';

class AdminApplicantsScreen extends StatelessWidget {
  const AdminApplicantsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ApplicantsCubit(ApplicantRepository())..setFilters(),
      child: const _ApplicantsView(),
    );
  }
}

class _ApplicantsView extends StatefulWidget {
  const _ApplicantsView();
  @override
  State<_ApplicantsView> createState() => _ApplicantsViewState();
}

class _ApplicantsViewState extends State<_ApplicantsView> {
  String _gender = 'all';
  String _status = 'all';
  final _searchCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollCtrl.addListener(_onScroll);
  }

  void _onScroll() {
    if (_scrollCtrl.position.pixels >=
        _scrollCtrl.position.maxScrollExtent - 200) {
      context.read<ApplicantsCubit>().loadMore();
    }
  }

  void _applyFilters() {
    context.read<ApplicantsCubit>().setFilters(
          gender: _gender == 'all' ? null : _gender,
          status: _status == 'all' ? null : _status,
          search:
              _searchCtrl.text.trim().isEmpty ? null : _searchCtrl.text.trim(),
        );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: Text('إدارة المتقدمين',
              style: GoogleFonts.cairo(fontWeight: FontWeight.w700)),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => context.go('/admin'),
          ),
        ),
        body: Column(
          children: [
            // Filter bar
            Container(
              color: AppColors.surface,
              padding: const EdgeInsets.all(16),
              child: Wrap(
                spacing: 12,
                runSpacing: 12,
                alignment: WrapAlignment.start,
                children: [
                  SizedBox(
                    width: 220,
                    child: TextField(
                      controller: _searchCtrl,
                      textDirection: TextDirection.rtl,
                      style: GoogleFonts.cairo(fontSize: 14),
                      decoration: InputDecoration(
                        hintText: 'بحث بالاسم...',
                        hintStyle: GoogleFonts.cairo(fontSize: 14),
                        prefixIcon: const Icon(Icons.search),
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 10),
                        isDense: true,
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12)),
                        enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide:
                                const BorderSide(color: AppColors.border)),
                      ),
                      onSubmitted: (_) => _applyFilters(),
                    ),
                  ),
                  _filterDropdown(
                      'الجنس',
                      _gender,
                      {'all': 'الكل', 'male': 'ذكر', 'female': 'أنثى'},
                      (v) => setState(() {
                            _gender = v!;
                            _applyFilters();
                          })),
                  _filterDropdown(
                      'الحالة',
                      _status,
                      {
                        'all': 'الكل',
                        'pending': 'انتظار',
                        'reviewing': 'مراجعة',
                        'matched': 'توافق',
                        'rejected': 'مرفوض'
                      },
                      (v) => setState(() {
                            _status = v!;
                            _applyFilters();
                          })),
                  ElevatedButton.icon(
                    onPressed: _applyFilters,
                    icon: const Icon(Icons.search, size: 18),
                    label: Text('بحث', style: GoogleFonts.cairo()),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 10),
                    ),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => context.go('/admin/import'),
                    icon: const Icon(Icons.upload_file, size: 18),
                    label: Text('استيراد CSV', style: GoogleFonts.cairo()),
                    style: OutlinedButton.styleFrom(
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 10),
                    ),
                  ),
                ],
              ),
            ),
            // List
            Expanded(
              child: BlocBuilder<ApplicantsCubit, ApplicantsState>(
                builder: (ctx, state) {
                  if (state is ApplicantsLoading)
                    return const Padding(
                        padding: EdgeInsets.all(24),
                        child: ShimmerList(count: 8));
                  if (state is ApplicantsError)
                    return Center(child: Text(state.message));
                  if (state is ApplicantsLoaded ||
                      state is ApplicantsLoadingMore) {
                    final applicants = state is ApplicantsLoaded
                        ? state.applicants
                        : (state as ApplicantsLoadingMore).applicants;
                    if (applicants.isEmpty)
                      return Center(
                          child: Text('لا توجد نتائج',
                              style: GoogleFonts.cairo(
                                  color: AppColors.textHint)));
                    return ListView.separated(
                      controller: _scrollCtrl,
                      padding: const EdgeInsets.all(16),
                      itemCount: applicants.length +
                          (state is ApplicantsLoadingMore ? 1 : 0),
                      separatorBuilder: (_, __) => const SizedBox(height: 8),
                      itemBuilder: (ctx, i) {
                        if (i == applicants.length)
                          return const Padding(
                              padding: EdgeInsets.all(16),
                              child:
                                  Center(child: CircularProgressIndicator()));
                        return _ApplicantTile(applicant: applicants[i]);
                      },
                    );
                  }
                  return const SizedBox();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _filterDropdown(String label, String value, Map<String, String> items,
      void Function(String?) onChanged) {
    return SizedBox(
      width: 140,
      child: DropdownButtonFormField<String>(
        initialValue: value,
        isDense: true,
        decoration: InputDecoration(
          labelText: label,
          labelStyle: GoogleFonts.cairo(fontSize: 13),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.border)),
        ),
        style: GoogleFonts.cairo(fontSize: 14, color: AppColors.textPrimary),
        dropdownColor: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        items: items.entries
            .map((e) => DropdownMenuItem(
                value: e.key,
                child: Text(e.value, style: GoogleFonts.cairo(fontSize: 14))))
            .toList(),
        onChanged: onChanged,
      ),
    );
  }
}

class _ApplicantTile extends StatelessWidget {
  final ApplicantModel applicant;
  const _ApplicantTile({required this.applicant});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      onTap: () => _showDetail(context),
      child: Row(
        children: [
          CircleAvatar(
            radius: 24,
            backgroundColor: applicant.gender == 'male'
                ? const Color(0xFFDDEAFE)
                : const Color(0xFFFCE4F3),
            child: Icon(
              applicant.gender == 'male' ? Icons.man : Icons.woman,
              color: applicant.gender == 'male'
                  ? AppColors.reviewing
                  : AppColors.accent,
              size: 28,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(applicant.fullName,
                    style: GoogleFonts.cairo(
                        fontSize: 15, fontWeight: FontWeight.w600)),
                const SizedBox(height: 2),
                Text(
                    '${applicant.age} سنة  •  ${applicant.city}  •  ${applicant.occupation}',
                    style: GoogleFonts.cairo(
                        fontSize: 12, color: AppColors.textSecondary)),
              ],
            ),
          ),
          StatusBadge(status: applicant.status),
          const SizedBox(width: 12),
          IconButton(
            icon: const Icon(Icons.chat, color: Color(0xFF25D366), size: 22),
            tooltip: 'واتساب',
            onPressed: () => _openWhatsApp(applicant.phoneNumber),
          ),
        ],
      ),
    );
  }

  void _openWhatsApp(String phone) async {
    final number = phone.replaceAll(RegExp(r'\D'), '');
    final uri = Uri.parse('https://wa.me/$number');
    if (await canLaunchUrl(uri)) await launchUrl(uri);
  }

  void _showDetail(BuildContext context) {
    showDialog(
        context: context,
        builder: (_) => _ApplicantDialog(
            applicant: applicant, cubit: context.read<ApplicantsCubit>()));
  }
}

class _ApplicantDialog extends StatefulWidget {
  final ApplicantModel applicant;
  final ApplicantsCubit cubit;
  const _ApplicantDialog({required this.applicant, required this.cubit});
  @override
  State<_ApplicantDialog> createState() => _ApplicantDialogState();
}

class _ApplicantDialogState extends State<_ApplicantDialog> {
  late String _status;
  final _notesCtrl = TextEditingController();
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _status = widget.applicant.status;
    _notesCtrl.text = widget.applicant.adminNotes ?? '';
  }

  @override
  Widget build(BuildContext context) {
    final a = widget.applicant;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        contentPadding: const EdgeInsets.all(24),
        content: SizedBox(
          width: 500,
          child: SingleChildScrollView(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(a.fullName,
                  style: GoogleFonts.cairo(
                      fontSize: 20, fontWeight: FontWeight.w700)),
              const SizedBox(height: 4),
              Text(a.trackingCode,
                  style: GoogleFonts.cairo(
                    fontSize: 13,
                    color: AppColors.textHint,
                  )),
              const Divider(height: 24),
              Wrap(spacing: 16, runSpacing: 8, children: [
                _info('الجنس', a.gender == 'male' ? 'ذكر' : 'أنثى'),
                _info('العمر', '${a.age} سنة'),
                _info('المدينة', a.city),
                _info('الجنسية', a.nationality),
                _info('التعليم', a.educationLevel),
                _info('المهنة', a.occupation),
                _info('الحالة', a.maritalStatus),
                _info('أطفال', a.hasChildren ? 'نعم' : 'لا'),
              ]),
              const SizedBox(height: 16),
              if (a.aboutMe != null) ...[
                Text('نبذة:',
                    style: GoogleFonts.cairo(
                        fontWeight: FontWeight.w600, fontSize: 13)),
                const SizedBox(height: 4),
                Text(a.aboutMe!,
                    style: GoogleFonts.cairo(
                        fontSize: 13, color: AppColors.textSecondary)),
                const SizedBox(height: 12),
              ],
              const Divider(),
              const SizedBox(height: 12),
              Text('تغيير الحالة',
                  style: GoogleFonts.cairo(fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                initialValue: _status,
                decoration: InputDecoration(
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12))),
                style: GoogleFonts.cairo(
                    fontSize: 14, color: AppColors.textPrimary),
                dropdownColor: AppColors.surface,
                borderRadius: BorderRadius.circular(12),
                items: const [
                  DropdownMenuItem(
                      value: 'pending', child: Text('قيد الانتظار')),
                  DropdownMenuItem(
                      value: 'reviewing', child: Text('قيد المراجعة')),
                  DropdownMenuItem(value: 'matched', child: Text('تم التوافق')),
                  DropdownMenuItem(value: 'rejected', child: Text('مرفوض')),
                ],
                onChanged: (v) => setState(() => _status = v!),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _notesCtrl,
                maxLines: 3,
                textDirection: TextDirection.rtl,
                style: GoogleFonts.cairo(fontSize: 14),
                decoration: InputDecoration(
                  hintText: 'ملاحظات الإدارة...',
                  hintStyle: GoogleFonts.cairo(fontSize: 14),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 16),
              Row(children: [
                Expanded(
                  child: DefaultButton(
                    label: _saving ? 'جارٍ الحفظ...' : 'حفظ',
                    isLoading: _saving,
                    onPressed: _save,
                  ),
                ),
                const SizedBox(width: 12),
                IconButton(
                  icon: const Icon(Icons.delete_outline,
                      color: AppColors.rejected),
                  tooltip: 'حذف',
                  onPressed: _delete,
                ),
              ]),
            ]),
          ),
        ),
      ),
    );
  }

  Widget _info(String label, String value) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label,
          style: GoogleFonts.cairo(fontSize: 11, color: AppColors.textHint)),
      Text(value,
          style: GoogleFonts.cairo(fontSize: 14, fontWeight: FontWeight.w500)),
    ]);
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    await widget.cubit.updateStatus(widget.applicant.id, _status,
        notes: _notesCtrl.text.trim());
    if (mounted) Navigator.pop(context);
  }

  Future<void> _delete() async {
    await widget.cubit.deleteApplicant(widget.applicant.id);
    if (mounted) Navigator.pop(context);
  }
}
