import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/app_decorations.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_skeleton.dart';

/// Dashboard page - main home screen after login.
class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  bool _isLoading = true;
  Map<String, dynamic>? _stats;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadDashboardData();
  }

  Future<void> _loadDashboardData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final apiClient = context.read<ApiClient>();
      final response = await apiClient.get('/dashboard');

      if (mounted) {
        setState(() {
          _stats = response.data as Map<String, dynamic>?;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = e.toString();
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _handleLogout() async {
    try {
      final apiClient = context.read<ApiClient>();
      await apiClient.post('/logout');
      await apiClient.clearToken();
      if (mounted) {
        Navigator.of(context).pushReplacementNamed('/login');
      }
    } catch (e) {
      // Even if logout fails, clear token and redirect
      if (mounted) {
        final apiClient = context.read<ApiClient>();
        apiClient.clearToken();
        Navigator.of(context).pushReplacementNamed('/login');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: _buildAppBar(),
      body: RefreshIndicator(
        onRefresh: _loadDashboardData,
        color: AppColors.primary,
        child: _buildBody(),
      ),
      bottomNavigationBar: _buildBottomNav(),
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

  Widget _buildBody() {
    if (_isLoading) {
      return _buildLoadingSkeleton();
    }

    if (_errorMessage != null) {
      return _buildErrorState();
    }

    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: AppSpacing.pagePadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Stats Cards
          _buildStatsSection(),
          const SizedBox(height: 24),

          // Quick Actions
          _buildQuickActionsSection(),
          const SizedBox(height: 24),

          // Recent Activity placeholder
          _buildRecentActivitySection(),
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
            children: List.generate(4, (_) => const StatsCardSkeleton()),
          ),
          const SizedBox(height: 24),
          // Action cards skeleton
          ...List.generate(
            3,
            (_) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: AppSkeleton(
                height: 80,
                borderRadius: AppRadius.borderRadiusXxl,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState() {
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
              _errorMessage ?? 'Terjadi kesalahan yang tidak diketahui',
              style: AppTypography.body.copyWith(
                color: AppColors.mutedForeground,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _loadDashboardData,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Coba Lagi'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatsSection() {
    final stats = _stats?['stats'] as Map<String, dynamic>? ?? {};

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Ringkasan',
          style: AppTypography.h3.copyWith(color: AppColors.foreground),
        ),
        const SizedBox(height: 12),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 1.4,
          children: [
            StatsCard(
              label: 'Total Pasien',
              value: '${stats['total_pasien'] ?? 0}',
              icon: Icons.people_outline_rounded,
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
            ),
            StatsCard(
              label: 'Hari Ini',
              value: '${stats['registrasi_hari_ini'] ?? 0}',
              icon: Icons.calendar_today_rounded,
              backgroundColor: AppColors.secondary,
              foregroundColor: Colors.white,
            ),
            StatsCard(
              label: 'Perlu Dilengkapi',
              value: '${stats['perlu_dilengkapi'] ?? 0}',
              icon: Icons.warning_amber_rounded,
              accentColor: AppColors.statusPending,
              iconBackgroundColor: AppColors.statusPending.withValues(
                alpha: 0.1,
              ),
              iconColor: AppColors.statusPending,
            ),
            StatsCard(
              label: 'Siap Billing',
              value: '${stats['siap_billing'] ?? 0}',
              icon: Icons.check_circle_outline_rounded,
              accentColor: AppColors.primary,
              iconBackgroundColor: AppColors.primary.withValues(alpha: 0.1),
              iconColor: AppColors.primary,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildQuickActionsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Aksi Cepat',
          style: AppTypography.h3.copyWith(color: AppColors.foreground),
        ),
        const SizedBox(height: 12),
        ActionCard(
          title: 'Tambah Registrasi',
          subtitle: 'Daftarkan pasien baru',
          icon: Icons.add_circle_outline_rounded,
          backgroundColor: AppColors.primary,
          onTap: () {
            // TODO: Navigate to create registration
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Fitur dalam pengembangan')),
            );
          },
        ),
        const SizedBox(height: 12),
        ActionCard(
          title: 'Jadwal Pemeriksaan',
          subtitle: 'Lihat daftar antrian hari ini',
          icon: Icons.calendar_month_rounded,
          gradient: AppColors.amberGradient,
          onTap: () {
            // TODO: Navigate to schedule
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Fitur dalam pengembangan')),
            );
          },
        ),
        const SizedBox(height: 12),
        ActionCard(
          title: 'Kelola Tagihan',
          subtitle: 'Proses pembayaran pasien',
          icon: Icons.receipt_long_rounded,
          backgroundColor: AppColors.secondary,
          onTap: () {
            // TODO: Navigate to billing
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Fitur dalam pengembangan')),
            );
          },
        ),
      ],
    );
  }

  Widget _buildRecentActivitySection() {
    return AppCard(
      title: 'Aktivitas Terbaru',
      description: 'Registrasi yang memerlukan tindakan',
      content: Container(
        padding: const EdgeInsets.symmetric(vertical: 32),
        child: Center(
          child: Column(
            children: [
              Icon(
                Icons.inbox_rounded,
                size: 48,
                color: AppColors.mutedForeground.withValues(alpha: 0.3),
              ),
              const SizedBox(height: 12),
              Text(
                'Belum ada aktivitas terbaru',
                style: AppTypography.body.copyWith(
                  color: AppColors.mutedForeground,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBottomNav() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.card,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildNavItem(Icons.home_rounded, 'Beranda', true),
              _buildNavItem(Icons.people_outline_rounded, 'Pasien', false),
              _buildNavItem(Icons.assignment_outlined, 'Registrasi', false),
              _buildNavItem(Icons.receipt_long_rounded, 'Tagihan', false),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(IconData icon, String label, bool isActive) {
    return InkWell(
      onTap: () {
        if (!isActive) {
          switch (label) {
            case 'Registrasi':
              Navigator.of(context).pushNamed('/registrasi');
              break;
            case 'Tagihan':
              Navigator.of(context).pushNamed('/tagihan');
              break;
            default:
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Halaman $label dalam pengembangan')),
              );
          }
        }
      },
      borderRadius: AppRadius.borderRadiusLg,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: isActive ? AppColors.primary : AppColors.mutedForeground,
              size: 24,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: AppTypography.caption.copyWith(
                color: isActive ? AppColors.primary : AppColors.mutedForeground,
                fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
