import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:file_picker/file_picker.dart';
import 'package:image_picker/image_picker.dart';
import 'package:homecare_mobile_app/features/anamnesa/presentation/pages/anamnesa_form_page.dart';
import 'package:homecare_mobile_app/features/icd/domain/entities/icd.dart';
import '../../domain/repositories/registrasi_repository.dart';
import '../../../icd/domain/repositories/icd_repository.dart';
import '../../../tindakan/domain/repositories/tindakan_repository.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/app_decorations.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_badge.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_skeleton.dart';
import '../../../../core/utils/formatters.dart';
import '../../domain/entities/registrasi.dart';
import '../bloc/registrasi_detail_bloc.dart';
import '../bloc/registrasi_detail_event_state.dart';
import '../../../icd/presentation/bloc/icd_bloc.dart'; // Add this
import '../../../icd/presentation/bloc/icd_event_state.dart'; // Add this
import '../../../icd/presentation/pages/icd_search_page.dart'; // Add this
import '../../../icd/presentation/pages/icd_edit_page.dart';
import '../../../tindakan/presentation/bloc/tindakan_bloc.dart';
import '../../../tindakan/presentation/bloc/tindakan_event_state.dart';
import '../../../tindakan/presentation/pages/tindakan_search_page.dart';
import '../../../tindakan/presentation/pages/tindakan_edit_page.dart';
import '../../../tindakan/domain/entities/tindakan.dart';
import '../../../tagihan/presentation/pages/tagihan_detail_page.dart';

/// Registrasi detail page.
class RegistrasiDetailPage extends StatelessWidget {
  const RegistrasiDetailPage({super.key, required this.registrasiId});

  final int registrasiId;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) => RegistrasiDetailBloc(
            repository: context.read<RegistrasiRepository>(),
          )..add(LoadRegistrasiDetailEvent(id: registrasiId)),
        ),
        BlocProvider(
          create: (context) =>
              IcdBloc(repository: context.read<IcdRepository>()),
        ),
        BlocProvider(
          create: (context) =>
              TindakanBloc(repository: context.read<TindakanRepository>()),
        ),
      ],
      child: const _RegistrasiDetailView(),
    );
  }
}

class _RegistrasiDetailView extends StatelessWidget {
  const _RegistrasiDetailView();

