import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/app_decorations.dart';
import '../../domain/entities/pasien.dart';
import '../../domain/entities/ai_analysis.dart';
import '../../domain/repositories/pasien_repository.dart';
import '../bloc/ai_analysis_bloc.dart';

class AiAnalysisPage extends StatelessWidget {
  const AiAnalysisPage({
    super.key,
    required this.pasien,
    required this.registrationCount,
  });

  final Pasien pasien;
  final int registrationCount;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          AiAnalysisBloc(repository: context.read<PasienRepository>())..add(
            FetchAiAnalysisEvent(
              pasienId: pasien.id,
              registrationsCount: registrationCount,
            ),
          ),
      child: _AiAnalysisView(
        pasien: pasien,
        registrationCount: registrationCount,
      ),
    );
  }
}

class _AiAnalysisView extends StatelessWidget {
  const _AiAnalysisView({
    required this.pasien,
    required this.registrationCount,
  });

  final Pasien pasien;
  final int registrationCount;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.card,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.foreground),
          onPressed: () => Navigator.pop(context),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Analisis AI Pasien',
              style: AppTypography.h4.copyWith(color: AppColors.foreground),
            ),
            Text(
              pasien.nama,
              style: AppTypography.caption.copyWith(
                color: AppColors.mutedForeground,
              ),
            ),
          ],
        ),
        actions: [
          BlocBuilder<AiAnalysisBloc, AiAnalysisState>(
            builder: (context, state) {
              if (state is AiAnalysisLoaded) {
                return IconButton(
                  icon: const Icon(
                    Icons.refresh_rounded,
                    color: AppColors.primary,
                  ),
                  onPressed: () {
                    context.read<AiAnalysisBloc>().add(
                      FetchAiAnalysisEvent(
                        pasienId: pasien.id,
                        registrationsCount: registrationCount,
                      ),
                    );
                  },
                );
              }
              return const SizedBox.shrink();
            },
          ),
        ],
      ),
      body: BlocBuilder<AiAnalysisBloc, AiAnalysisState>(
        builder: (context, state) {
          if (state is AiAnalysisLoading) {
            return const _LoadingState();
          } else if (state is AiAnalysisError) {
            return _ErrorState(message: state.message);
          } else if (state is AiAnalysisLoaded) {
            return _Content(
              analysis: state.analysis,
              pasien: pasien,
              registrationCount: registrationCount,
            );
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }
}

class _LoadingState extends StatelessWidget {
  const _LoadingState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.card,
              shape: BoxShape.circle,
              boxShadow: AppShadows.md,
            ),
            child: const CircularProgressIndicator(),
          ),
          const SizedBox(height: 24),
          Text(
            'Menganalisis Data...',
            style: AppTypography.h3.copyWith(color: AppColors.foreground),
          ),
          const SizedBox(height: 8),
          Text(
            'AI sedang mempelajari riwayat medis pasien',
            style: AppTypography.body.copyWith(
              color: AppColors.mutedForeground,
            ),
          ),
        ],
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline_rounded,
              size: 48,
              color: AppColors.destructive,
            ),
            const SizedBox(height: 16),
            Text(
              'Gagal Melakukan Analisis',
              style: AppTypography.h3.copyWith(color: AppColors.destructive),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: AppTypography.body.copyWith(
                color: AppColors.mutedForeground,
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {
                // Retry logic handled by parent via setState or Bloc event injection if needed
                // For now user can use AppBar refresh
                Navigator.pop(context);
              },
              child: const Text('Kembali'),
            ),
          ],
        ),
      ),
    );
  }
}

class _Content extends StatelessWidget {
  const _Content({
    required this.analysis,
    required this.pasien,
    required this.registrationCount,
  });

  final AiAnalysis analysis;
  final Pasien pasien;
  final int registrationCount;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: AppSpacing.pagePadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header Info
          _buildHeaderInfo(),
          const SizedBox(height: 24),

          // Risk Overview Card
          _RiskLevelCard(data: analysis.hasil),
          const SizedBox(height: 16),

          // Technical Details
          _TechnicalDetailsCard(
            analysis: analysis,
            regCount: registrationCount,
          ),
          const SizedBox(height: 24),

          // Key Findings
          _buildSectionTitle(Icons.assessment_outlined, 'Temuan Utama'),
          const SizedBox(height: 12),
          ...analysis.hasil.keyFindings.map(
            (f) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _FindingCard(finding: f),
            ),
          ),
          const SizedBox(height: 24),

          // Recommendations
          _buildSectionTitle(Icons.lightbulb_outline, 'Rekomendasi'),
          const SizedBox(height: 12),
          ...analysis.hasil.recommendations.map(
            (r) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _RecommendationCard(recommendation: r),
            ),
          ),

          const SizedBox(height: 24),
          _DisclaimerCard(),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildHeaderInfo() {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.person_outline,
                size: 14,
                color: AppColors.primary,
              ),
              const SizedBox(width: 6),
              Text(
                pasien.nama,
                style: AppTypography.caption.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.description_outlined,
                size: 14,
                color: AppColors.mutedForeground,
              ),
              const SizedBox(width: 6),
              Text(
                '$registrationCount Registrasi',
                style: AppTypography.caption.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppColors.mutedForeground,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSectionTitle(IconData icon, String title) {
    return Row(
      children: [
        Icon(icon, size: 20, color: AppColors.mutedForeground),
        const SizedBox(width: 8),
        Text(
          title,
          style: AppTypography.h4.copyWith(color: AppColors.foreground),
        ),
      ],
    );
  }
}

class _RiskLevelCard extends StatelessWidget {
  const _RiskLevelCard({required this.data});

  final AnalysisData data;

