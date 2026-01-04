import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/app_decorations.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_skeleton.dart';

import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_event_state.dart';
import '../bloc/dashboard_bloc.dart';
import '../bloc/dashboard_event_state.dart';
import '../../domain/repositories/dashboard_repository.dart';
import '../../domain/entities/dashboard_stats.dart';
import '../widgets/widgets.dart';

/// Dashboard page - main home screen after login.
class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          DashboardBloc(repository: context.read<DashboardRepository>())
            ..add(const LoadDashboardEvent()),
      child: const _DashboardView(),
    );
  }
}

class _DashboardView extends StatefulWidget {
  const _DashboardView();

  @override
  State<_DashboardView> createState() => _DashboardViewState();
}

class _DashboardViewState extends State<_DashboardView> {
  Future<void> _handleLogout() async {
    context.read<AuthBloc>().add(const LogoutEvent());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: _buildAppBar(),
      body: RefreshIndicator(
        onRefresh: () async {
          context.read<DashboardBloc>().add(const RefreshDashboardEvent());
        },
        color: AppColors.primary,
        child: BlocBuilder<DashboardBloc, DashboardState>(
          builder: (context, state) {
            if (state is DashboardLoading) {
              return _buildLoadingSkeleton();
            }

            if (state is DashboardError) {
              return _buildErrorState(state.message);
            }

            if (state is DashboardLoaded) {
              return _buildBody(state.stats);
            }

            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }

  AppBar _buildAppBar() {
    return AppBar(
      backgroundColor: AppColors.card,
      elevation: 0,
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Dashboard Rumah Sakit',
            style: AppTypography.h3.copyWith(color: AppColors.primary),
          ),
          Text(
            'RS Pertamina Balikpapan',
            style: AppTypography.caption.copyWith(
              color: AppColors.mutedForeground,
            ),
          ),
        ],
      ),
      actions: [
        // System status indicator
        Container(
          margin: const EdgeInsets.only(right: 8),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.secondary.withValues(alpha: 0.1),
            borderRadius: AppRadius.borderRadiusFull,
            border: Border.all(
              color: AppColors.secondary.withValues(alpha: 0.3),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: AppColors.secondary,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                'Online',
                style: AppTypography.caption.copyWith(
                  color: AppColors.secondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        // Logout button
        IconButton(
          onPressed: _handleLogout,
          icon: const Icon(Icons.logout_rounded),
          tooltip: 'Keluar',
        ),
      ],
    );
  }

  Widget _buildBody(DashboardStats stats) {
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: AppSpacing.pagePadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Stats Cards
          _buildStatsSection(stats),
          const SizedBox(height: 24),

          // Charts Section
          _buildChartsSection(stats),
          const SizedBox(height: 24),

          // Quick Actions
          _buildQuickActionsSection(stats),
        ],
      ),
    );
  }