  @override
  Widget build(BuildContext context) {
    return BlocListener<IcdBloc, IcdState>(
      listener: (context, state) {
        if (state is IcdSuccess) {
          ScaffoldMessenger.of(context).removeCurrentSnackBar();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: AppColors.statusSuccess,
            ),
          );
          // Refresh details
          final currentState = context.read<RegistrasiDetailBloc>().state;
          if (currentState is RegistrasiDetailLoaded) {
            context.read<RegistrasiDetailBloc>().add(
              RefreshRegistrasiDetailEvent(id: currentState.registrasi.id),
            );
          } else if (currentState is TagihanGeneratedState) {
            context.read<RegistrasiDetailBloc>().add(
              RefreshRegistrasiDetailEvent(id: currentState.registrasi.id),
            );
          }
        } else if (state is IcdError) {
          ScaffoldMessenger.of(context).removeCurrentSnackBar();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: AppColors.destructive,
            ),
          );
        }
      },
      child: BlocListener<TindakanBloc, TindakanState>(
        listener: (context, state) {
          if (state is TindakanSuccess) {
            ScaffoldMessenger.of(context).removeCurrentSnackBar();
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppColors.statusSuccess,
              ),
            );
            // Refresh details
            final currentState = context.read<RegistrasiDetailBloc>().state;
            if (currentState is RegistrasiDetailLoaded) {
              context.read<RegistrasiDetailBloc>().add(
                RefreshRegistrasiDetailEvent(id: currentState.registrasi.id),
              );
            } else if (currentState is TagihanGeneratedState) {
              context.read<RegistrasiDetailBloc>().add(
                RefreshRegistrasiDetailEvent(id: currentState.registrasi.id),
              );
            }
          } else if (state is TindakanError) {
            ScaffoldMessenger.of(context).removeCurrentSnackBar();
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppColors.destructive,
              ),
            );
          }
        },
        child: BlocConsumer<RegistrasiDetailBloc, RegistrasiDetailState>(
          listener: (context, state) {
            if (state is TagihanGeneratedState) {
              ScaffoldMessenger.of(context).removeCurrentSnackBar();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: const Text('Tagihan berhasil dibuat'),
                  backgroundColor: AppColors.secondary,
                  action: SnackBarAction(
                    label: 'Lihat',
                    textColor: Colors.white,
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              TagihanDetailPage(tagihanId: state.tagihanId),
                        ),
                      );
                    },
                  ),
                ),
              );
            } else if (state is RegistrasiDetailError) {
              ScaffoldMessenger.of(context).removeCurrentSnackBar();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.message),
                  backgroundColor: AppColors.destructive,
                ),
              );
            }
          },
          builder: (context, state) {
            return Scaffold(
              backgroundColor: AppColors.background,
              appBar: _buildAppBar(context, state),
              body: _buildBody(context, state),
            );
          },
        ),
      ),
    );
  }

  AppBar _buildAppBar(BuildContext context, RegistrasiDetailState state) {
    String title = 'Detail Kunjungan';
    if (state is RegistrasiDetailLoaded) {
      title = state.registrasi.noReg;
    } else if (state is TagihanGeneratedState) {
      title = state.registrasi.noReg;
    }

    return AppBar(
      backgroundColor: AppColors.card,
      title: Text(
        title,
        style: AppTypography.h3.copyWith(color: AppColors.foreground),
      ),
      elevation: 0,
      actions: [
        if (state is RegistrasiDetailLoaded || state is TagihanGeneratedState)
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () {
              final registrasi = state is RegistrasiDetailLoaded
                  ? state.registrasi
                  : (state as TagihanGeneratedState).registrasi;
              context.read<RegistrasiDetailBloc>().add(
                RefreshRegistrasiDetailEvent(id: registrasi.id),
              );
            },
          ),
      ],
    );
  }

  Widget _buildBody(BuildContext context, RegistrasiDetailState state) {
    if (state is RegistrasiDetailLoading) {
      return _buildLoadingSkeleton();
    } else if (state is RegistrasiDetailError) {
      return _buildErrorState(context, state.message);
    } else if (state is RegistrasiDetailLoaded) {
      return _buildContent(
        context,
        state.registrasi,
        state.isGeneratingTagihan,
        state.isUploadingConsent,
      );
    } else if (state is TagihanGeneratedState) {
      return _buildContent(context, state.registrasi, false, false);
    }
    return const SizedBox.shrink();
  }

  Widget _buildLoadingSkeleton() {
    return SingleChildScrollView(
      padding: AppSpacing.pagePadding,
      child: Column(
        children: [
          const StatsCardSkeleton(),
          const SizedBox(height: 16),
          ...List.generate(
            4,
            (_) => const Padding(
              padding: EdgeInsets.only(bottom: 12),
              child: ListItemSkeleton(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(BuildContext context, String message) {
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
              message,
              style: AppTypography.body.copyWith(
                color: AppColors.mutedForeground,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent(
    BuildContext context,
    Registrasi registrasi,
    bool isGeneratingTagihan,
    bool isUploadingConsent,
  ) {
    // Check if consent form needs to be uploaded
    final needsConsent = registrasi.status == RegistrasiStatus.perluPersetujuan;

    return RefreshIndicator(
      onRefresh: () async {
        context.read<RegistrasiDetailBloc>().add(
          RefreshRegistrasiDetailEvent(id: registrasi.id),
        );
      },
      child: SingleChildScrollView(
        padding: AppSpacing.pagePadding,
        physics: const AlwaysScrollableScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Patient & Status Header
            _buildHeaderCard(registrasi),
            const SizedBox(height: 16),

            // Show consent upload card if consent is needed
            if (needsConsent) ...[
              _buildConsentUploadCard(context, registrasi, isUploadingConsent),
              const SizedBox(height: 16),
            ] else ...[
              // Billing Requirements Checklist
              _buildBillingChecklist(registrasi),
              const SizedBox(height: 16),

              // Registration Details
              _buildDetailsCard(registrasi),
              const SizedBox(height: 16),

              // Anamnesa Section
              if (registrasi.anamnesa != null)
                _buildAnamnesaCard(context, registrasi)
              else
                _buildAddAnamnesaCard(context, registrasi),
              const SizedBox(height: 16),

              // ICD List
              if (registrasi.icdList != null && registrasi.icdList!.isNotEmpty)
                _buildIcdCard(context, registrasi)
              else
                _buildAddIcdCard(context, registrasi),
              const SizedBox(height: 16),

              // Tindakan List
              if (registrasi.tindakanList != null &&
                  registrasi.tindakanList!.isNotEmpty)
                _buildTindakanCard(registrasi)
              else
                _buildAddTindakanCard(context, registrasi),
              const SizedBox(height: 16),

              // Billing Actions
              if (registrasi.tagihan != null) ...[
                _buildExistingTagihanActions(
                  context,
                  registrasi,
                  isGeneratingTagihan,
                ),
                const SizedBox(height: 24),
              ] else if (registrasi.isReadyForBilling) ...[
                _buildGenerateTagihanButton(
                  context,
                  registrasi,
                  isGeneratingTagihan,
                ),
                const SizedBox(height: 24),
              ],
            ],
          ],
        ),
      ),
    );
  }

  /// Build consent upload card for registration that needs consent form.
  Widget _buildConsentUploadCard(
    BuildContext context,
    Registrasi registrasi,
    bool isUploading,
  ) {
    return AppCard(
      borderColor: AppColors.primary,
      content: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.1),
              borderRadius: AppRadius.borderRadiusMd,
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.15),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.description_outlined,
                    color: AppColors.primary,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Lembar Persetujuan',
                        style: AppTypography.h3.copyWith(
                          color: AppColors.foreground,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Wajib diunggah sebelum mengisi data medis',
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.mutedForeground,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Upload area
          GestureDetector(
            onTap: isUploading ? null : () => _showImageSourceSelector(context, registrasi),
            child: Container(
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                border: Border.all(
                  color: AppColors.border,
                  width: 2,
                  style: BorderStyle.solid,
                ),
                borderRadius: AppRadius.borderRadiusMd,
                color: AppColors.muted.withValues(alpha: 0.3),
              ),
              child: Column(
                children: [
                  if (isUploading) ...[
                    const SizedBox(
                      width: 48,
                      height: 48,
                      child: CircularProgressIndicator(),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Mengunggah...',
                      style: AppTypography.body.copyWith(
                        color: AppColors.mutedForeground,
                      ),
                    ),
                  ] else ...[
                    Icon(
                      Icons.cloud_upload_outlined,
                      size: 48,
                      color: AppColors.primary,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Ketuk untuk memilih file',
                      style: AppTypography.body.copyWith(
                        color: AppColors.foreground,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Foto atau PDF dokumen persetujuan',
                      style: AppTypography.caption.copyWith(
                        color: AppColors.mutedForeground,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'JPG, PNG, PDF (Maks. 5MB)',
                      style: AppTypography.caption.copyWith(
                        color: AppColors.mutedForeground,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Show file source selector (camera, gallery, or PDF).
  void _showImageSourceSelector(BuildContext context, Registrasi registrasi) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (bottomSheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.camera_alt_rounded, color: AppColors.primary),
                ),
                title: const Text('Ambil Foto'),
                subtitle: const Text('Gunakan kamera untuk memotret dokumen'),
                onTap: () {
                  Navigator.pop(bottomSheetContext);
                  _pickAndUploadImage(context, registrasi, ImageSource.camera);
                },
              ),
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.secondary.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.photo_library_rounded, color: AppColors.secondary),
                ),
                title: const Text('Pilih dari Galeri'),
                subtitle: const Text('Pilih foto yang sudah ada'),
                onTap: () {
                  Navigator.pop(bottomSheetContext);
                  _pickAndUploadImage(context, registrasi, ImageSource.gallery);
                },
              ),
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.destructive.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.picture_as_pdf_rounded, color: AppColors.destructive),
                ),
                title: const Text('Pilih File PDF'),
                subtitle: const Text('Pilih dokumen PDF dari penyimpanan'),
                onTap: () {
                  Navigator.pop(bottomSheetContext);
                  _pickAndUploadPdf(context, registrasi);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Pick image and upload consent form.
  Future<void> _pickAndUploadImage(
    BuildContext context,
    Registrasi registrasi,
    ImageSource source,
  ) async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(
      source: source,
      maxWidth: 2000,
      maxHeight: 2000,
      imageQuality: 85,
    );

    if (pickedFile != null && context.mounted) {
      final file = File(pickedFile.path);
      await _validateAndUploadFile(context, registrasi, file);
    }
  }

  /// Pick PDF file and upload consent form.
  Future<void> _pickAndUploadPdf(
    BuildContext context,
    Registrasi registrasi,
  ) async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
    );

    if (result != null && result.files.single.path != null && context.mounted) {
      final file = File(result.files.single.path!);
      await _validateAndUploadFile(context, registrasi, file);
    }
  }

  /// Validate file size and upload consent form.
  Future<void> _validateAndUploadFile(
    BuildContext context,
    Registrasi registrasi,
    File file,
  ) async {
    // Check file size (max 5MB)
    final fileSize = await file.length();
    if (fileSize > 5 * 1024 * 1024) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('File terlalu besar. Maksimal 5MB.'),
            backgroundColor: AppColors.destructive,
          ),
        );
      }
      return;
    }

    // Upload file via BLoC (check context.mounted again after await)
    if (context.mounted) {
      context.read<RegistrasiDetailBloc>().add(
        UploadConsentEvent(registrasiId: registrasi.id, file: file),
      );
    }
  }

  Widget _buildAddAnamnesaCard(BuildContext context, Registrasi registrasi) {
    return AppCard(
      title: 'Anamnesa',
      content: Column(
        children: [
          const Text(
            'Belum ada data anamnesa.',
            style: TextStyle(color: AppColors.mutedForeground),
          ),
          const SizedBox(height: 12),
          AppButton(
            onPressed: () => _navigateToAnamnesaForm(context, registrasi),
            fullWidth: true,
            icon: Icons.add_rounded,
            child: const Text('Buat Anamnesa'),
          ),
        ],
      ),
    );
  }

  Widget _buildAnamnesaCard(BuildContext context, Registrasi registrasi) {
    final anamnesa = registrasi.anamnesa!;
    return GestureDetector(
      onTap: () => _navigateToAnamnesaForm(context, registrasi),
      child: AppCard(
        titleWidget: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Anamnesa',
              style: AppTypography.h3.copyWith(color: AppColors.cardForeground),
            ),
            Icon(
              Icons.edit_rounded,
              size: 20,
              color: AppColors.mutedForeground,
            ),
          ],
        ),
        content: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (anamnesa.keluhan != null) ...[
              Text(
                'Keluhan',
                style: AppTypography.caption.copyWith(
                  color: AppColors.mutedForeground,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                anamnesa.keluhan!,
                style: AppTypography.body.copyWith(color: AppColors.foreground),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 12),
            ],
            Text(
              'Tanda Vital',
              style: AppTypography.caption.copyWith(
                color: AppColors.mutedForeground,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              anamnesa.vitalSignsSummary,
              style: AppTypography.body.copyWith(color: AppColors.foreground),
            ),
          ],
        ),
      ),
    );
  }

  void _navigateToAnamnesaForm(
    BuildContext context,
    Registrasi registrasi,
  ) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AnamnesaFormPage(
          registrasiId: registrasi.id,
          anamnesa: registrasi.anamnesa,
        ),
      ),
    );

    if (result == true && context.mounted) {
      context.read<RegistrasiDetailBloc>().add(
        RefreshRegistrasiDetailEvent(id: registrasi.id),
      );
    }
  }

  Widget _buildAddIcdCard(BuildContext context, Registrasi registrasi) {
    return AppCard(
      title: 'Diagnosis (ICD)',
      content: Column(
        children: [
          const Text(
            'Belum ada diagnosis ICD.',
            style: TextStyle(color: AppColors.mutedForeground),
          ),
          const SizedBox(height: 12),
          AppButton(
            onPressed: () => _navigateToIcdSearch(context, registrasi),
            fullWidth: true,
            icon: Icons.add_rounded,
            child: const Text('Tambah Diagnosis'),
          ),
        ],
      ),
    );
  }

  void _navigateToIcdSearch(BuildContext context, Registrasi registrasi) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => IcdSearchPage(
          registrasiId: registrasi.id,
          existingIcdIds: registrasi.icdList?.map((e) => e.id).toList() ?? [],
        ),
      ),
    );

    if (result == true && context.mounted) {
      context.read<RegistrasiDetailBloc>().add(
        RefreshRegistrasiDetailEvent(id: registrasi.id),
      );
    }
  }

  void _navigateToIcdEdit(
    BuildContext context,
    Registrasi registrasi,
    Icd icd,
  ) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            IcdEditPage(registrasiId: registrasi.id, icd: icd),
      ),
    );

    if (result == true && context.mounted) {
      context.read<RegistrasiDetailBloc>().add(
        RefreshRegistrasiDetailEvent(id: registrasi.id),
      );
    }
  }

  void _confirmDeleteIcd(BuildContext context, Registrasi registrasi, Icd icd) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus Diagnosis?'),
        content: Text(
          'Apakah Anda yakin ingin menghapus diagnosis ${icd.kode} - ${icd.nama}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              context.read<IcdBloc>().add(
                RemoveIcdFromRegistrasiEvent(
                  registrasiId: registrasi.id,
                  icdId: icd.id,
                ),
              );
            },
            style: TextButton.styleFrom(foregroundColor: AppColors.destructive),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderCard(Registrasi registrasi) {
    return AppCard(
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (registrasi.pasien != null) ...[
                      Text(
                        registrasi.pasien!.nama,
                        style: AppTypography.h2.copyWith(
                          color: AppColors.foreground,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'MRN: ${registrasi.pasien!.mrn}',
                        style: AppTypography.body.copyWith(
                          color: AppColors.mutedForeground,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              StatusBadge(status: registrasi.status.value, size: BadgeSize.lg),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(),
          const SizedBox(height: 12),
          // Visit info row
          Row(
            children: [
              Expanded(
                child: _buildInfoItem(
                  Icons.calendar_today_rounded,
                  'Tanggal',
                  Formatters.formatDate(registrasi.tglJamReg),
                ),
              ),
              Expanded(
                child: _buildInfoItem(
                  Icons.access_time_rounded,
                  'Jam',
                  Formatters.formatTime(registrasi.tglJamReg),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildInfoItem(
                  Icons.medical_services_outlined,
                  'Jenis',
                  registrasi.jenisKunjungan,
                ),
              ),
              if (registrasi.tipePasien != null)
                Expanded(
                  child: _buildInfoItem(
                    Icons.person_outline_rounded,
                    'Tipe',
                    registrasi.tipePasien!,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInfoItem(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 16, color: AppColors.mutedForeground),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: AppTypography.caption.copyWith(
                  color: AppColors.mutedForeground,
                ),
              ),
              Text(
                value,
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.foreground,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBillingChecklist(Registrasi registrasi) {
    if (registrasi.status == RegistrasiStatus.selesai ||
        registrasi.status == RegistrasiStatus.batal) {
      return const SizedBox.shrink();
    }

    return AppCard(
      title: 'Kelengkapan Billing',
      description: 'Pastikan semua data terisi untuk membuat tagihan',
      content: Column(
        children: registrasi.billingRequirements.map((req) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              children: [
                Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: req.isComplete
                        ? AppColors.secondary.withValues(alpha: 0.1)
                        : AppColors.muted,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    req.isComplete ? Icons.check_rounded : Icons.remove_rounded,
                    size: 16,
                    color: req.isComplete
                        ? AppColors.secondary
                        : AppColors.mutedForeground,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    req.name,
                    style: AppTypography.body.copyWith(
                      color: req.isComplete
                          ? AppColors.foreground
                          : AppColors.mutedForeground,
                      decoration: req.isComplete
                          ? TextDecoration.lineThrough
                          : null,
                    ),
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildDetailsCard(Registrasi registrasi) {
    return AppCard(
      title: 'Detail Penanggung',
      content: Column(
        children: [
          if (registrasi.penanggungNama != null)
            _buildDetailRow('Nama', registrasi.penanggungNama!),
          if (registrasi.penanggungNoPegawai != null)
            _buildDetailRow('No. Pegawai', registrasi.penanggungNoPegawai!),
          if (registrasi.penanggungTelepon != null)
            _buildDetailRow('Telepon', registrasi.penanggungTelepon!),
          if (registrasi.eselon != null)
            _buildDetailRow('Eselon', registrasi.eselon!),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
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
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.foreground,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIcdCard(BuildContext context, Registrasi registrasi) {
    return AppCard(
      titleWidget: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'Diagnosis (ICD)',
            style: AppTypography.h3.copyWith(color: AppColors.cardForeground),
          ),
          InkWell(
            onTap: () => _navigateToIcdSearch(context, registrasi),
            borderRadius: BorderRadius.circular(4),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              child: Row(
                children: [
                  Icon(Icons.add_rounded, size: 16, color: AppColors.secondary),
                  const SizedBox(width: 4),
                  Text(
                    'Tambah',
                    style: AppTypography.caption.copyWith(
                      color: AppColors.secondary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      content: Column(
        children: registrasi.icdList!.map((icd) {
          final isPrimary = icd.pivot?.isPrimary == true;
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: isPrimary
                                  ? AppColors.primary.withValues(alpha: 0.1)
                                  : AppColors.muted,
                              borderRadius: AppRadius.borderRadiusSm,
                            ),
                            child: Text(
                              icd.kode,
                              style: AppTypography.caption.copyWith(
                                color: isPrimary
                                    ? AppColors.primary
                                    : AppColors.foreground,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              icd.nama,
                              style: AppTypography.bodySmall.copyWith(
                                color: AppColors.foreground,
                              ),
                            ),
                          ),
                          if (isPrimary)
                            AppBadge(
                              label: 'Primer',
                              variant: BadgeVariant.primary,
                              size: BadgeSize.sm,
                            ),
                        ],
                      ),
                      if (icd.pivot?.kasus != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 4, left: 2),
                          child: Row(
                            children: [
                              Icon(
                                Icons.comment_outlined,
                                size: 12,
                                color: AppColors.mutedForeground,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                icd.pivot!.kasus!,
                                style: AppTypography.caption.copyWith(
                                  color: AppColors.mutedForeground,
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
                // Actions
                PopupMenuButton<String>(
                  icon: Icon(
                    Icons.more_vert_rounded,
                    size: 20,
                    color: AppColors.mutedForeground,
                  ),
                  onSelected: (value) {
                    if (value == 'edit') {
                      _navigateToIcdEdit(context, registrasi, icd);
                    } else if (value == 'delete') {
                      _confirmDeleteIcd(context, registrasi, icd);
                    }
                  },
                  itemBuilder: (context) => [
                    PopupMenuItem(
                      value: 'edit',
                      child: Row(
                        children: [
                          Icon(
                            Icons.edit_rounded,
                            size: 16,
                            color: AppColors.foreground,
                          ),
                          const SizedBox(width: 8),
                          const Text('Edit'),
                        ],
                      ),
                    ),
                    PopupMenuItem(
                      value: 'delete',
                      child: Row(
                        children: [
                          Icon(
                            Icons.delete_outline_rounded,
                            size: 16,
                            color: AppColors.destructive,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Hapus',
                            style: TextStyle(color: AppColors.destructive),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildAddTindakanCard(BuildContext context, Registrasi registrasi) {
    return AppCard(
      title: 'Tindakan (Layanan)',
      content: Column(
        children: [
          const Text(
            'Belum ada tindakan medis.',
            style: TextStyle(color: AppColors.mutedForeground),
          ),
          const SizedBox(height: 12),
          AppButton(
            onPressed: () => _navigateToTindakanSearch(context, registrasi),
            fullWidth: true,
            icon: Icons.add_rounded,
            child: const Text('Tambah Tindakan'),
          ),
        ],
      ),
    );
  }

  void _navigateToTindakanSearch(
    BuildContext context,
    Registrasi registrasi,
  ) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => TindakanSearchPage(
          registrasiId: registrasi.id,
          existingTindakanIds:
              registrasi.tindakanList?.map((e) => e.id).toList() ?? [],
          petugasNama: registrasi.penanggungNama ?? '',
        ),
      ),
    );

    if (result == true && context.mounted) {
      final currentState = context.read<RegistrasiDetailBloc>().state;
      if (currentState is RegistrasiDetailLoaded) {
        context.read<RegistrasiDetailBloc>().add(
          RefreshRegistrasiDetailEvent(id: currentState.registrasi.id),
        );
      } else if (currentState is TagihanGeneratedState) {
        context.read<RegistrasiDetailBloc>().add(
          RefreshRegistrasiDetailEvent(id: currentState.registrasi.id),
        );
      }
    }
  }

  void _navigateToTindakanEdit(
    BuildContext context,
    Registrasi registrasi,
    Tindakan tindakan,
  ) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            TindakanEditPage(registrasiId: registrasi.id, tindakan: tindakan),
      ),
    );

    if (result == true && context.mounted) {
      final currentState = context.read<RegistrasiDetailBloc>().state;
      if (currentState is RegistrasiDetailLoaded) {
        context.read<RegistrasiDetailBloc>().add(
          RefreshRegistrasiDetailEvent(id: currentState.registrasi.id),
        );
      } else if (currentState is TagihanGeneratedState) {
        context.read<RegistrasiDetailBloc>().add(
          RefreshRegistrasiDetailEvent(id: currentState.registrasi.id),
        );
      }
    }
  }

  void _confirmDeleteTindakan(
    BuildContext context,
    Registrasi registrasi,
    Tindakan tindakan,
  ) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus Tindakan?'),
        content: Text(
          'Apakah Anda yakin ingin menghapus tindakan ${tindakan.kode} - ${tindakan.deskripsi}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              context.read<TindakanBloc>().add(
                RemoveTindakanFromRegistrasiEvent(
                  registrasiId: registrasi.id,
                  tindakanId: tindakan.id,
                ),
              );
            },
            style: TextButton.styleFrom(foregroundColor: AppColors.destructive),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
  }

  Widget _buildTindakanCard(Registrasi registrasi) {
    // Using Builder to get a context that has access to the Providers if needed,
    // but mainly to pass to the helper methods that require context.
    return Builder(
      builder: (context) {
        return AppCard(
          titleWidget: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Tindakan (Layanan)',
                style: AppTypography.h3.copyWith(
                  color: AppColors.cardForeground,
                ),
              ),
              InkWell(
                onTap: () => _navigateToTindakanSearch(context, registrasi),
                borderRadius: BorderRadius.circular(4),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.add_rounded,
                        size: 16,
                        color: AppColors.secondary,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Tambah',
                        style: AppTypography.caption.copyWith(
                          color: AppColors.secondary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          content: Column(
            children: registrasi.tindakanList!.map((tindakan) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${tindakan.kode} - ${tindakan.deskripsi}',
                            style: AppTypography.bodySmall.copyWith(
                              fontWeight: FontWeight.w600,
                              color: AppColors.foreground,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${tindakan.pivot?.jumlah ?? 1}x @ ${tindakan.formattedTarif}',
                            style: AppTypography.caption.copyWith(
                              color: AppColors.mutedForeground,
                            ),
                          ),
                          if (tindakan.pivot?.petugasNama != null &&
                              tindakan.pivot!.petugasNama.isNotEmpty)
                            Text(
                              'Oleh: ${tindakan.pivot!.petugasNama}',
                              style: AppTypography.caption.copyWith(
                                color: AppColors.primary,
                                fontStyle: FontStyle.italic,
                                fontSize: 11,
                              ),
                            ),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          tindakan.pivot?.isFree == true
                              ? 'Gratis'
                              : 'Rp ${(tindakan.pivot?.calculatedSubtotal ?? 0).toStringAsFixed(0)}',
                          style: AppTypography.bodySmall.copyWith(
                            fontWeight: FontWeight.bold,
                            color: tindakan.pivot?.isFree == true
                                ? AppColors.statusSuccess
                                : AppColors.foreground,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            InkWell(
                              onTap: () => _navigateToTindakanEdit(
                                context,
                                registrasi,
                                tindakan,
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(4),
                                child: Icon(
                                  Icons.edit_rounded,
                                  size: 18,
                                  color: AppColors.primary,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            InkWell(
                              onTap: () => _confirmDeleteTindakan(
                                context,
                                registrasi,
                                tindakan,
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(4),
                                child: Icon(
                                  Icons.delete_outline_rounded,
                                  size: 18,
                                  color: AppColors.destructive.withValues(
                                    alpha: 0.6,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        );
      },
    );
  }

  Widget _buildGenerateTagihanButton(
    BuildContext context,
    Registrasi registrasi,
    bool isLoading,
  ) {
    return AppButton(
      onPressed: isLoading
          ? null
          : () {
              context.read<RegistrasiDetailBloc>().add(
                GenerateTagihanEvent(registrasiId: registrasi.id),
              );
            },
      isLoading: isLoading,
      fullWidth: true,
      size: ButtonSize.lg,
      icon: Icons.receipt_long_rounded,
      child: const Text('Buat Tagihan'),
    );
  }

  Widget _buildExistingTagihanActions(
    BuildContext context,
    Registrasi registrasi,
    bool isLoading,
  ) {
    return Column(
      children: [
        AppButton(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) =>
                    TagihanDetailPage(tagihanId: registrasi.tagihan!.id),
              ),
            );
          },
          variant: ButtonVariant.secondary,
          fullWidth: true,
          size: ButtonSize.lg,
          icon: Icons.receipt_long_rounded,
          child: const Text('Lihat Tagihan'),
        ),
        const SizedBox(height: 12),
        AppButton(
          onPressed: isLoading
              ? null
              : () {
                  context.read<RegistrasiDetailBloc>().add(
                    GenerateTagihanEvent(registrasiId: registrasi.id),
                  );
                },
          isLoading: isLoading,
          variant: ButtonVariant.outline,
          fullWidth: true,
          icon: Icons.refresh_rounded,
          child: const Text('Hitung Ulang'),
        ),
      ],
    );
  }
}
