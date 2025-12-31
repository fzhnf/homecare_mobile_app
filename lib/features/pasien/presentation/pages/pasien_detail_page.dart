import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/app_decorations.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_skeleton.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_dialog.dart';
import '../../../../core/network/api_client.dart';
import '../../domain/entities/pasien.dart';
import '../bloc/pasien_bloc.dart';
import '../bloc/pasien_event_state.dart';
import 'pasien_form_page.dart';

/// Detail page for Pasien.
class PasienDetailPage extends StatelessWidget {
  const PasienDetailPage({super.key, required this.pasienId});

  final int pasienId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          PasienBloc(apiClient: context.read<ApiClient>())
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
              : SingleChildScrollView(
                  padding: AppSpacing.pagePadding,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildHeaderCard(pasien),
                      const SizedBox(height: 16),
                      _buildInfoCard(pasien),
                    ],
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
}
