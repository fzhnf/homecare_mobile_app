import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/app_decorations.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_skeleton.dart';
import '../../../../core/widgets/app_button.dart';
import '../../domain/repositories/anamnesa_repository.dart';
import '../../domain/entities/anamnesa.dart';
import '../bloc/anamnesa_bloc.dart';
import '../bloc/anamnesa_event_state.dart';
import 'anamnesa_form_page.dart';

/// Page displaying anamnesa details for a registration.
class AnamnesaViewPage extends StatelessWidget {
  const AnamnesaViewPage({
    super.key,
    required this.registrasiId,
    this.patientName,
  });

  final int registrasiId;
  final String? patientName;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          AnamnesaBloc(repository: context.read<AnamnesaRepository>())
            ..add(LoadAnamnesaEvent(registrasiId: registrasiId)),
      child: _AnamnesaViewContent(
        registrasiId: registrasiId,
        patientName: patientName,
      ),
    );
  }
}

class _AnamnesaViewContent extends StatelessWidget {
  const _AnamnesaViewContent({required this.registrasiId, this.patientName});

  final int registrasiId;
  final String? patientName;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Anamnesa'),
        backgroundColor: AppColors.card,
        foregroundColor: AppColors.foreground,
        elevation: 0,
        actions: [
          BlocBuilder<AnamnesaBloc, AnamnesaState>(
            builder: (context, state) {
              if (state is AnamnesaLoaded) {
                return IconButton(
                  onPressed: () => _navigateToForm(context, state.anamnesa),
                  icon: const Icon(
                    Icons.edit_rounded,
                    color: AppColors.primary,
                  ),
                );
              }
              return const SizedBox.shrink();
            },
          ),
        ],
      ),
      body: BlocConsumer<AnamnesaBloc, AnamnesaState>(
        listener: (context, state) {
          if (state is AnamnesaSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppColors.statusSuccess,
              ),
            );
          } else if (state is AnamnesaError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppColors.destructive,
              ),
            );
          }
        },
        builder: (context, state) {
          if (state is AnamnesaLoading) {
            return _buildSkeleton();
          }

          if (state is AnamnesaError) {
            return _buildError(context, state.message);
          }

          if (state is AnamnesaEmpty) {
            return _buildEmpty(context);
          }

          if (state is AnamnesaLoaded) {
            return _buildContent(context, state.anamnesa);
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }

  void _navigateToForm(BuildContext context, Anamnesa? anamnesa) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) =>
            AnamnesaFormPage(registrasiId: registrasiId, anamnesa: anamnesa),
      ),
    );
    if (result == true && context.mounted) {
      context.read<AnamnesaBloc>().add(
        LoadAnamnesaEvent(registrasiId: registrasiId),
      );
    }
  }

  Widget _buildSkeleton() {
    return Padding(
      padding: AppSpacing.pagePadding,
      child: Column(
        children: const [
          AppSkeleton(height: 150),
          SizedBox(height: 16),
          AppSkeleton(height: 200),
          SizedBox(height: 16),
          AppSkeleton(height: 150),
        ],
      ),
    );
  }

  Widget _buildError(BuildContext context, String message) {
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
          Text(message, textAlign: TextAlign.center),
          const SizedBox(height: 16),
          AppButton(
            onPressed: () {
              context.read<AnamnesaBloc>().add(
                LoadAnamnesaEvent(registrasiId: registrasiId),
              );
            },
            child: const Text('Coba Lagi'),
          ),
        ],
      ),
    );
  }

  Widget _buildEmpty(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.medical_information_outlined,
              size: 64,
              color: AppColors.mutedForeground.withValues(alpha: 0.3),
            ),
            const SizedBox(height: 16),
            Text(
              'Belum Ada Anamnesa',
              style: AppTypography.h3.copyWith(color: AppColors.foreground),
            ),
            const SizedBox(height: 8),
            Text(
              'Data anamnesa belum diisi untuk registrasi ini.',
              style: AppTypography.body.copyWith(
                color: AppColors.mutedForeground,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            AppButton(
              onPressed: () => _navigateToForm(context, null),
              icon: Icons.add_rounded,
              child: const Text('Tambah Anamnesa'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context, Anamnesa anamnesa) {
    return SingleChildScrollView(
      padding: AppSpacing.pagePadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Patient info header
          if (patientName != null)
            Container(
              padding: const EdgeInsets.all(16),
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                borderRadius: AppRadius.borderRadiusLg,
                border: Border.all(
                  color: AppColors.primary.withValues(alpha: 0.2),
                ),
              ),
              child: Row(
                children: [
                  Icon(Icons.person_rounded, color: AppColors.primary),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      patientName!,
                      style: AppTypography.h4.copyWith(
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ],
              ),
            ),

          // Chief Complaint
          _buildSection(
            'Keluhan Utama',
            Icons.speaker_notes_rounded,
            anamnesa.keluhan ?? '-',
          ),

          // Vital Signs
          AppCard(
            title: 'Tanda Vital',
            content: Column(
              children: [
                _buildInfoGrid([
                  _InfoItem('Tekanan Darah', anamnesa.tekananDarah ?? '-'),
                  _InfoItem(
                    'Suhu',
                    anamnesa.suhu != null ? '${anamnesa.suhu}°C' : '-',
                  ),
                  _InfoItem(
                    'Nadi',
                    anamnesa.nadi != null ? '${anamnesa.nadi} x/menit' : '-',
                  ),
                  _InfoItem(
                    'Pernapasan',
                    anamnesa.pernapasan != null
                        ? '${anamnesa.pernapasan} x/menit'
                        : '-',
                  ),
                ]),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Physical Measurements
          AppCard(
            title: 'Pengukuran Fisik',
            content: Column(
              children: [
                _buildInfoGrid([
                  _InfoItem(
                    'Berat Badan',
                    anamnesa.beratBadan != null
                        ? '${anamnesa.beratBadan} kg'
                        : '-',
                  ),
                  _InfoItem(
                    'Tinggi Badan',
                    anamnesa.tinggiBadan != null
                        ? '${anamnesa.tinggiBadan} cm'
                        : '-',
                  ),
                  _InfoItem('IMT', anamnesa.imt ?? '-'),
                  _InfoItem(
                    'Lingkar Kepala',
                    anamnesa.lingkarKepala != null
                        ? '${anamnesa.lingkarKepala} cm'
                        : '-',
                  ),
                ]),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Medical History
          AppCard(
            title: 'Riwayat Medis',
            content: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildInfoRow('Riwayat Penyakit', anamnesa.riwayat ?? '-'),
                const SizedBox(height: 12),
                _buildInfoRow('Riwayat Alergi', anamnesa.riwayatAlergi ?? '-'),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Conditions
          if (_hasConditions(anamnesa))
            AppCard(
              title: 'Kondisi',
              content: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  if (anamnesa.hipertermia == true)
                    _buildConditionChip('Hipertermia'),
                  if (anamnesa.nyeriKronik == true)
                    _buildConditionChip('Nyeri Kronik'),
                  if (anamnesa.nyeriAkut == true)
                    _buildConditionChip('Nyeri Akut'),
                  if (anamnesa.mual == true) _buildConditionChip('Mual'),
                  if (anamnesa.gangguanPerfusi == true)
                    _buildConditionChip('Gangguan Perfusi'),
                  if (anamnesa.gangguanCairan == true)
                    _buildConditionChip('Gangguan Cairan'),
                ],
              ),
            ),
          if (_hasConditions(anamnesa)) const SizedBox(height: 16),

          // Clinical Notes
          if (anamnesa.pemeriksaanFisik != null || anamnesa.diagnosis != null)
            AppCard(
              title: 'Catatan Klinis',
              content: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (anamnesa.pemeriksaanFisik != null) ...[
                    _buildInfoRow(
                      'Pemeriksaan Fisik',
                      anamnesa.pemeriksaanFisik!,
                    ),
                    const SizedBox(height: 12),
                  ],
                  if (anamnesa.diagnosis != null) ...[
                    _buildInfoRow('Diagnosis', anamnesa.diagnosis!),
                    const SizedBox(height: 12),
                  ],
                  if (anamnesa.rencanaDanTerapi != null)
                    _buildInfoRow(
                      'Rencana & Terapi',
                      anamnesa.rencanaDanTerapi!,
                    ),
                ],
              ),
            ),

          const SizedBox(height: 32),
        ],
      ),
    );
  }

  bool _hasConditions(Anamnesa anamnesa) {
    return anamnesa.hipertermia == true ||
        anamnesa.nyeriKronik == true ||
        anamnesa.nyeriAkut == true ||
        anamnesa.mual == true ||
        anamnesa.gangguanPerfusi == true ||
        anamnesa.gangguanCairan == true;
  }

  Widget _buildSection(String title, IconData icon, String content) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: AppRadius.borderRadiusLg,
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 20, color: AppColors.primary),
              const SizedBox(width: 8),
              Text(
                title,
                style: AppTypography.h4.copyWith(color: AppColors.foreground),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            content,
            style: AppTypography.body.copyWith(color: AppColors.foreground),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoGrid(List<_InfoItem> items) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      childAspectRatio: 2.5,
      crossAxisSpacing: 12,
      mainAxisSpacing: 8,
      children: items
          .map(
            (item) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  item.label,
                  style: AppTypography.caption.copyWith(
                    color: AppColors.mutedForeground,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  item.value,
                  style: AppTypography.body.copyWith(
                    color: AppColors.foreground,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          )
          .toList(),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTypography.caption.copyWith(
            color: AppColors.mutedForeground,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: AppTypography.body.copyWith(color: AppColors.foreground),
        ),
      ],
    );
  }

  Widget _buildConditionChip(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.destructive.withValues(alpha: 0.1),
        borderRadius: AppRadius.borderRadiusFull,
        border: Border.all(color: AppColors.destructive.withValues(alpha: 0.3)),
      ),
      child: Text(
        label,
        style: AppTypography.caption.copyWith(
          color: AppColors.destructive,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}

class _InfoItem {
  const _InfoItem(this.label, this.value);
  final String label;
  final String value;
}
