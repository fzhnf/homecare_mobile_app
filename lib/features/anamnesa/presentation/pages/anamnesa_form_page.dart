import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/app_decorations.dart';
import '../../../../core/widgets/app_input.dart';
import '../../../../core/widgets/app_select.dart';
import '../../../../core/widgets/app_button.dart';
import '../../domain/repositories/anamnesa_repository.dart';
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
      create: (context) => AnamnesaBloc(repository: context.read<AnamnesaRepository>()),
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

  // Use a ScrollController for smooth scrolling
  final ScrollController _scrollController = ScrollController();

  // --- Controllers ---

  // Vital Signs
  late TextEditingController _keluhanController;
  late TextEditingController _tekananDarahController;
  late TextEditingController _suhuController;
  late TextEditingController _nadiController;
  late TextEditingController _pernapasanController;

  // Antropometri
  late TextEditingController _beratBadanController;
  late TextEditingController _tinggiBadanController;
  late TextEditingController _imtController; // Read-only, auto-calc
  late TextEditingController _lingkarKepalaController;

  // Physical Conditions
  late TextEditingController _alatBantuController;
  late TextEditingController _prothesaController;
  late TextEditingController _cacatTubuhController;
  late TextEditingController _lainnyaController;

  // Assessments
  late TextEditingController _riwayatController;
  late TextEditingController _pemeriksaanFisikController;
  late TextEditingController _diagnosisController;
  late TextEditingController _rencanaTerapiController;
  late TextEditingController _pemeriksaanPenunjangController;

  // Fall Risk & Nutrition & Care Plan (Some are selects, some texts)
  String? _riwayatAlergi; // '0' or '1'
  String? _adl;
  String? _resikoJatuh;
  String? _jalanNafas;
  String? _polaNafas;

  // Conditions (Checkboxes)
  bool _hipertermia = false;
  bool _nyeriKronik = false;
  bool _nyeriAkut = false;
  bool _mual = false;
  bool _gangguanPerfusi = false;
  bool _gangguanCairan = false;

  // Fall Risk
  String? _caraBerjalan; // '0' or '1'
  String? _caraBerjalan2; // '0' or '1'
  String? _menopang; // '0' or '1'
  String? _risiko; // 'tidak_berisiko', 'risiko_rendah', 'risiko_tinggi'

  // Nutrition
  String? _nutrisiBb;
  String? _asupMakan;
  String? _strongKids1; // '0' or '1'
  String? _strongKids2;
  String? _strongKids3;
  String? _strongKids4;

  // Care Plan
  String? _kontrol;
  String? _jenisPerawatan;
  String? _edukasi;
  late TextEditingController _edukasiKetController;
  String? _rencUsiaLanjut;
  String? _rencHmbtnMobil;
  String? _rencLayananMedis;
  String? _rencTergntOrg;

  bool get _isEditing => widget.anamnesa != null;

  @override
  void initState() {
    super.initState();
    final a = widget.anamnesa;

    // Init Controllers
    _keluhanController = TextEditingController(text: a?.keluhan ?? '');
    _tekananDarahController = TextEditingController(
      text: a?.tekananDarah ?? '',
    );
    _suhuController = TextEditingController(text: a?.suhu ?? '');
    _nadiController = TextEditingController(text: a?.nadi ?? '');
    _pernapasanController = TextEditingController(text: a?.pernapasan ?? '');

    _beratBadanController = TextEditingController(text: a?.beratBadan ?? '');
    _tinggiBadanController = TextEditingController(text: a?.tinggiBadan ?? '');
    _imtController = TextEditingController(text: a?.imt ?? '');
    _lingkarKepalaController = TextEditingController(
      text: a?.lingkarKepala ?? '',
    );

    _alatBantuController = TextEditingController(text: a?.alatBantu ?? '');
    _prothesaController = TextEditingController(text: a?.prothesa ?? '');
    _cacatTubuhController = TextEditingController(text: a?.cacatTubuh ?? '');
    _lainnyaController = TextEditingController(text: a?.lainnya ?? '');

    _riwayatController = TextEditingController(text: a?.riwayat ?? '');
    _pemeriksaanFisikController = TextEditingController(
      text: a?.pemeriksaanFisik ?? '',
    );
    _diagnosisController = TextEditingController(text: a?.diagnosis ?? '');
    _rencanaTerapiController = TextEditingController(
      text: a?.rencanaDanTerapi ?? '',
    );
    _pemeriksaanPenunjangController = TextEditingController(
      text: a?.pemeriksaanPenunjang ?? '',
    );

    _edukasiKetController = TextEditingController(text: a?.edukasiKet ?? '');

    // Init Selects/Checks
    _riwayatAlergi = a?.riwayatAlergi ?? '0';
    _adl = a?.adl ?? '0';
    _resikoJatuh = a?.resikoJatuh ?? '0';
    _jalanNafas = a?.jalanNafas ?? '0';
    _polaNafas = a?.polaNafas ?? '0';

    _hipertermia = a?.hipertermia ?? false;
    _nyeriKronik = a?.nyeriKronik ?? false;
    _nyeriAkut = a?.nyeriAkut ?? false;
    _mual = a?.mual ?? false;
    _gangguanPerfusi = a?.gangguanPerfusi ?? false;
    _gangguanCairan = a?.gangguanCairan ?? false;

    _caraBerjalan = a?.caraBerjalan ?? '0';
    _caraBerjalan2 = a?.caraBerjalan2 ?? '0';
    _menopang = a?.menopang ?? '0';
    _risiko = a?.risiko ?? 'tidak_berisiko';

    _nutrisiBb = a?.nutrisiBb;
    _asupMakan = a?.asupMakan;
    _strongKids1 = a?.strongKids1 ?? '0';
    _strongKids2 = a?.strongKids2 ?? '0';
    _strongKids3 = a?.strongKids3 ?? '0';
    _strongKids4 = a?.strongKids4 ?? '0';

    _kontrol = a?.kontrol;
    _jenisPerawatan = a?.jenisPerawatan ?? 'preventif';
    _edukasi = a?.edukasi ?? '0';
    _rencUsiaLanjut = a?.rencUsiaLanjut ?? '0';
    _rencHmbtnMobil = a?.rencHmbtnMobil ?? '0';
    _rencLayananMedis = a?.rencLayananMedis ?? '0';
    _rencTergntOrg = a?.rencTergntOrg ?? '0';

    // Listeners for calc
    _beratBadanController.addListener(_calculateImt);
    _tinggiBadanController.addListener(_calculateImt);
  }

  void _calculateImt() {
    final bb = double.tryParse(_beratBadanController.text);
    final tb = double.tryParse(_tinggiBadanController.text);

    if (bb != null && tb != null && tb > 0) {
      // TB in cm to m
      final tbM = tb / 100;
      final imt = bb / (tbM * tbM);
      _imtController.text = imt.toStringAsFixed(1);
    } else if (_beratBadanController.text.isEmpty ||
        _tinggiBadanController.text.isEmpty) {
      _imtController.text = '';
    }
  }

  void _fillDemoData() {
    _keluhanController.text =
        'Demam tinggi sudah 3 hari, disertai batuk dan pilek.';
    _tekananDarahController.text = '120/80';
    _suhuController.text = '38.5';
    _nadiController.text = '88';
    _pernapasanController.text = '20';
    _beratBadanController.text = '65';
    _tinggiBadanController.text = '170';
    // IMT auto-calcs via listener
    _lingkarKepalaController.text = '55';
    _alatBantuController.text = '-';
    _prothesaController.text = '-';
    _cacatTubuhController.text = '-';
    _lainnyaController.text = '-';
    _riwayatController.text = 'Tidak ada riwayat penyakit serius.';
    _pemeriksaanFisikController.text =
        'Pasien tampak lemah, suhu tubuh meningkat.';
    _diagnosisController.text = 'Febris, Observasi ISPA';
    _rencanaTerapiController.text = 'Paracetamol 3x500mg, Istirahat cukup.';
    _pemeriksaanPenunjangController.text = 'Darah Lengkap';
    _edukasiKetController.text = 'Minum air putih yang banyak.';

    setState(() {
      _riwayatAlergi = '0';
      _adl = '0';
      _resikoJatuh = '0';
      _jalanNafas = '0';
      _polaNafas = '0';
      _hipertermia = true;
      _nyeriKronik = false;
      _nyeriAkut = true;
      _mual = true;
      _gangguanPerfusi = false;
      _gangguanCairan = false;
      _caraBerjalan = '0';
      _caraBerjalan2 = '0';
      _menopang = '0';
      _risiko = 'risiko_rendah';
      _nutrisiBb = 'Normal';
      _asupMakan = 'Kurang';
      _strongKids1 = '0';
      _strongKids2 = '0';
      _strongKids3 = '0';
      _strongKids4 = '0';
      _kontrol = 'Kontrol 1 minggu';
      _jenisPerawatan = 'kuratif';
      _edukasi = '1';
      _rencUsiaLanjut = '0';
      _rencHmbtnMobil = '0';
      _rencLayananMedis = '0';
      _rencTergntOrg = '0';
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _keluhanController.dispose();
    _tekananDarahController.dispose();
    _suhuController.dispose();
    _nadiController.dispose();
    _pernapasanController.dispose();
    _beratBadanController.dispose();
    _tinggiBadanController.dispose();
    _imtController.dispose();
    _lingkarKepalaController.dispose();
    _alatBantuController.dispose();
    _prothesaController.dispose();
    _cacatTubuhController.dispose();
    _lainnyaController.dispose();
    _riwayatController.dispose();
    _pemeriksaanFisikController.dispose();
    _diagnosisController.dispose();
    _rencanaTerapiController.dispose();
    _pemeriksaanPenunjangController.dispose();
    _edukasiKetController.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      final anamnesaModel = AnamnesaModel(
        id: widget.anamnesa?.id ?? 0,
        registrasiId: widget.registrasiId,
        tanggal: DateTime.now(), // Always set to now for new entries or updates
        keluhan: _keluhanController.text.isEmpty
            ? null
            : _keluhanController.text,
        tekananDarah: _tekananDarahController.text.isEmpty
            ? null
            : _tekananDarahController.text,
        suhu: _suhuController.text.isEmpty ? null : _suhuController.text,
        nadi: _nadiController.text.isEmpty ? null : _nadiController.text,
        pernapasan: _pernapasanController.text.isEmpty
            ? null
            : _pernapasanController.text,
        beratBadan: _beratBadanController.text.isEmpty
            ? null
            : _beratBadanController.text,
        tinggiBadan: _tinggiBadanController.text.isEmpty
            ? null
            : _tinggiBadanController.text,
        imt: _imtController.text.isEmpty ? null : _imtController.text,
        lingkarKepala: _lingkarKepalaController.text.isEmpty
            ? null
            : _lingkarKepalaController.text,
        alatBantu: _alatBantuController.text.isEmpty
            ? null
            : _alatBantuController.text,
        prothesa: _prothesaController.text.isEmpty
            ? null
            : _prothesaController.text,
        cacatTubuh: _cacatTubuhController.text.isEmpty
            ? null
            : _cacatTubuhController.text,
        riwayat: _riwayatController.text.isEmpty
            ? null
            : _riwayatController.text,
        riwayatAlergi: _riwayatAlergi,
        adl: _adl,
        resikoJatuh: _resikoJatuh,
        jalanNafas: _jalanNafas,
        polaNafas: _polaNafas,
        hipertermia: _hipertermia,
        nyeriKronik: _nyeriKronik,
        nyeriAkut: _nyeriAkut,
        mual: _mual,
        gangguanPerfusi: _gangguanPerfusi,
        gangguanCairan: _gangguanCairan,
        lainnya: _lainnyaController.text.isEmpty
            ? null
            : _lainnyaController.text,
        pemeriksaanFisik: _pemeriksaanFisikController.text.isEmpty
            ? null
            : _pemeriksaanFisikController.text,
        diagnosis: _diagnosisController.text.isEmpty
            ? null
            : _diagnosisController.text,
        rencanaDanTerapi: _rencanaTerapiController.text.isEmpty
            ? null
            : _rencanaTerapiController.text,
        pemeriksaanPenunjang: _pemeriksaanPenunjangController.text.isEmpty
            ? null
            : _pemeriksaanPenunjangController.text,
        caraBerjalan: _caraBerjalan,
        caraBerjalan2: _caraBerjalan2,
        menopang: _menopang,
        risiko: _risiko,
        nutrisiBb: _nutrisiBb,
        asupMakan: _asupMakan,
        strongKids1: _strongKids1,
        strongKids2: _strongKids2,
        strongKids3: _strongKids3,
        strongKids4: _strongKids4,
        kontrol: _kontrol,
        jenisPerawatan: _jenisPerawatan,
        edukasi: _edukasi,
        edukasiKet: _edukasiKetController.text.isEmpty
            ? null
            : _edukasiKetController.text,
        rencUsiaLanjut: _rencUsiaLanjut,
        rencHmbtnMobil: _rencHmbtnMobil,
        rencLayananMedis: _rencLayananMedis,
        rencTergntOrg: _rencTergntOrg,
      );

      if (_isEditing) {
        context.read<AnamnesaBloc>().add(
          UpdateAnamnesaEvent(id: widget.anamnesa!.id, anamnesa: anamnesaModel),
        );
      } else {
        context.read<AnamnesaBloc>().add(
          CreateAnamnesaEvent(
            registrasiId: widget.registrasiId,
            anamnesa: anamnesaModel,
          ),
        );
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
          actions: [
            TextButton(
              onPressed: _submit,
              child: Text(
                'Simpan',
                style: AppTypography.button.copyWith(color: AppColors.primary),
              ),
            ),
          ],
        ),
        body: Form(
          key: _formKey,
          child: SingleChildScrollView(
            controller: _scrollController,
            padding: AppSpacing.pagePadding,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. Keluhan & Tanda Vital
                _buildSection(
                  'Keluhan & Tanda Vital',
                  Icons.monitor_heart_outlined,
                ),
                if (!_isEditing) ...[
                  Align(
                    alignment: Alignment.centerRight,
                    child: AppButton(
                      onPressed: _fillDemoData,
                      size: ButtonSize.sm,
                      variant: ButtonVariant.outline,
                      icon: Icons.auto_fix_high_rounded,
                      child: const Text('Isi Data Demo'),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
                AppTextArea(
                  controller: _keluhanController,
                  label: 'Keluhan Utama',
                  hint: 'Jelaskan keluhan pasien...',
                  validator: Validators.required,
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: AppInput(
                        controller: _tekananDarahController,
                        label: 'Tekanan Darah',
                        hint: '120/80',
                        suffixIcon: Icons.speed_rounded,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: AppInput(
                        controller: _suhuController,
                        label: 'Suhu',
                        hint: '36.5',
                        keyboardType: TextInputType.number,
                        suffixIcon: Icons.thermostat_rounded,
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
                        label: 'Nadi',
                        hint: '80',
                        keyboardType: TextInputType.number,
                        suffixIcon: Icons.favorite_border_rounded,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: AppInput(
                        controller: _pernapasanController,
                        label: 'Pernapasan',
                        hint: '20',
                        keyboardType: TextInputType.number,
                        suffixIcon: Icons.air_rounded,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // 2. Antropometri
                _buildSection('Antropometri', Icons.straighten_outlined),
                Row(
                  children: [
                    Expanded(
                      child: AppInput(
                        controller: _beratBadanController,
                        label: 'Berat (kg)',
                        keyboardType: TextInputType.number,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: AppInput(
                        controller: _tinggiBadanController,
                        label: 'Tinggi (cm)',
                        keyboardType: TextInputType.number,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: AppInput(
                        controller: _imtController,
                        label: 'IMT',
                        readOnly: true,
                        enabled: false,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                AppInput(
                  controller: _lingkarKepalaController,
                  label: 'Lingkar Kepala (cm)',
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 24),

                // 3. Kondisi Fisik
                _buildSection(
                  'Kondisi Fisik',
                  Icons.accessibility_new_outlined,
                ),
                AppInput(
                  controller: _alatBantuController,
                  label: 'Alat Bantu',
                  hint: 'Kursi roda, tongkat, dll',
                ),
                const SizedBox(height: 12),
                AppInput(
                  controller: _prothesaController,
                  label: 'Protesa',
                  hint: 'Gigi palsu, kacamata, dll',
                ),
                const SizedBox(height: 12),
                AppInput(
                  controller: _cacatTubuhController,
                  label: 'Cacat Tubuh',
                  hint: 'Jelaskan jika ada',
                ),
                const SizedBox(height: 12),
                AppSelect<String>(
                  label: 'Riwayat Alergi',
                  value: _riwayatAlergi,
                  items: const [
                    SelectItem(value: '0', label: 'Tidak Ada'),
                    SelectItem(value: '1', label: 'Ada'),
                  ],
                  onChanged: (v) => setState(() => _riwayatAlergi = v),
                ),
                const SizedBox(height: 24),

                // 4. Masalah Kesehatan
                _buildSection(
                  'Masalah Kesehatan',
                  Icons.health_and_safety_outlined,
                ),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    _buildCheckbox(
                      'Hipertermia',
                      _hipertermia,
                      (v) => setState(() => _hipertermia = v!),
                    ),
                    _buildCheckbox(
                      'Nyeri Kronik',
                      _nyeriKronik,
                      (v) => setState(() => _nyeriKronik = v!),
                    ),
                    _buildCheckbox(
                      'Nyeri Akut',
                      _nyeriAkut,
                      (v) => setState(() => _nyeriAkut = v!),
                    ),
                    _buildCheckbox(
                      'Mual',
                      _mual,
                      (v) => setState(() => _mual = v!),
                    ),
                    _buildCheckbox(
                      'Gg. Perfusi',
                      _gangguanPerfusi,
                      (v) => setState(() => _gangguanPerfusi = v!),
                    ),
                    _buildCheckbox(
                      'Gg. Cairan',
                      _gangguanCairan,
                      (v) => setState(() => _gangguanCairan = v!),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                AppSelect<String>(
                  label: 'ADL Terganggu',
                  value: _adl,
                  items: const [
                    SelectItem(value: '0', label: 'Tidak'),
                    SelectItem(value: '1', label: 'Ya'),
                  ],
                  onChanged: (v) => setState(() => _adl = v),
                ),
                const SizedBox(height: 12),
                AppSelect<String>(
                  label: 'Risiko Jatuh',
                  value: _resikoJatuh,
                  items: const [
                    SelectItem(value: '0', label: 'Tidak Berisiko'),
                    SelectItem(value: '1', label: 'Berisiko'),
                  ],
                  onChanged: (v) => setState(() => _resikoJatuh = v),
                ),
                const SizedBox(height: 24),

                // 5. Riwayat & Lainnya
                _buildSection('Riwayat & Lainnya', Icons.history_edu_outlined),
                AppTextArea(
                  controller: _riwayatController,
                  label: 'Riwayat Penyakit',
                ),
                const SizedBox(height: 12),
                AppInput(controller: _lainnyaController, label: 'Lainnya'),
                const SizedBox(height: 24),

                // 6. Pemeriksaan
                _buildSection('Pemeriksaan', Icons.medical_services_outlined),
                AppTextArea(
                  controller: _pemeriksaanFisikController,
                  label: 'Pemeriksaan Fisik',
                ),
                const SizedBox(height: 12),
                AppTextArea(
                  controller: _pemeriksaanPenunjangController,
                  label: 'Pemeriksaan Penunjang',
                ),
                const SizedBox(height: 12),
                AppTextArea(
                  controller: _diagnosisController,
                  label: 'Diagnosis',
                ),
                const SizedBox(height: 12),
                AppTextArea(
                  controller: _rencanaTerapiController,
                  label: 'Rencana & Terapi',
                ),
                const SizedBox(height: 24),

                // 7. Penilaian Risiko Jatuh
                _buildSection(
                  'Penilaian Risiko Jatuh',
                  Icons.warning_amber_rounded,
                ),
                AppSelect<String>(
                  label: 'Cara Berjalan',
                  value: _caraBerjalan,
                  items: const [
                    SelectItem(value: '0', label: 'Normal'),
                    SelectItem(value: '1', label: 'Terganggu'),
                  ],
                  onChanged: (v) => setState(() => _caraBerjalan = v),
                ),
                const SizedBox(height: 12),
                AppSelect<String>(
                  label: 'Saat akan duduk',
                  value: _caraBerjalan2,
                  items: const [
                    SelectItem(value: '0', label: 'Normal'),
                    SelectItem(value: '1', label: 'Perlu bantuan'),
                  ],
                  onChanged: (v) => setState(() => _caraBerjalan2 = v),
                ),
                const SizedBox(height: 12),
                AppSelect<String>(
                  label: 'Kesimpulan Risiko',
                  value: _risiko,
                  items: const [
                    SelectItem(
                      value: 'tidak_berisiko',
                      label: 'Tidak Berisiko',
                    ),
                    SelectItem(value: 'risiko_rendah', label: 'Risiko Rendah'),
                    SelectItem(value: 'risiko_tinggi', label: 'Risiko Tinggi'),
                  ],
                  onChanged: (v) => setState(() => _risiko = v),
                ),
                const SizedBox(height: 24),

                // 8. Skrining Gizi
                _buildSection('Skrining Gizi', Icons.restaurant_outlined),
                AppSelect<String>(
                  label: 'Status Nutrisi (BB)',
                  value: _nutrisiBb,
                  hint: 'Pilih status...',
                  items: const [
                    SelectItem(value: 'Normal', label: 'Normal'),
                    SelectItem(value: 'Kurang', label: 'Kurang'),
                    SelectItem(value: 'Lebih', label: 'Lebih'),
                  ],
                  onChanged: (v) => setState(() => _nutrisiBb = v),
                ),
                const SizedBox(height: 12),
                AppSelect<String>(
                  label: 'Asupan Makan',
                  value: _asupMakan,
                  hint: 'Pilih asupan...',
                  items: const [
                    SelectItem(value: 'Cukup', label: 'Cukup'),
                    SelectItem(value: 'Kurang', label: 'Kurang'),
                    SelectItem(value: 'Berlebih', label: 'Berlebih'),
                  ],
                  onChanged: (v) => setState(() => _asupMakan = v),
                ),
                const SizedBox(height: 24),

                // 9. Rencana Perawatan
                _buildSection(
                  'Rencana Perawatan',
                  Icons.calendar_today_outlined,
                ),
                AppSelect<String>(
                  label: 'Kontrol',
                  value: _kontrol,
                  hint: 'Pilih jadwal kontrol...',
                  items: const [
                    SelectItem(value: 'Kontrol 1 minggu', label: '1 Minggu'),
                    SelectItem(value: 'Kontrol 1 bulan', label: '1 Bulan'),
                    SelectItem(
                      value: 'Kontrol jika keluhan berlanjut',
                      label: 'Jika keluhan berlanjut',
                    ),
                  ],
                  onChanged: (v) => setState(() => _kontrol = v),
                ),
                const SizedBox(height: 12),
                AppSelect<String>(
                  label: 'Jenis Perawatan',
                  value: _jenisPerawatan,
                  items: const [
                    SelectItem(value: 'preventif', label: 'Preventif'),
                    SelectItem(value: 'kuratif', label: 'Kuratif'),
                    SelectItem(value: 'rehabilitatif', label: 'Rehabilitatif'),
                  ],
                  onChanged: (v) => setState(() => _jenisPerawatan = v),
                ),
                const SizedBox(height: 12),
                AppSelect<String>(
                  label: 'Edukasi Pasien',
                  value: _edukasi,
                  items: const [
                    SelectItem(value: '0', label: 'Tidak'),
                    SelectItem(value: '1', label: 'Ya'),
                  ],
                  onChanged: (v) => setState(() => _edukasi = v),
                ),
                if (_edukasi == '1') ...[
                  const SizedBox(height: 8),
                  AppTextArea(
                    controller: _edukasiKetController,
                    label: 'Materi Edukasi',
                    hint: 'Jelaskan materi edukasi...',
                  ),
                ],
                const SizedBox(height: 32),
                AppButton(
                  onPressed: _submit,
                  fullWidth: true,
                  size: ButtonSize.lg,
                  child: Text(
                    _isEditing ? 'Simpan Perubahan' : 'Simpan Anamnesa',
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSection(String title, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: AppColors.primary, size: 20),
              const SizedBox(width: 8),
              Text(
                title,
                style: AppTypography.h4.copyWith(color: AppColors.primary),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Divider(color: AppColors.border),
        ],
      ),
    );
  }

  Widget _buildCheckbox(
    String label,
    bool value,
    ValueChanged<bool?> onChanged,
  ) {
    return FilterChip(
      label: Text(label),
      selected: value,
      onSelected: onChanged,
      selectedColor: AppColors.primary.withValues(alpha: 0.15),
      checkmarkColor: AppColors.primary,
      labelStyle: AppTypography.bodySmall.copyWith(
        color: value ? AppColors.primary : AppColors.foreground,
        fontWeight: value ? FontWeight.w600 : FontWeight.w400,
      ),
      side: BorderSide(color: value ? AppColors.primary : AppColors.border),
      shape: RoundedRectangleBorder(borderRadius: AppRadius.borderRadiusMd),
    );
  }
}
