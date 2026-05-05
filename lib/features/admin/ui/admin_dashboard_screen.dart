import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../cubit/admin_dashboard_cubit.dart';
import '../../../features/applicants/data/applicant_repository.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/shared/widgets/app_card.dart';
import '../../../core/shared/widgets/shimmer_card.dart';
import '../../../features/auth/data/auth_repository.dart';

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          AdminDashboardCubit(ApplicantRepository())..loadDashboard(),
      child: const _DashboardView(),
    );
  }
}

class _DashboardView extends StatelessWidget {
  const _DashboardView();

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: Text('لوحة إدارة سكن', style: GoogleFonts.cairo(fontWeight: FontWeight.w700)),
          actions: [
            IconButton(
              icon: const Icon(Icons.people_outline),
              tooltip: 'إدارة المتقدمين',
              onPressed: () => context.go('/admin/applicants'),
            ),
            IconButton(
              icon: const Icon(Icons.upload_file_outlined),
              tooltip: 'استيراد CSV',
              onPressed: () => context.go('/admin/import'),
            ),
            IconButton(
              icon: const Icon(Icons.logout),
              tooltip: 'تسجيل الخروج',
              onPressed: () async {
                await AuthRepository().signOut();
                if (context.mounted) context.go('/admin/login');
              },
            ),
          ],
        ),
        body: BlocBuilder<AdminDashboardCubit, AdminDashboardState>(
          builder: (ctx, state) {
            if (state is AdminDashboardLoading) {
              return const _LoadingView();
            }
            if (state is AdminDashboardError) {
              return Center(child: Text(state.message));
            }
            if (state is AdminDashboardLoaded) {
              return _LoadedView(stats: state.stats, cityStats: state.cityStats);
            }
            return const SizedBox();
          },
        ),
      ),
    );
  }
}

class _LoadingView extends StatelessWidget {
  const _LoadingView();
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          GridView.count(
            crossAxisCount: 3,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: 1.8,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            children: List.generate(6, (i) => const ShimmerCard(height: 100)),
          ),
          const SizedBox(height: 24),
          const ShimmerCard(height: 300),
        ],
      ),
    );
  }
}

class _LoadedView extends StatelessWidget {
  final Map<String, int> stats;
  final Map<String, int> cityStats;
  const _LoadedView({required this.stats, required this.cityStats});

  @override
  Widget build(BuildContext context) {
    final statCards = [
      _StatCard('إجمالي المتقدمين', stats['total'] ?? 0, Icons.people, AppColors.primary),
      _StatCard('الذكور', stats['male'] ?? 0, Icons.man, AppColors.reviewing),
      _StatCard('الإناث', stats['female'] ?? 0, Icons.woman, AppColors.accent),
      _StatCard('قيد الانتظار', stats['pending'] ?? 0, Icons.hourglass_empty, AppColors.pending),
      _StatCard('قيد المراجعة', stats['reviewing'] ?? 0, Icons.rate_review, AppColors.reviewing),
      _StatCard('تم التوافق', stats['matched'] ?? 0, Icons.favorite, AppColors.matched),
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1200),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('الإحصاءات العامة', style: GoogleFonts.cairo(fontSize: 20, fontWeight: FontWeight.w700)),
            const SizedBox(height: 16),
            LayoutBuilder(builder: (ctx, constraints) {
              final cols = constraints.maxWidth > 800 ? 3 : 2;
              return GridView.count(
                crossAxisCount: cols,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: constraints.maxWidth > 800 ? 2.2 : 1.8,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                children: statCards.map(_buildStatCard).toList(),
              );
            }),
            const SizedBox(height: 28),
            if (cityStats.isNotEmpty) ...[
              Text('المتقدمون حسب المدينة', style: GoogleFonts.cairo(fontSize: 20, fontWeight: FontWeight.w700)),
              const SizedBox(height: 16),
              AppCard(
                child: SizedBox(
                  height: 300,
                  child: _CityBarChart(cityStats: cityStats),
                ),
              ),
            ],
            const SizedBox(height: 28),
            AppCard(
              child: SizedBox(
                height: 240,
                child: _StatusPieChart(stats: stats),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(_StatCard s) {
    return AppCard(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: s.color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(s.icon, color: s.color, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  s.value.toString(),
                  style: GoogleFonts.cairo(fontSize: 28, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
                ),
                Text(s.label, style: GoogleFonts.cairo(fontSize: 13, color: AppColors.textSecondary)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatCard {
  final String label;
  final int value;
  final IconData icon;
  final Color color;
  const _StatCard(this.label, this.value, this.icon, this.color);
}

class _CityBarChart extends StatelessWidget {
  final Map<String, int> cityStats;
  const _CityBarChart({required this.cityStats});

  @override
  Widget build(BuildContext context) {
    final entries = cityStats.entries.take(8).toList();
    return BarChart(
      BarChartData(
        alignment: BarChartAlignment.spaceAround,
        barTouchData: BarTouchData(enabled: true),
        titlesData: FlTitlesData(
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (val, meta) {
                final idx = val.toInt();
                if (idx >= entries.length) return const SizedBox();
                return Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    entries[idx].key,
                    style: GoogleFonts.cairo(fontSize: 11, color: AppColors.textSecondary),
                    overflow: TextOverflow.ellipsis,
                  ),
                );
              },
            ),
          ),
        ),
        borderData: FlBorderData(show: false),
        gridData: FlGridData(
          drawHorizontalLine: true,
          drawVerticalLine: false,
          getDrawingHorizontalLine: (_) => FlLine(color: AppColors.border, strokeWidth: 1),
        ),
        barGroups: entries.asMap().entries.map((e) {
          return BarChartGroupData(x: e.key, barRods: [
            BarChartRodData(
              toY: e.value.value.toDouble(),
              color: AppColors.primary,
              width: 20,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
            ),
          ]);
        }).toList(),
      ),
    );
  }
}

class _StatusPieChart extends StatelessWidget {
  final Map<String, int> stats;
  const _StatusPieChart({required this.stats});

  @override
  Widget build(BuildContext context) {
    final sections = [
      PieChartSectionData(value: (stats['pending'] ?? 0).toDouble(), color: AppColors.pending, title: 'انتظار', radius: 80, titleStyle: GoogleFonts.cairo(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.white)),
      PieChartSectionData(value: (stats['reviewing'] ?? 0).toDouble(), color: AppColors.reviewing, title: 'مراجعة', radius: 80, titleStyle: GoogleFonts.cairo(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.white)),
      PieChartSectionData(value: (stats['matched'] ?? 0).toDouble(), color: AppColors.matched, title: 'توافق', radius: 80, titleStyle: GoogleFonts.cairo(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.white)),
    ].where((s) => s.value > 0).toList();

    if (sections.isEmpty) return const Center(child: Text('لا توجد بيانات'));

    return Row(
      children: [
        Expanded(child: PieChart(PieChartData(sections: sections, centerSpaceRadius: 40, sectionsSpace: 3))),
        Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _Legend('قيد الانتظار', AppColors.pending),
            const SizedBox(height: 8),
            _Legend('قيد المراجعة', AppColors.reviewing),
            const SizedBox(height: 8),
            _Legend('تم التوافق', AppColors.matched),
          ],
        ),
        const SizedBox(width: 16),
      ],
    );
  }
}

class _Legend extends StatelessWidget {
  final String label;
  final Color color;
  const _Legend(this.label, this.color);
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(width: 12, height: 12, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 8),
        Text(label, style: GoogleFonts.cairo(fontSize: 13, color: AppColors.textSecondary)),
      ],
    );
  }
}
