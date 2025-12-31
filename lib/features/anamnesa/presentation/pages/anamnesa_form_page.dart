import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/app_decorations.dart';
import '../../../../core/widgets/app_input.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/utils/validators.dart';
import '../../domain/entities/anamnesa.dart';
import '../../data/models/anamnesa_model.dart';
import '../bloc/anamnesa_bloc.dart';
import '../bloc/anamnesa_event_state.dart';

/// Form page for creating or editing Anamnesa.
class AnamnesaFormPage extends StatelessWidget {
  const AnamnesaFormPage({
    super.key,
    required this.registrasiId,
    this.anamnesa,
  });

  final int registrasiId;
  final Anamnesa? anamnesa;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => AnamnesaBloc(apiClient: context.read<ApiClient>()),
      child: _AnamnesaFormView(registrasiId: registrasiId, anamnesa: anamnesa),
    );
  }
}

class _AnamnesaFormView extends StatefulWidget {
  const _AnamnesaFormView({required this.registrasiId, this.anamnesa});

  final int registrasiId;
  final Anamnesa? anamnesa;

  @override
  State<_AnamnesaFormView> createState() => _AnamnesaFormViewState();
}

class _AnamnesaFormViewState extends State<_AnamnesaFormView> {
  final _formKey = GlobalKey<FormState>();

  // Controllers for all fields
  late TextEditingController _keluhanController;
  late TextEditingController _tekananDarahController;
  late TextEditingController _suhuController;
  late TextEditingController _nadiController;
  late TextEditingController _pernapasanController;
  late TextEditingController _beratBadanController;
  late TextEditingController _tinggiBadanController;
  late TextEditingController _riwayatController;
  late TextEditingController _riwayatAlergiController;
  late TextEditingController _pemeriksaanFisikController;
  late TextEditingController _diagnosisController;
  late TextEditingController _rencanaTerapiController;

  // Boolean conditions
  bool _hipertermia = false;
  bool _nyeriKronik = false;
  bool _nyeriAkut = false;
  bool _mual = false;
  bool _gangguanPerfusi = false;
  bool _gangguanCairan = false;

  bool get _isEditing => widget.anamnesa != null;

  @override
  void initState() {
    super.initState();
    final a = widget.anamnesa;
    
    _keluhanController = TextEditingController(text: a?.keluhan ?? '');
    _tekananDarahController = TextEditingController(text: a?.tekananDarah ?? '');
    _suhuController = TextEditingController(text: a?.suhu ?? '');
    _nadiController = TextEditingController(text: a?.nadi ?? '');
    _pernapasanController = TextEditingController(text: a?.pernapasan ?? '');
    _beratBadanController = TextEditingController(text: a?.beratBadan ?? '');
    _tinggiBadanController = TextEditingController(text: a?.tinggiBadan ?? '');
    _riwayatController = TextEditingController(text: a?.riwayat ?? '');
    _riwayatAlergiController = TextEditingController(text: a?.riwayatAlergi ?? '');
    _pemeriksaanFisikController = TextEditingController(text: a?.pemeriksaanFisik ?? '');
    _diagnosisController = TextEditingController(text: a?.diagnosis ?? '');
    _rencanaTerapiController = TextEditingController(text: a?.rencanaDanTerapi ?? '');

    _hipertermia = a?.hipertermia ?? false;
    _nyeriKronik = a?.nyeriKronik ?? false;
    _nyeriAkut = a?.nyeriAkut ?? false;
    _mual = a?.mual ?? false;
    _gangguanPerfusi = a?.gangguanPerfusi ?? false;
    _gangguanCairan = a?.gangguanCairan ?? false;
  }