  @override
  Widget build(BuildContext context) {
    final isHigh = data.riskLevel == 'HIGH';
    final isModerate = data.riskLevel == 'MODERATE';

    final color = isHigh
        ? AppColors.destructive
        : isModerate
        ? AppColors.amber
        : AppColors.statusSuccess;

    final bgColor = isHigh
        ? AppColors.destructive.withValues(alpha: 0.05)
        : isModerate
        ? AppColors.amber.withValues(alpha: 0.05)
        : AppColors.statusSuccess.withValues(alpha: 0.05);

    final borderColor = isHigh
        ? AppColors.destructive.withValues(alpha: 0.2)
        : isModerate
        ? AppColors.amber.withValues(alpha: 0.2)
        : AppColors.statusSuccess.withValues(alpha: 0.2);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: AppRadius.borderRadiusXl,
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(Icons.warning_amber_rounded, color: color, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    'LEVEL RISIKO',
                    style: AppTypography.caption.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppColors.mutedForeground,
                      letterSpacing: 1,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: color.withValues(alpha: 0.2)),
                ),
                child: Text(
                  'Skor: ${data.riskScore}/100',
                  style: AppTypography.tiny.copyWith(
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                data.riskLevel,
                style: AppTypography.h1.copyWith(
                  fontWeight: FontWeight.w900,
                  color: color,
                  height: 1,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: data.riskScore / 100,
              backgroundColor: AppColors.card,
              color: color,
              minHeight: 8,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            isHigh
                ? 'Pasien memerlukan intervensi segera. Perhatikan rekomendasi prioritas tinggi.'
                : isModerate
                ? 'Pasien memerlukan pemantauan lebih ketat dan evaluasi rutin.'
                : 'Pasien dalam kondisi stabil dengan risiko rendah.',
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.mutedForeground,
            ),
          ),
        ],
      ),
    );
  }
}

class _TechnicalDetailsCard extends StatelessWidget {
  const _TechnicalDetailsCard({required this.analysis, required this.regCount});

  final AiAnalysis analysis;
  final int regCount;

  @override
  Widget build(BuildContext context) {
    return Container(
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
              const Icon(
                Icons.memory,
                size: 16,
                color: AppColors.mutedForeground,
              ),
              const SizedBox(width: 8),
              Text(
                'DETAIL TEKNIS',
                style: AppTypography.caption.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppColors.mutedForeground,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _buildDetailItem('Model AI', analysis.modelDigunakan),
              _buildDetailItem('Data', '$regCount Registrasi'),
              _buildDetailItem('Waktu', '${analysis.waktuResponsMs ?? "-"} ms'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDetailItem(String label, String value) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: AppTypography.tiny.copyWith(
              color: AppColors.mutedForeground,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: AppTypography.caption.copyWith(
              fontWeight: FontWeight.bold,
              color: AppColors.foreground,
            ),
          ),
        ],
      ),
    );
  }
}

class _FindingCard extends StatelessWidget {
  const _FindingCard({required this.finding});

  final AnalysisFinding finding;

  @override
  Widget build(BuildContext context) {
    final isHigh = finding.severity == 'high';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: AppRadius.borderRadiusLg,
        border: Border.all(color: AppColors.border),
        boxShadow: AppShadows.sm,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.border),
            ),
            child: const Icon(
              Icons.trending_up,
              size: 20,
              color: AppColors.mutedForeground,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  finding.finding,
                  style: AppTypography.body.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppColors.foreground,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    _buildBadge(
                      label: 'Risiko: ${finding.severity.toUpperCase()}',
                      color: isHigh
                          ? AppColors.destructive
                          : AppColors.secondary,
                    ),
                    _buildBadge(
                      label: finding.category
                          .replaceAll('_', ' ')
                          .toUpperCase(),
                      color: AppColors.mutedForeground,
                      outline: true,
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  'Sumber: ${finding.dataSource}',
                  style: AppTypography.tiny.copyWith(
                    color: AppColors.mutedForeground,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBadge({
    required String label,
    required Color color,
    bool outline = false,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: outline ? Colors.transparent : color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(
          color: outline ? color.withValues(alpha: 0.3) : Colors.transparent,
        ),
      ),
      child: Text(
        label,
        style: AppTypography.tiny.copyWith(
          fontWeight: FontWeight.bold,
          color: color,
        ),
      ),
    );
  }
}

class _RecommendationCard extends StatelessWidget {
  const _RecommendationCard({required this.recommendation});

  final AnalysisRecommendation recommendation;

  @override
  Widget build(BuildContext context) {
    final isHigh = recommendation.priority == 'high';
    final color = isHigh ? AppColors.destructive : AppColors.primary;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: AppRadius.borderRadiusLg,
        border: Border.all(color: AppColors.border),
        // hover style simulation not needed for mobile
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(
              Icons.build_outlined,
              size: 20,
              color: Colors.white,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  recommendation.action,
                  style: AppTypography.body.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppColors.foreground,
                  ),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        'PRIORITAS ${recommendation.priority.toUpperCase()}',
                        style: AppTypography.tiny.copyWith(
                          fontWeight: FontWeight.bold,
                          color: color,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  recommendation.rationale,
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.mutedForeground,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DisclaimerCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.statusInfo.withValues(alpha: 0.1),
        borderRadius: AppRadius.borderRadiusLg,
        border: Border.all(color: AppColors.statusInfo.withValues(alpha: 0.2)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline, color: AppColors.statusInfo, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Informasi Penting',
                  style: AppTypography.bodySmall.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppColors.statusInfo,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Analisis ini dihasilkan oleh AI sbg alat bantu. Rekomendasi harus dikonfirmasi oleh tenaga medis berwenang.',
                  style: AppTypography.tiny.copyWith(
                    color: AppColors.statusInfo.withValues(alpha: 0.8),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
