import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/app_config.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/shared/widgets/app_card.dart';
import '../../../core/shared/widgets/shimmer_card.dart';
import '../data/course_model.dart';

class CoursesScreen extends StatelessWidget {
  const CoursesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: Text('دورات الزواج', style: GoogleFonts.cairo(fontWeight: FontWeight.w700)),
        ),
        body: StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance.collection(AppConfig.coursesCollection).snapshots(),
          builder: (ctx, snap) {
            if (snap.connectionState == ConnectionState.waiting) {
              return const Padding(
                padding: EdgeInsets.all(24),
                child: ShimmerList(count: 4, itemHeight: 160),
              );
            }
            if (!snap.hasData || snap.data!.docs.isEmpty) {
              return Center(child: Text('لا توجد دورات متاحة حالياً', style: GoogleFonts.cairo(color: AppColors.textHint)));
            }
            final courses = snap.data!.docs.map(CourseModel.fromFirestore).toList();
            return Padding(
              padding: const EdgeInsets.all(24),
              child: LayoutBuilder(builder: (ctx, constraints) {
                final cols = constraints.maxWidth > 800 ? 3 : constraints.maxWidth > 500 ? 2 : 1;
                return GridView.builder(
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: cols,
                    mainAxisSpacing: 16,
                    crossAxisSpacing: 16,
                    childAspectRatio: 1.4,
                  ),
                  itemCount: courses.length,
                  itemBuilder: (_, i) => _CourseCard(course: courses[i]),
                );
              }),
            );
          },
        ),
      ),
    );
  }
}

class _CourseCard extends StatefulWidget {
  final CourseModel course;
  const _CourseCard({required this.course});
  @override
  State<_CourseCard> createState() => _CourseCardState();
}

class _CourseCardState extends State<_CourseCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedScale(
        scale: _hovered ? 1.02 : 1.0,
        duration: const Duration(milliseconds: 200),
        child: AppCard(
          onTap: () => _openUrl(widget.course.youtubeUrl),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Container(
                width: 48, height: 48,
                decoration: BoxDecoration(color: AppColors.accent.withOpacity(0.1), borderRadius: BorderRadius.circular(14)),
                child: const Icon(Icons.play_circle_fill, color: AppColors.accent, size: 28),
              ),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(widget.course.instructor, style: GoogleFonts.cairo(fontSize: 12, color: AppColors.textHint)),
                Text(widget.course.duration, style: GoogleFonts.cairo(fontSize: 12, color: AppColors.primary, fontWeight: FontWeight.w600)),
              ])),
            ]),
            const SizedBox(height: 14),
            Text(widget.course.title, style: GoogleFonts.cairo(fontSize: 16, fontWeight: FontWeight.w700), maxLines: 2, overflow: TextOverflow.ellipsis),
            const SizedBox(height: 6),
            Text(widget.course.description, style: GoogleFonts.cairo(fontSize: 13, color: AppColors.textSecondary, height: 1.5), maxLines: 2, overflow: TextOverflow.ellipsis),
            const Spacer(),
            Row(children: [
              const Icon(Icons.open_in_new, size: 16, color: AppColors.primary),
              const SizedBox(width: 6),
              Text('مشاهدة الآن', style: GoogleFonts.cairo(fontSize: 13, color: AppColors.primary, fontWeight: FontWeight.w600)),
            ]),
          ]),
        ),
      ),
    );
  }

  void _openUrl(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) await launchUrl(uri);
  }
}
