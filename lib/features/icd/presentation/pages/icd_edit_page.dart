import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/app_decorations.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/network/api_client.dart';
import '../../domain/entities/icd.dart';
import '../bloc/icd_bloc.dart';
import '../bloc/icd_event_state.dart';

/// Page for editing an ICD attached to a registration.
class IcdEditPage extends StatelessWidget {
  const IcdEditPage({
    super.key,
    required this.registrasiId,
    required this.icd,
  });

  final int registrasiId;
  final Icd icd;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => IcdBloc(apiClient: context.read<ApiClient>()),
      child: _IcdEditView(
        registrasiId: registrasiId,
        icd: icd,
      ),
    );
  }
}

class _IcdEditView extends StatefulWidget {
  const _IcdEditView({
    required this.registrasiId,
    required this.icd,
  });

  final int registrasiId;
  final Icd icd;

  @override
  State<_IcdEditView> createState() => _IcdEditViewState();
}

class _IcdEditViewState extends State<_IcdEditView> {
  late bool _isPrimary;
  late String _kasus;

  @override
  void initState() {
    super.initState();
    _isPrimary = widget.icd.pivot?.isPrimary ?? false;
    _kasus = widget.icd.pivot?.kasus ?? 'Baru';
  }

  void _updateIcd() {
    context.read<IcdBloc>().add(
      UpdateIcdEvent(
        registrasiId: widget.registrasiId,
        icdId: widget.icd.id,
        isPrimary: _isPrimary,
        kasus: _kasus,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<IcdBloc, IcdState>(
      listener: (context, state) {
        if (state is IcdSuccess) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: AppColors.statusSuccess,
            ),
          );
          Navigator.pop(context, true); // Return true to refresh
        } else if (state is IcdError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: AppColors.destructive,
            ),
          );
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: const Text('Edit Diagnosis (ICD)'),
          backgroundColor: AppColors.card,
          foregroundColor: AppColors.foreground,
          elevation: 0,
        ),
        body: SingleChildScrollView(
          padding: AppSpacing.pagePadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Selected ICD Card (readonly)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  borderRadius: AppRadius.borderRadiusLg,
                  border: Border.all(
                    color: AppColors.primary.withValues(alpha: 0.3),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.icd.kode,
                      style: AppTypography.h4.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      widget.icd.nama,
                      style: AppTypography.body.copyWith(
                        color: AppColors.foreground,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Options
              Text(
                'Opsi Diagnosis',
                style: AppTypography.h4.copyWith(color: AppColors.foreground),
              ),
              const SizedBox(height: 16),

              // Is Primary
              SwitchListTile(
                value: _isPrimary,
                onChanged: (value) => setState(() => _isPrimary = value),
                title: const Text('Diagnosis Utama'),
                subtitle: const Text('Tandai sebagai diagnosis primer'),
                activeThumbColor: AppColors.primary,
                contentPadding: EdgeInsets.zero,
              ),

              const SizedBox(height: 16),

              // Kasus Type
              Text(
                'Jenis Kasus',
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.foreground,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  _buildKasusChip('Baru'),
                  const SizedBox(width: 8),
                  _buildKasusChip('Lama'),
                ],
              ),
            ],
          ),
        ),
        bottomNavigationBar: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.card,
            border: Border(top: BorderSide(color: AppColors.border)),
          ),
          child: SafeArea(
            child: BlocBuilder<IcdBloc, IcdState>(
              builder: (context, state) {
                return AppButton(
                  onPressed: _updateIcd,
                  isLoading: state is IcdProcessing,
                  fullWidth: true,
                  child: const Text('Simpan Perubahan'),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildKasusChip(String label) {
    final isSelected = _kasus == label;
    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (_) => setState(() => _kasus = label),
      selectedColor: AppColors.primary.withValues(alpha: 0.15),
      checkmarkColor: AppColors.primary,
      labelStyle: AppTypography.bodySmall.copyWith(
        color: isSelected ? AppColors.primary : AppColors.foreground,
        fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
      ),
      side: BorderSide(
        color: isSelected ? AppColors.primary : AppColors.border,
      ),
    );
  }
}
