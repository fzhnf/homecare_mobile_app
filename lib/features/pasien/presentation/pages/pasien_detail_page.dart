import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:homecare_mobile_app/features/registrasi/domain/entities/registrasi.dart';
import 'package:homecare_mobile_app/features/registrasi/presentation/pages/registrasi_detail_page.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/app_decorations.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_skeleton.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_dialog.dart';
import '../../domain/repositories/pasien_repository.dart';
import '../../domain/entities/pasien.dart';
import '../bloc/pasien_bloc.dart';
import '../bloc/pasien_event_state.dart';
import 'pasien_form_page.dart';
import '../../../../core/widgets/app_badge.dart';
import '../../../../core/utils/formatters.dart';
import 'ai_analysis_page.dart';

/// Detail page for Pasien.
class PasienDetailPage extends StatelessWidget {
  const PasienDetailPage({super.key, required this.pasienId});

  final int pasienId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          PasienBloc(repository: context.read<PasienRepository>())
            ..add(LoadPasienDetailEvent(id: pasienId)),
      child: const _PasienDetailView(),
    );
  }
}

class _PasienDetailView extends StatelessWidget {
  const _PasienDetailView();

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<PasienBloc, PasienState>(
      listener: (context, state) {
        if (state is PasienSuccess) {
          // Delete success
          Navigator.pop(context, true); // Return true to refresh list
        } else if (state is PasienError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: AppColors.destructive,
            ),
          );
        }
      },
      builder: (context, state) {
        Pasien? pasien;
        bool isLoading = state is PasienLoading;

        if (state is PasienDetailLoaded) {
          pasien = state.pasien;
        }

        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            title: const Text('Detail Pasien'),
            backgroundColor: AppColors.card,
            foregroundColor: AppColors.foreground,
            elevation: 0,
            actions: [
              if (pasien != null)
                IconButton(
                  onPressed: () => _confirmDelete(context, pasien!),
                  icon: const Icon(
                    Icons.delete_outline_rounded,
                    color: AppColors.destructive,
                  ),
                ),
              if (pasien != null)
                IconButton(
                  onPressed: () async {
                    final result = await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => PasienFormPage(pasien: pasien!),
                      ),
                    );
                    if (result == true && context.mounted) {
                      context.read<PasienBloc>().add(
                        LoadPasienDetailEvent(id: pasien!.id),
                      );
                    }
                  },
                  icon: const Icon(
                    Icons.edit_rounded,
                    color: AppColors.primary,
                  ),
                ),
            ],
          ),
          body: isLoading
              ? _buildSkeleton()
              : pasien == null
              ? _buildError(context)
              : RefreshIndicator(
                  onRefresh: () async {
                    context.read<PasienBloc>().add(
                      LoadPasienDetailEvent(id: pasien!.id),
                    );
                  },
                  child: SingleChildScrollView(
                    padding: AppSpacing.pagePadding,
                    physics: const AlwaysScrollableScrollPhysics(),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildHeaderCard(pasien),
                        const SizedBox(height: 16),
                        _buildInfoCard(pasien),
                        const SizedBox(height: 16),
                        _buildRegistrasiList(context, pasien),
                        const SizedBox(height: 24),
                        // Bottom buffer for floating actions if any
                        const SizedBox(height: 32),
                      ],
                    ),
                  ),
                ),
        );
      },
    );
  }

  void _confirmDelete(BuildContext context, Pasien pasien) {
    AppDialog.confirm(
      context: context,
      title: 'Hapus Pasien?',
      description:
          'Anda yakin ingin menghapus data pasien ${pasien.nama}? Data yang dihapus tidak dapat dikembalikan.',
      confirmText: 'Hapus',
      cancelText: 'Batal',
      isDestructive: true,
    ).then((confirmed) {
      if (confirmed == true && context.mounted) {
        context.read<PasienBloc>().add(DeletePasienEvent(id: pasien.id));
      }
    });
  }

  Widget _buildSkeleton() {
    return Padding(
      padding: AppSpacing.pagePadding,
      child: Column(
        children: const [
          AppSkeleton(height: 120),
          SizedBox(height: 16),
          AppSkeleton(height: 300),
        ],
      ),
    );
  }

  Widget _buildError(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.error_outline_rounded,
            size: 48,
            color: AppColors.destructive,
          ),
          const SizedBox(height: 16),
          const Text('Gagal memuat detail pasien'),
          const SizedBox(height: 16),
          AppButton(
            onPressed: () {
              // Retrieve ID somehow or just pop
              Navigator.pop(context);
            },
            child: const Text('Coba Lagi'),
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderCard(Pasien pasien) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: AppRadius.borderRadiusXl,
        boxShadow: AppShadows.sm,
        border: Border.all(color: AppColors.border),
      ),
      child: Center(
        child: Column(
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Text(
                _getInitials(pasien.nama),
                style: AppTypography.h1.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              pasien.nama,
              style: AppTypography.h3.copyWith(color: AppColors.foreground),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.muted,
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                'MRN: ${pasien.mrn}',
                style: AppTypography.caption.copyWith(
                  color: AppColors.mutedForeground,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.5,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard(Pasien pasien) {
    return AppCard(
      title: 'Informasi Pribadi',
      content: Column(
        children: [
          _buildInfoRow('Jenis Kelamin', pasien.genderDisplay),
          _buildInfoRow('Usia', '${pasien.age ?? '-'} Tahun'),
          _buildInfoRow(
            'Tanggal Lahir',
            pasien.tanggalLahir != null
                ? DateFormat(
                    'd MMMM yyyy',
                    'id_ID',
                  ).format(pasien.tanggalLahir!)
                : '-',
          ),
          _buildInfoRow('No. Telepon', pasien.telepon ?? '-'),
          _buildInfoRow('Alamat', pasien.alamat ?? '-', isLast: true),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, {bool isLast = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        border: isLast
            ? null
            : Border(
                bottom: BorderSide(
                  color: AppColors.border.withValues(alpha: 0.5),
                ),
              ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.mutedForeground,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: AppTypography.body.copyWith(
                color: AppColors.foreground,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _getInitials(String name) {
    if (name.isEmpty) return '?';
    final parts = name.split(' ');
    if (parts.length > 1) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return name[0].toUpperCase();
  }

  Widget _buildRegistrasiList(BuildContext context, Pasien pasien) {
    final eligibleRegistrations =
        pasien.registrasi?.where((r) {
          return r.status == RegistrasiStatus.belumDibuatTagihan ||
              r.status == RegistrasiStatus.selesai;
        }).toList() ??
        [];

    final canRunAIAnalysis = eligibleRegistrations.isNotEmpty;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: AppRadius.borderRadiusXl,
        boxShadow: AppShadows.sm,
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Riwayat Kunjungan',
                        style: AppTypography.h4.copyWith(
                          color: AppColors.foreground,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${pasien.registrasi?.length ?? 0} registrasi',
                        style: AppTypography.caption.copyWith(
                          color: AppColors.mutedForeground,
                        ),
                      ),
                    ],
                  ),
                ),
                if (canRunAIAnalysis)
                  Row(
                    children: [
                      ElevatedButton.icon(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => AiAnalysisPage(
                                pasien: pasien,
                                registrationCount: 1,
                              ),
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF8FCF3A),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 10,
                          ),
                          shape: const RoundedRectangleBorder(
                            borderRadius: BorderRadius.only(
                              topLeft: Radius.circular(AppRadius.lg),
                              bottomLeft: Radius.circular(AppRadius.lg),
                            ),
                          ),
                        ),
                        icon: const Icon(Icons.bolt_rounded, size: 16),
                        label: const Text('Analisis AI'),
                      ),
                      Container(
                        width: 1,
                        height: 40,
                        color: Colors.white.withValues(alpha: 0.2),
                      ),
                      ElevatedButton(
                        onPressed: () {
                          _showAnalysisOptions(
                            context,
                            pasien,
                            eligibleRegistrations.length,
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF8FCF3A),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 4,
                            vertical: 10,
                          ),
                          shape: const RoundedRectangleBorder(
                            borderRadius: BorderRadius.only(
                              topRight: Radius.circular(AppRadius.lg),
                              bottomRight: Radius.circular(AppRadius.lg),
                            ),
                          ),
                        ),
                        child: const Icon(Icons.keyboard_arrow_down, size: 16),
                      ),
                    ],
                  )
                else
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.card,
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.bolt_rounded,
                          size: 16,
                          color: AppColors.mutedForeground,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Analisis AI N/A',
                          style: AppTypography.caption.copyWith(
                            color: AppColors.mutedForeground,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          const Divider(height: 1),
          if (pasien.registrasi == null || pasien.registrasi!.isEmpty) ...[
            Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                children: [
                  Icon(
                    Icons.history_toggle_off_rounded,
                    size: 48,
                    color: AppColors.mutedForeground.withValues(alpha: 0.3),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Belum ada riwayat',
                    style: AppTypography.body.copyWith(
                      color: AppColors.mutedForeground,
                    ),
                  ),
                ],
              ),
            ),
          ] else ...[
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: pasien.registrasi!.length,
              separatorBuilder: (context, index) =>
                  const Divider(height: 1, indent: 20),
              itemBuilder: (context, index) {
                final registrasi = pasien.registrasi![index];
                return InkWell(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            RegistrasiDetailPage(registrasiId: registrasi.id),
                      ),
                    );
                  },
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.muted,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            registrasi.noReg,
                            style: AppTypography.caption.copyWith(
                              fontFamily: 'monospace',
                              fontWeight: FontWeight.w600,
                              color: AppColors.foreground,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                Formatters.formatDate(registrasi.tglJamReg),
                                style: AppTypography.bodySmall.copyWith(
                                  color: AppColors.foreground,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  StatusBadge(
                                    status: registrasi.status.value,
                                    compact: true,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const Icon(
                          Icons.chevron_right_rounded,
                          color: AppColors.mutedForeground,
                          size: 20,
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ],
        ],
      ),
    );
  }

  void _showAnalysisOptions(
    BuildContext context,
    Pasien pasien,
    int eligibleCount,
  ) {
    final options = [1, 2, 3, 5];

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
      ),
      backgroundColor: AppColors.card,
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Text(
                    'Pilih Data Analisis',
                    style: AppTypography.h3.copyWith(
                      color: AppColors.foreground,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Text(
                    'Analisis berdasarkan jumlah registrasi terakhir',
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.mutedForeground,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                ...options.where((opt) => eligibleCount >= opt).map((opt) {
                  return ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 20),
                    leading: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.1),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.bolt_rounded,
                        size: 20,
                        color: AppColors.primary,
                      ),
                    ),
                    title: Text(
                      '$opt Registrasi Terakhir',
                      style: AppTypography.body.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    trailing: const Icon(
                      Icons.chevron_right_rounded,
                      color: AppColors.mutedForeground,
                    ),
                    onTap: () {
                      Navigator.pop(context); // Close sheet
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => AiAnalysisPage(
                            pasien: pasien,
                            registrationCount: opt,
                          ),
                        ),
                      );
                    },
                  );
                }),
                if (options.where((opt) => eligibleCount >= opt).isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Center(
                      child: Text(
                        'Tidak ada opsi analisis yang tersedia untuk jumlah registrasi saat ini.',
                        textAlign: TextAlign.center,
                        style: AppTypography.body.copyWith(
                          color: AppColors.mutedForeground,
                        ),
                      ),
                    ),
                  ),
                const SizedBox(height: 10),
              ],
            ),
          ),
        );
      },
    );
  }
}
