import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/shared/widgets/app_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: Text('سكن', style: GoogleFonts.cairo(fontWeight: FontWeight.w800, color: AppColors.primary, fontSize: 22)),
          actions: [
            TextButton(onPressed: () => context.go('/track'), child: Text('متابعة الطلب', style: GoogleFonts.cairo(fontSize: 14, color: AppColors.textSecondary))),
            TextButton(onPressed: () => context.go('/courses'), child: Text('الدورات', style: GoogleFonts.cairo(fontSize: 14, color: AppColors.textSecondary))),
            TextButton(onPressed: () => context.go('/admin/login'), child: Text('الإدارة', style: GoogleFonts.cairo(fontSize: 14, color: AppColors.textSecondary))),
            const SizedBox(width: 16),
          ],
        ),
        body: SingleChildScrollView(
          child: Column(
            children: [
              // Hero section
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 64, horizontal: 24),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topRight,
                    end: Alignment.bottomLeft,
                    colors: [AppColors.primary.withOpacity(0.08), AppColors.accent.withOpacity(0.05)],
                  ),
                ),
                child: Column(
                  children: [
                    Text('سكن', style: GoogleFonts.cairo(fontSize: 56, fontWeight: FontWeight.w900, color: AppColors.primary, letterSpacing: -1)),
                    const SizedBox(height: 16),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 600),
                      child: Text(
                        'منصة موثوقة للتوفيق بين الراغبين في الزواج بالطرق الشرعية، بإشراف وتوجيه من أهل الثقة والعلم.',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.cairo(fontSize: 18, color: AppColors.textSecondary, height: 1.7),
                      ),
                    ),
                    const SizedBox(height: 32),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(30),
                        border: Border.all(color: AppColors.primary.withOpacity(0.3)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.people, color: AppColors.primary, size: 20),
                          const SizedBox(width: 8),
                          Text('منصة موثوقة وآمنة', style: GoogleFonts.cairo(color: AppColors.primary, fontWeight: FontWeight.w600)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Gender cards
              Padding(
                padding: const EdgeInsets.all(32),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 900),
                  child: LayoutBuilder(builder: (ctx, constraints) {
                    final isWide = constraints.maxWidth > 600;
                    return Flex(
                      direction: isWide ? Axis.horizontal : Axis.vertical,
                      children: [
                        Flexible(
                          flex: isWide ? 1 : 0,
                          child: _GenderCard(
                            title: 'تسجيل للشباب',
                            subtitle: 'التقديم متاح للشباب الراغبين في الزواج وفق الضوابط الشرعية',
                            icon: Icons.man,
                            color: AppColors.reviewing,
                            bgColor: const Color(0xFFDDEAFE),
                            onTap: () => context.go('/register/male'),
                          ),
                        ),
                        SizedBox(width: isWide ? 24 : 0, height: isWide ? 0 : 24),
                        Flexible(
                          flex: isWide ? 1 : 0,
                          child: _GenderCard(
                            title: 'تسجيل للفتيات',
                            subtitle: 'التقديم متاح للفتيات بخصوصية تامة وسرية كاملة للمعلومات',
                            icon: Icons.woman,
                            color: AppColors.accent,
                            bgColor: const Color(0xFFFCE4F3),
                            onTap: () => context.go('/register/female'),
                          ),
                        ),
                      ],
                    );
                  }),
                ),
              ),

              // Features
              Padding(
                padding: const EdgeInsets.only(bottom: 48),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 900),
                  child: Wrap(
                    spacing: 20,
                    runSpacing: 20,
                    alignment: WrapAlignment.center,
                    children: [
                      _FeatureTile(icon: Icons.security, label: 'خصوصية تامة', color: AppColors.primary),
                      _FeatureTile(icon: Icons.verified, label: 'إشراف شرعي', color: AppColors.accent),
                      _FeatureTile(icon: Icons.track_changes, label: 'متابعة الطلب', color: AppColors.matched),
                      _FeatureTile(icon: Icons.school, label: 'دورات تأهيلية', color: AppColors.pending),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GenderCard extends StatefulWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final Color bgColor;
  final VoidCallback onTap;

  const _GenderCard({required this.title, required this.subtitle, required this.icon, required this.color, required this.bgColor, required this.onTap});

  @override
  State<_GenderCard> createState() => _GenderCardState();
}

class _GenderCardState extends State<_GenderCard> {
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
          onTap: widget.onTap,
          child: Column(
            children: [
              Container(
                width: 80, height: 80,
                decoration: BoxDecoration(color: widget.bgColor, shape: BoxShape.circle),
                child: Icon(widget.icon, size: 44, color: widget.color),
              ),
              const SizedBox(height: 20),
              Text(widget.title, style: GoogleFonts.cairo(fontSize: 20, fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              Text(widget.subtitle, textAlign: TextAlign.center, style: GoogleFonts.cairo(fontSize: 14, color: AppColors.textSecondary, height: 1.5)),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: widget.onTap,
                style: ElevatedButton.styleFrom(
                  backgroundColor: widget.color,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
                ),
                child: Text('تسجيل الآن', style: GoogleFonts.cairo(fontSize: 15, fontWeight: FontWeight.w600)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FeatureTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  const _FeatureTile({required this.icon, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 160,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Column(children: [
        Icon(icon, color: color, size: 32),
        const SizedBox(height: 10),
        Text(label, style: GoogleFonts.cairo(fontSize: 14, fontWeight: FontWeight.w600, color: color)),
      ]),
    );
  }
}