  @override
  void dispose() {
    _keluhanController.dispose();
    _tekananDarahController.dispose();
    _suhuController.dispose();
    _nadiController.dispose();
    _pernapasanController.dispose();
    _beratBadanController.dispose();
    _tinggiBadanController.dispose();
    _riwayatController.dispose();
    _riwayatAlergiController.dispose();
    _pemeriksaanFisikController.dispose();
    _diagnosisController.dispose();
    _rencanaTerapiController.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      final anamnesaModel = AnamnesaModel(
        id: widget.anamnesa?.id ?? 0,
        registrasiId: widget.registrasiId,
        keluhan: _keluhanController.text.isEmpty ? null : _keluhanController.text,
        tekananDarah: _tekananDarahController.text.isEmpty ? null : _tekananDarahController.text,
        suhu: _suhuController.text.isEmpty ? null : _suhuController.text,
        nadi: _nadiController.text.isEmpty ? null : _nadiController.text,
        pernapasan: _pernapasanController.text.isEmpty ? null : _pernapasanController.text,
        beratBadan: _beratBadanController.text.isEmpty ? null : _beratBadanController.text,
        tinggiBadan: _tinggiBadanController.text.isEmpty ? null : _tinggiBadanController.text,
        riwayat: _riwayatController.text.isEmpty ? null : _riwayatController.text,
        riwayatAlergi: _riwayatAlergiController.text.isEmpty ? null : _riwayatAlergiController.text,
        pemeriksaanFisik: _pemeriksaanFisikController.text.isEmpty ? null : _pemeriksaanFisikController.text,
        diagnosis: _diagnosisController.text.isEmpty ? null : _diagnosisController.text,
        rencanaDanTerapi: _rencanaTerapiController.text.isEmpty ? null : _rencanaTerapiController.text,
        hipertermia: _hipertermia,
        nyeriKronik: _nyeriKronik,
        nyeriAkut: _nyeriAkut,
        mual: _mual,
        gangguanPerfusi: _gangguanPerfusi,
        gangguanCairan: _gangguanCairan,
      );

      if (_isEditing) {
        context.read<AnamnesaBloc>().add(UpdateAnamnesaEvent(
          id: widget.anamnesa!.id,
          anamnesa: anamnesaModel,
        ));
      } else {
        context.read<AnamnesaBloc>().add(CreateAnamnesaEvent(
          registrasiId: widget.registrasiId,
          anamnesa: anamnesaModel,
        ));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AnamnesaBloc, AnamnesaState>(
      listener: (context, state) {
        if (state is AnamnesaSuccess) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: AppColors.statusSuccess,
            ),
          );
          Navigator.pop(context, true);
        } else if (state is AnamnesaError) {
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
          title: Text(_isEditing ? 'Edit Anamnesa' : 'Tambah Anamnesa'),
          backgroundColor: AppColors.card,
          foregroundColor: AppColors.foreground,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.close_rounded),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        body: Form(
          key: _formKey,
          child: ListView(
            padding: AppSpacing.pagePadding,
            children: [
              // Chief Complaint
              _buildSectionHeader('Keluhan Utama', Icons.speaker_notes_rounded),
              AppTextArea(
                controller: _keluhanController,
                hint: 'Jelaskan keluhan pasien...',
                validator: Validators.required,
                maxLines: 4,
              ),
              const SizedBox(height: 24),

              // Vital Signs
              _buildSectionHeader('Tanda Vital', Icons.monitor_heart_rounded),
              Row(
                children: [
                  Expanded(
                    child: AppInput(
                      controller: _tekananDarahController,
                      label: 'Tekanan Darah',
                      hint: '120/80',
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: AppInput(
                      controller: _suhuController,
                      label: 'Suhu (°C)',
                      hint: '36.5',
                      keyboardType: TextInputType.number,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: AppInput(
                      controller: _nadiController,
                      label: 'Nadi (x/menit)',
                      hint: '80',
                      keyboardType: TextInputType.number,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: AppInput(
                      controller: _pernapasanController,
                      label: 'Pernapasan (x/menit)',
                      hint: '20',
                      keyboardType: TextInputType.number,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Physical Measurements
              _buildSectionHeader('Pengukuran Fisik', Icons.straighten_rounded),
              Row(
                children: [
                  Expanded(
                    child: AppInput(
                      controller: _beratBadanController,
                      label: 'Berat Badan (kg)',
                      hint: '60',
                      keyboardType: TextInputType.number,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: AppInput(
                      controller: _tinggiBadanController,
                      label: 'Tinggi Badan (cm)',
                      hint: '165',
                      keyboardType: TextInputType.number,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Medical History
              _buildSectionHeader('Riwayat Medis', Icons.history_rounded),
              AppTextArea(
                controller: _riwayatController,
                label: 'Riwayat Penyakit',
                hint: 'Riwayat penyakit terdahulu...',
                maxLines: 3,
              ),
              const SizedBox(height: 12),
              AppInput(
                controller: _riwayatAlergiController,
                label: 'Riwayat Alergi',
                hint: 'Obat, makanan, dll...',
              ),
              const SizedBox(height: 24),

              // Conditions
              _buildSectionHeader('Kondisi', Icons.warning_amber_rounded),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _buildConditionChip('Hipertermia', _hipertermia, (v) => setState(() => _hipertermia = v)),
                  _buildConditionChip('Nyeri Kronik', _nyeriKronik, (v) => setState(() => _nyeriKronik = v)),
                  _buildConditionChip('Nyeri Akut', _nyeriAkut, (v) => setState(() => _nyeriAkut = v)),
                  _buildConditionChip('Mual', _mual, (v) => setState(() => _mual = v)),
                  _buildConditionChip('Gangguan Perfusi', _gangguanPerfusi, (v) => setState(() => _gangguanPerfusi = v)),
                  _buildConditionChip('Gangguan Cairan', _gangguanCairan, (v) => setState(() => _gangguanCairan = v)),
                ],
              ),
              const SizedBox(height: 24),

              // Clinical Notes
              _buildSectionHeader('Catatan Klinis', Icons.edit_note_rounded),
              AppTextArea(
                controller: _pemeriksaanFisikController,
                label: 'Pemeriksaan Fisik',
                hint: 'Hasil pemeriksaan fisik...',
                maxLines: 3,
              ),
              const SizedBox(height: 12),
              AppTextArea(
                controller: _diagnosisController,
                label: 'Diagnosis',
                hint: 'Diagnosis pasien...',
                maxLines: 3,
              ),
              const SizedBox(height: 12),
              AppTextArea(
                controller: _rencanaTerapiController,
                label: 'Rencana & Terapi',
                hint: 'Rencana perawatan dan terapi...',
                maxLines: 3,
              ),

              const SizedBox(height: 32),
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
            child: BlocBuilder<AnamnesaBloc, AnamnesaState>(
              builder: (context, state) {
                return AppButton(
                  onPressed: _submit,
                  isLoading: state is AnamnesaProcessing,
                  fullWidth: true,
                  child: Text(_isEditing ? 'Simpan Perubahan' : 'Simpan Anamnesa'),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(icon, size: 20, color: AppColors.primary),
          const SizedBox(width: 8),
          Text(
            title,
            style: AppTypography.h4.copyWith(
              color: AppColors.foreground,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildConditionChip(String label, bool selected, ValueChanged<bool> onChanged) {
    return FilterChip(
      label: Text(label),
      selected: selected,
      onSelected: onChanged,
      selectedColor: AppColors.destructive.withValues(alpha: 0.15),
      checkmarkColor: AppColors.destructive,
      labelStyle: AppTypography.bodySmall.copyWith(
        color: selected ? AppColors.destructive : AppColors.foreground,
        fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
      ),
      side: BorderSide(
        color: selected ? AppColors.destructive : AppColors.border,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.borderRadiusMd,
      ),
    );
  }
}
