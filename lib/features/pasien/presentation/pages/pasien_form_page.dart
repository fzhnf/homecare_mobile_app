import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/app_decorations.dart';
import '../../../../core/widgets/app_input.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_select.dart';
import '../../../../core/utils/validators.dart';
import '../../domain/repositories/pasien_repository.dart';
import '../../data/models/pasien_model.dart';
import '../../domain/entities/pasien.dart';
import '../bloc/pasien_bloc.dart';
import '../bloc/pasien_event_state.dart';

/// Form page for creating or editing Pasien.
class PasienFormPage extends StatelessWidget {
  const PasienFormPage({super.key, this.pasien});

  final Pasien? pasien;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => PasienBloc(repository: context.read<PasienRepository>()),
      child: _PasienFormView(pasien: pasien),
    );
  }
}

class _PasienFormView extends StatefulWidget {
  const _PasienFormView({this.pasien});

  final Pasien? pasien;

  @override
  State<_PasienFormView> createState() => _PasienFormViewState();
}

class _PasienFormViewState extends State<_PasienFormView> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _mrnController;
  late TextEditingController _namaController;
  late TextEditingController _alamatController;
  late TextEditingController _teleponController;
  late TextEditingController _tanggalLahirController;

  String? _selectedGender;
  DateTime? _selectedDate;

  bool get _isEditing => widget.pasien != null;

  @override
  void initState() {
    super.initState();
    _mrnController = TextEditingController(text: widget.pasien?.mrn ?? '');
    _namaController = TextEditingController(text: widget.pasien?.nama ?? '');
    _alamatController = TextEditingController(
      text: widget.pasien?.alamat ?? '',
    );
    _teleponController = TextEditingController(
      text: widget.pasien?.telepon ?? '',
    );

    _selectedGender = widget.pasien?.jenisKelamin;
    _selectedDate = widget.pasien?.tanggalLahir;

    if (_selectedDate != null) {
      _tanggalLahirController = TextEditingController(
        text: DateFormat('yyyy-MM-dd').format(_selectedDate!),
      );
    } else {
      _tanggalLahirController = TextEditingController();
    }
  }

  @override
  void dispose() {
    _mrnController.dispose();
    _namaController.dispose();
    _alamatController.dispose();
    _teleponController.dispose();
    _tanggalLahirController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime(2000),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: AppColors.primary,
              onPrimary: AppColors.primaryForeground,
              surface: AppColors.card,
              onSurface: AppColors.foreground,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        _selectedDate = picked;
        _tanggalLahirController.text = DateFormat('yyyy-MM-dd').format(picked);
      });
    }
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      if (_selectedDate == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Tanggal lahir harus diisi')),
        );
        return;
      }
      if (_selectedGender == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Jenis kelamin harus dipilih')),
        );
        return;
      }

      final pasienModel = PasienModel(
        id: widget.pasien?.id ?? 0, // 0 for create
        mrn: _mrnController.text.isEmpty ? 'AUTO' : _mrnController.text,
        nama: _namaController.text,
        alamat: _alamatController.text,
        telepon: _teleponController.text,
        tanggalLahir: _selectedDate,
        jenisKelamin: _selectedGender,
        createdAt: widget.pasien?.createdAt,
        updatedAt: DateTime.now(),
      );

      if (_isEditing) {
        context.read<PasienBloc>().add(
          UpdatePasienEvent(id: widget.pasien!.id, pasien: pasienModel),
        );
      } else {
        context.read<PasienBloc>().add(CreatePasienEvent(pasien: pasienModel));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<PasienBloc, PasienState>(
      listener: (context, state) {
        if (state is PasienSuccess) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: AppColors.statusSuccess,
            ),
          );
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
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: Text(_isEditing ? 'Edit Pasien' : 'Tambah Pasien'),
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
              // Info Card
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: AppRadius.borderRadiusXl,
                  boxShadow: AppShadows.sm,
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Informasi Pasien',
                      style: AppTypography.h3.copyWith(
                        color: AppColors.foreground,
                      ),
                    ),
                    const SizedBox(height: 20),

                    // MRN (Readonly for Edit, Hidden for Create if auto)
                    if (_isEditing)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: AppInput(
                          controller: _mrnController,
                          label: 'No. Rekam Medis',
                          enabled: false,
                        ),
                      ),

                    // Nama
                    AppInput(
                      controller: _namaController,
                      label: 'Nama Lengkap',
                      hint: 'Masukkan nama lengkap pasien',
                      validator: Validators.required,
                      textInputAction: TextInputAction.next,
                    ),
                    const SizedBox(height: 16),

                    Row(
                      children: [
                        // Tanggal Lahir
                        Expanded(
                          child: InkWell(
                            onTap: _selectDate,
                            child: AbsorbPointer(
                              child: AppInput(
                                controller: _tanggalLahirController,
                                label: 'Tanggal Lahir',
                                hint: 'YYYY-MM-DD',
                                suffixIcon: Icons.calendar_today_rounded,
                                validator: Validators.required,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        // Jenis Kelamin
                        Expanded(
                          child: AppSelect<String>(
                            label: 'Jenis Kelamin',
                            hint: 'Pilih',
                            value: _selectedGender,
                            items: const [
                              SelectItem(value: 'L', label: 'Laki-laki'),
                              SelectItem(value: 'P', label: 'Perempuan'),
                            ],
                            onChanged: (value) =>
                                setState(() => _selectedGender = value),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Telepon
                    AppInput(
                      controller: _teleponController,
                      label: 'No. Telepon',
                      hint: '08xxxxxxxxxx',
                      keyboardType: TextInputType.phone,
                      validator: Validators.phone,
                      textInputAction: TextInputAction.next,
                    ),
                    const SizedBox(height: 16),

                    // Alamat
                    AppTextArea(
                      controller: _alamatController,
                      label: 'Alamat',
                      hint: 'Alamat lengkap...',
                      maxLines: 3,
                    ),
                  ],
                ),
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
            child: BlocBuilder<PasienBloc, PasienState>(
              builder: (context, state) {
                return AppButton(
                  onPressed: _submit,
                  isLoading: state is PasienProcessing,
                  fullWidth: true,
                  child: Text(
                    _isEditing ? 'Simpan Perubahan' : 'Simpan Pasien',
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