  Widget _buildLoadingSkeleton() {
    return SingleChildScrollView(
      padding: AppSpacing.pagePadding,
      child: Column(
        children: [
          // Stats skeleton
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.5,
            children: List.generate(5, (_) => const StatsCardSkeleton()),
          ),
          const SizedBox(height: 24),
          // Chart skeleton
          AppSkeleton(height: 220, borderRadius: AppRadius.borderRadiusXxl),
          const SizedBox(height: 16),
          AppSkeleton(height: 200, borderRadius: AppRadius.borderRadiusXxl),
        ],
      ),
    );
  }

  Widget _buildErrorState(String message) {
    return Center(
      child: Padding(
        padding: AppSpacing.pagePadding,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline_rounded,
              size: 64,
              color: AppColors.destructive.withValues(alpha: 0.5),
            ),
            const SizedBox(height: 16),
            Text(
              'Gagal memuat data',
              style: AppTypography.h3.copyWith(color: AppColors.foreground),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              style: AppTypography.body.copyWith(
                color: AppColors.mutedForeground,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () {
                context.read<DashboardBloc>().add(const LoadDashboardEvent());
              },
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Coba Lagi'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatsSection(DashboardStats stats) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Ringkasan',
          style: AppTypography.h3.copyWith(color: AppColors.foreground),
        ),
        const SizedBox(height: 12),
        // First row: 2 cards
        Row(
          children: [
            Expanded(
              child: StatsCard(
                label: 'Total Pasien',
                value: '${stats.totalPasien}',
                icon: Icons.people_outline_rounded,
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: StatsCard(
                label: 'Hari Ini',
                value: '${stats.registrasiHariIni}',
                icon: Icons.calendar_today_rounded,
                backgroundColor: AppColors.secondary,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        // Second row: 3 cards
        Row(
          children: [
            Expanded(
              child: StatsCard(
                label: 'Perlu Dilengkapi',
                value: '${stats.perluDilengkapi}',
                icon: Icons.warning_amber_rounded,
                accentColor: AppColors.statusPending,
                iconBackgroundColor: AppColors.statusPending.withValues(
                  alpha: 0.1,
                ),
                iconColor: AppColors.statusPending,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: StatsCard(
                label: 'Siap Billing',
                value: '${stats.siapBilling}',
                icon: Icons.check_circle_outline_rounded,
                accentColor: AppColors.primary,
                iconBackgroundColor: AppColors.primary.withValues(alpha: 0.1),
                iconColor: AppColors.primary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        // Third row: Perlu Persetujuan (full width, highlighted)
        if (stats.perluPersetujuan != null && stats.perluPersetujuan! > 0)
          _buildPerluPersetujuanCard(stats.perluPersetujuan!),
      ],
    );
  }

  Widget _buildPerluPersetujuanCard(int count) {
    return GestureDetector(
      onTap: () {
        Navigator.of(context).pushNamed(
          '/laporan/schedule',
          arguments: {'status': 'perlu_persetujuan'},
        );
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF9333EA), Color(0xFF7C3AED)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: AppRadius.borderRadiusXxl,
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF9333EA).withValues(alpha: 0.3),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Perlu Persetujuan',
                    style: AppTypography.caption.copyWith(
                      color: Colors.white.withValues(alpha: 0.9),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '$count',
                    style: AppTypography.h2.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Menunggu consent form',
                    style: AppTypography.caption.copyWith(
                      color: Colors.white.withValues(alpha: 0.7),
                      fontSize: 10,
                    ),
                  ),
                ],
              ),
            ),
            // Animated indicator
            Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.white.withValues(alpha: 0.5),
                    blurRadius: 8,
                    spreadRadius: 2,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChartsSection(DashboardStats stats) {
    // Convert trend data
    final chartTrendData =
        stats.registrationTrend
            ?.map((t) => {'date': t.date, 'count': t.count})
            .toList() ??
        [];

    // Convert status data
    final chartStatusData =
        stats.statusDistribution
            ?.map(
              (s) => {
                'status': s.status,
                'label': _getStatusLabel(s.status),
                'count': s.count,
              },
            )
            .toList() ??
        [];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Analitik',
          style: AppTypography.h3.copyWith(color: AppColors.foreground),
        ),
        const SizedBox(height: 12),
        RegistrationTrendChart(
          data: chartTrendData.cast<Map<String, dynamic>>(),
          height: 220,
        ),
        const SizedBox(height: 16),
        StatusDistributionChart(
          title: 'Status Kunjungan',
          unit: 'kunjungan',
          data: chartStatusData.cast<Map<String, dynamic>>(),
          height: 200,
        ),
        const SizedBox(height: 16),
        if (stats.tagihanStats?.distribution != null)
          StatusDistributionChart(
            title: 'Status Pembayaran',
            unit: 'tagihan',
            data: stats.tagihanStats!.distribution!.map((s) {
              final label = _getTagihanStatusLabel(s.status);
              Color? color;
              switch (s.status) {
                case 'belum_dicetak':
                  color = AppColors.mutedForeground;
                case 'belum_dibayar':
                  color = AppColors.statusPending;
                case 'sudah_dibayar':
                  color = AppColors.secondary;
                case 'partial':
                  color = AppColors.primary;
                case 'batal':
                  color = AppColors.destructive;
              }
              return {
                'status': s.status,
                'label': label,
                'count': s.count,
                'color': color,
              };
            }).toList(),
            height: 200,
          ),
      ],
    );
  }



  String _getStatusLabel(String status) {
    switch (status) {
      case 'perlu_persetujuan':
        return 'Perlu Persetujuan';
      case 'belum_diisi':
        return 'Belum Diisi';
      case 'belum_dibuat_tagihan':
        return 'Siap Billing';
      case 'selesai':
        return 'Selesai';
      case 'batal':
        return 'Batal';
      default:
        return status;
    }
  }

  String _getTagihanStatusLabel(String status) {
    switch (status) {
      case 'belum_dicetak':
        return 'Belum Dicetak';
      case 'belum_dibayar':
        return 'Belum Dibayar';
      case 'sudah_dibayar':
        return 'Sudah Dibayar';
      case 'partial':
        return 'Bayar Sebagian';
      case 'batal':
        return 'Batal';
      default:
        return status;
    }
  }

  Widget _buildQuickActionsSection(DashboardStats stats) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Aksi Cepat',
          style: AppTypography.h3.copyWith(color: AppColors.foreground),
        ),
        const SizedBox(height: 12),
        ActionCard(
          title: 'Tambah Kunjungan',
          subtitle: 'Daftarkan pasien baru',
          icon: Icons.add_circle_outline_rounded,
          backgroundColor: AppColors.primary,
          onTap: () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Fitur dalam pengembangan')),
            );
          },
        ),
        const SizedBox(height: 12),
        ActionCard(
          title: 'Jadwal Pemeriksaan',
          subtitle: '${stats.perluDilengkapi} data belum lengkap',
          icon: Icons.calendar_month_rounded,
          gradient: AppColors.amberGradient,
          onTap: () {
            Navigator.of(context).pushNamed('/laporan/schedule');
          },
        ),
        const SizedBox(height: 12),
        ActionCard(
          title: 'Kelola Tagihan',
          subtitle: '${stats.tagihanStats?.totalPending ?? 0} tagihan pending',
          icon: Icons.receipt_long_rounded,
          backgroundColor: AppColors.secondary,
          onTap: () {
            Navigator.of(context).pushNamed('/tagihan');
          },
        ),
      ],
    );
  }
}
