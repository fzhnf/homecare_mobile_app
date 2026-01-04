import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/app_decorations.dart';
import '../../../../core/widgets/app_input.dart';
import '../../../../core/widgets/app_button.dart';
import '../../domain/repositories/tindakan_repository.dart';
import '../../domain/entities/tindakan.dart';
import '../bloc/tindakan_bloc.dart';
import '../bloc/tindakan_event_state.dart';

/// Page for editing an existing Tindakan attached to a registration.
class TindakanEditPage extends StatelessWidget {
  const TindakanEditPage({
    super.key,
    required this.registrasiId,
    required this.tindakan,
  });

  final int registrasiId;
  final Tindakan tindakan;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => TindakanBloc(repository: context.read<TindakanRepository>()),
      child: _TindakanEditView(registrasiId: registrasiId, tindakan: tindakan),
    );
  }
}

class _TindakanEditView extends StatefulWidget {
  const _TindakanEditView({required this.registrasiId, required this.tindakan});

  final int registrasiId;
  final Tindakan tindakan;

  @override
  State<_TindakanEditView> createState() => _TindakanEditViewState();
}

class _TindakanEditViewState extends State<_TindakanEditView> {
  late TextEditingController _petugasController;
  late TextEditingController _keteranganController;
  late TextEditingController _jumlahController;
  late TextEditingController _diskonController;
  late bool _isFree;

  @override
  void initState() {
    super.initState();
    final pivot = widget.tindakan.pivot!;
    _petugasController = TextEditingController(text: pivot.petugasNama);
    _keteranganController = TextEditingController(text: pivot.keterangan ?? '');
    _jumlahController = TextEditingController(text: pivot.jumlah.toString());
    _diskonController = TextEditingController(
      text: pivot.diskon.toStringAsFixed(0),
    ); // Integer string if possible
    _isFree = pivot.isFree;
  }

  @override
  void dispose() {
    _petugasController.dispose();
    _keteranganController.dispose();
    _jumlahController.dispose();
    _diskonController.dispose();
    super.dispose();
  }

  void _saveChanges() {
    final jumlah = int.tryParse(_jumlahController.text) ?? 1;
    final diskon = double.tryParse(_diskonController.text) ?? 0.0;

    context.read<TindakanBloc>().add(
      UpdateRegistrasiTindakanEvent(
        registrasiId: widget.registrasiId,
        tindakanId: widget.tindakan.id,
        jumlah: jumlah,
        diskon: diskon,
        petugasNama: _petugasController.text,
        keterangan: _keteranganController.text.isNotEmpty
            ? _keteranganController.text
            : null,
        isFree: _isFree,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<TindakanBloc, TindakanState>(
      listener: (context, state) {
        if (state is TindakanSuccess) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: AppColors.statusSuccess,
            ),
          );
          Navigator.pop(context, true); // Return true to refresh
        } else if (state is TindakanError) {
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
          title: const Text('Edit Tindakan'),
          backgroundColor: AppColors.card,
          foregroundColor: AppColors.foreground,
          elevation: 0,
        ),
        body: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: AppSpacing.pagePadding,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Selected Tindakan Card (Read-only info)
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
                            widget.tindakan.kode,
                            style: AppTypography.h4.copyWith(
                              color: AppColors.primary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            widget.tindakan.deskripsi,
                            style: AppTypography.body.copyWith(
                              color: AppColors.foreground,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            widget.tindakan.formattedTarif,
                            style: AppTypography.h4.copyWith(
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Options Header
                    Text(
                      'Detail Layanan',
                      style: AppTypography.h4.copyWith(
                        color: AppColors.foreground,
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Form Fields
                    AppInput(
                      controller: _petugasController,
                      label: 'Petugas Pelaksana',
                      hint: 'Nama petugas (e.g. Dokter/Perawat)',
                    ),
                    const SizedBox(height: 16),

                    Row(
                      children: [
                        Expanded(
                          child: AppInput(
                            controller: _jumlahController,
                            label: 'Jumlah',
                            keyboardType: TextInputType.number,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: AppInput(
                            controller: _diskonController,
                            label: 'Diskon (Rp)',
                            keyboardType: TextInputType.number,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    AppInput(
                      controller: _keteranganController,
                      label: 'Keterangan Tambahan', // Optional
                      hint: 'Catatan tambahan jika ada',
                    ),
                    const SizedBox(height: 24),

                    // Is Free Switch
                    SwitchListTile(
                      value: _isFree,
                      onChanged: (value) => setState(() => _isFree = value),
                      title: const Text('Gratis (Free)'),
                      subtitle: const Text(
                        'Tandai layanan ini sebagai gratis (Rp 0)',
                      ),
                      activeThumbColor: AppColors.primary,
                      contentPadding: EdgeInsets.zero,
                    ),
                  ],
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.card,
                border: Border(top: BorderSide(color: AppColors.border)),
              ),
              child: SafeArea(
                child: BlocBuilder<TindakanBloc, TindakanState>(
                  builder: (context, state) {
                    return AppButton(
                      onPressed: _saveChanges,
                      isLoading: state is TindakanProcessing,
                      fullWidth: true,
                      child: const Text('Simpan Perubahan'),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
