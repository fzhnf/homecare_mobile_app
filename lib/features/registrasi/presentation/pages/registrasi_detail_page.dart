import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:homecare_mobile_app/features/anamnesa/presentation/pages/anamnesa_form_page.dart';
import 'package:homecare_mobile_app/features/icd/domain/entities/icd.dart';
import '../../../../core/network/api_client.dart';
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
import '../../../icd/presentation/pages/icd_edit_page.dart'; // Add this

/// Registrasi detail page.
class RegistrasiDetailPage extends StatelessWidget {
  const RegistrasiDetailPage({super.key, required this.registrasiId});

  final int registrasiId;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) =>
              RegistrasiDetailBloc(apiClient: context.read<ApiClient>())
                ..add(LoadRegistrasiDetailEvent(id: registrasiId)),
        ),
        BlocProvider(
          create: (context) => IcdBloc(apiClient: context.read<ApiClient>()),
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
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: const Text('Tagihan berhasil dibuat'),
                backgroundColor: AppColors.secondary,
                action: SnackBarAction(
                  label: 'Lihat',
                  textColor: Colors.white,
                  onPressed: () {
                    // TODO: Navigate to tagihan detail
                  },
                ),
              ),
            );
          } else if (state is RegistrasiDetailError) {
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
    );
  }

  AppBar _buildAppBar(BuildContext context, RegistrasiDetailState state) {
    String title = 'Detail Registrasi';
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
      );
    } else if (state is TagihanGeneratedState) {
      return _buildContent(context, state.registrasi, false);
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
  ) {
    return SingleChildScrollView(
      padding: AppSpacing.pagePadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Patient & Status Header
          _buildHeaderCard(registrasi),
          const SizedBox(height: 16),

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
              registrasi.tindakanList!.isNotEmpty) ...[
            _buildTindakanCard(registrasi),
            const SizedBox(height: 16),
          ],

          // Generate Tagihan Button
          if (registrasi.status == RegistrasiStatus.belumDibuatTagihan ||
              (registrasi.isReadyForBilling &&
                  registrasi.status == RegistrasiStatus.belumDiisi)) ...[
            _buildGenerateTagihanButton(
              context,
              registrasi,
              isGeneratingTagihan,
            ),
            const SizedBox(height: 24),
          ],
        ],
      ),
    );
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

  Widget _buildTindakanCard(Registrasi registrasi) {
    return AppCard(
      title: 'Tindakan',
      content: Column(
        children: registrasi.tindakanList!.map((tindakan) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        tindakan.deskripsi,
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.foreground,
                        ),
                      ),
                      if (tindakan.pivot != null)
                        Text(
                          '${tindakan.pivot!.jumlah}x @ ${tindakan.formattedTarif}',
                          style: AppTypography.caption.copyWith(
                            color: AppColors.mutedForeground,
                          ),
                        ),
                    ],
                  ),
                ),
                if (tindakan.pivot != null)
                  Text(
                    'Rp ${Formatters.formatNumber(tindakan.pivot!.calculatedSubtotal)}',
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.foreground,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
              ],
            ),
          );
        }).toList(),
      ),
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
}
