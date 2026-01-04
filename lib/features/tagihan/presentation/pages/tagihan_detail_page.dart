import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:open_filex/open_filex.dart';
import '../../domain/repositories/tagihan_repository.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/app_decorations.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_skeleton.dart';
import '../../../../core/utils/formatters.dart';
import '../../domain/entities/tagihan.dart';
import '../bloc/tagihan_detail_bloc.dart';
import '../bloc/tagihan_detail_event_state.dart';
import '../../../registrasi/presentation/pages/registrasi_detail_page.dart';

/// Tagihan detail page.
class TagihanDetailPage extends StatelessWidget {
  const TagihanDetailPage({super.key, required this.tagihanId});

  final int tagihanId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          TagihanDetailBloc(repository: context.read<TagihanRepository>())
            ..add(LoadTagihanDetailEvent(id: tagihanId)),
      child: const _TagihanDetailView(),
    );
  }
}

class _TagihanDetailView extends StatelessWidget {
  const _TagihanDetailView();

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<TagihanDetailBloc, TagihanDetailState>(
      listener: (context, state) {
        if (state is PaymentMarkedState) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Tagihan berhasil ditandai lunas'),
              backgroundColor: AppColors.secondary,
            ),
          );
        } else if (state is PdfDownloadedState) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('PDF berhasil diunduh'),
              backgroundColor: AppColors.secondary,
              action: SnackBarAction(
                label: 'Buka',
                textColor: Colors.white,
                onPressed: () {
                  OpenFilex.open(state.filePath);
                },
              ),
            ),
          );
        } else if (state is TagihanDetailError) {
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
    );
  }

  AppBar _buildAppBar(BuildContext context, TagihanDetailState state) {
    String title = 'Detail Tagihan';
    if (state is TagihanDetailLoaded) {
      title = state.tagihan.noInvoice;
    } else if (state is PaymentMarkedState) {
      title = state.tagihan.noInvoice;
    }

    return AppBar(
      backgroundColor: AppColors.card,
      title: Text(
        title,
        style: AppTypography.h3.copyWith(color: AppColors.foreground),
      ),
      elevation: 0,
      actions: [
        if (state is TagihanDetailLoaded || state is PaymentMarkedState) ...[
          IconButton(
            icon: const Icon(Icons.picture_as_pdf_rounded),
            tooltip: 'Download PDF',
            onPressed: () {
              final tagihan = state is TagihanDetailLoaded
                  ? state.tagihan
                  : (state as PaymentMarkedState).tagihan;
              context.read<TagihanDetailBloc>().add(
                DownloadPdfEvent(tagihanId: tagihan.id),
              );
            },
          ),
        ],
      ],
    );
  }

  Widget _buildBody(BuildContext context, TagihanDetailState state) {
    if (state is TagihanDetailLoading) {
      return _buildLoadingSkeleton();
    } else if (state is TagihanDetailError) {
      return _buildErrorState(context, state.message);
    } else if (state is TagihanDetailLoaded) {
      return _buildContent(context, state.tagihan, state.isProcessing);
    } else if (state is PaymentMarkedState) {
      return _buildContent(context, state.tagihan, false);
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
    Tagihan tagihan,
    bool isProcessing,
  ) {
    return RefreshIndicator(
      onRefresh: () async {
        context.read<TagihanDetailBloc>().add(
          LoadTagihanDetailEvent(id: tagihan.id),
        );
      },
      child: SingleChildScrollView(
        padding: AppSpacing.pagePadding,
        physics: const AlwaysScrollableScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Invoice Header
            _buildHeaderCard(tagihan),
            const SizedBox(height: 16),

            // Patient & Registration Info
            if (tagihan.registrasi != null) ...[
              _buildRegistrasiCard(tagihan),
              const SizedBox(height: 16),
            ],

            // Invoice Items
            if (tagihan.items != null && tagihan.items!.isNotEmpty) ...[
              _buildItemsCard(tagihan),
              const SizedBox(height: 16),
            ],

            // Total Summary
            _buildTotalCard(tagihan),
            const SizedBox(height: 16),

            // Mark as Paid Button (if not already paid)
            if (tagihan.statusPembayaran.isPending) ...[
              _buildMarkAsPaidButton(context, tagihan, isProcessing),
              const SizedBox(height: 16),
              AppButton(
                onPressed: () {
                  if (tagihan.registrasi != null) {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => RegistrasiDetailPage(
                          registrasiId: tagihan.registrasi!.id,
                        ),
                      ),
                    );
                  } else {
                    Navigator.of(context).pop();
                  }
                },
                variant: ButtonVariant.ghost,
                fullWidth: true,
                icon: Icons.medical_services_outlined,
                child: const Text('Lihat Data Klinis'),
              ),
              const SizedBox(height: 24),
            ],

            if (!tagihan.statusPembayaran.isPending) ...[
              const SizedBox(height: 16),
              AppButton(
                onPressed: () {
                  context.read<TagihanDetailBloc>().add(
                    DownloadPdfEvent(tagihanId: tagihan.id),
                  );
                },
                variant: ButtonVariant.outline,
                fullWidth: true,
                size: ButtonSize.lg,
                icon: Icons.picture_as_pdf_rounded,
                child: const Text('Cetak / Download PDF'),
              ),
              const SizedBox(height: 16),
              AppButton(
                onPressed: () {
                  if (tagihan.registrasi != null) {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => RegistrasiDetailPage(
                          registrasiId: tagihan.registrasi!.id,
                        ),
                      ),
                    );
                  } else {
                    Navigator.of(context).pop();
                  }
                },
                variant: ButtonVariant.ghost,
                fullWidth: true,
                icon: Icons.medical_services_outlined,
                child: const Text('Lihat Data Klinis'),
              ),
              const SizedBox(height: 24),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderCard(Tagihan tagihan) {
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
                    Text(
                      tagihan.noInvoice,
                      style: AppTypography.h2.copyWith(
                        color: AppColors.foreground,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Tanggal: ${Formatters.formatDate(tagihan.tanggalInvoice)}',
                      style: AppTypography.body.copyWith(
                        color: AppColors.mutedForeground,
                      ),
                    ),
                  ],
                ),
              ),
              _buildPaymentStatusBadge(tagihan.statusPembayaran),
            ],
          ),
          if (tagihan.isPrinted) ...[
            const SizedBox(height: 12),
            const Divider(),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(
                  Icons.print_rounded,
                  size: 16,
                  color: AppColors.mutedForeground,
                ),
                const SizedBox(width: 8),
                Text(
                  'Dicetak: ${Formatters.formatDateTime(tagihan.tanggalCetak)}',
                  style: AppTypography.caption.copyWith(
                    color: AppColors.mutedForeground,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildPaymentStatusBadge(StatusPembayaran status) {
    Color backgroundColor;
    Color foregroundColor;

    switch (status) {
      case StatusPembayaran.sudahDibayar:
        backgroundColor = AppColors.secondary.withValues(alpha: 0.1);
        foregroundColor = AppColors.secondary;
        break;
      case StatusPembayaran.belumDibayar:
        backgroundColor = AppColors.statusPending.withValues(alpha: 0.1);
        foregroundColor = AppColors.statusPending;
        break;
      case StatusPembayaran.batal:
        backgroundColor = AppColors.destructive.withValues(alpha: 0.1);
        foregroundColor = AppColors.destructive;
        break;
      default:
        backgroundColor = AppColors.muted;
        foregroundColor = AppColors.mutedForeground;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: AppRadius.borderRadiusMd,
      ),
      child: Text(
        status.label,
        style: AppTypography.bodySmall.copyWith(
          color: foregroundColor,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildRegistrasiCard(Tagihan tagihan) {
    final reg = tagihan.registrasi!;
    return AppCard(
      title: 'Informasi Pasien',
      content: Column(
        children: [
          if (reg.pasien != null) ...[
            _buildDetailRow('Nama', reg.pasien!.nama),
            _buildDetailRow('MRN', reg.pasien!.mrn),
          ],
          _buildDetailRow('No. Kunjungan', reg.noReg),
          _buildDetailRow('Jenis Kunjungan', reg.jenisKunjungan),
          _buildDetailRow(
            'Tanggal Layanan',
            Formatters.formatDate(reg.tglJamReg),
          ),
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
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.foreground,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildItemsCard(Tagihan tagihan) {
    return AppCard(
      title: 'Rincian Biaya',
      content: Column(
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              children: [
                Expanded(
                  flex: 3,
                  child: Text(
                    'Deskripsi',
                    style: AppTypography.caption.copyWith(
                      color: AppColors.mutedForeground,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Expanded(
                  child: Text(
                    'Qty',
                    style: AppTypography.caption.copyWith(
                      color: AppColors.mutedForeground,
                      fontWeight: FontWeight.w600,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    'Subtotal',
                    style: AppTypography.caption.copyWith(
                      color: AppColors.mutedForeground,
                      fontWeight: FontWeight.w600,
                    ),
                    textAlign: TextAlign.right,
                  ),
                ),
              ],
            ),
          ),
          const Divider(),
          // Items
          ...tagihan.items!.map(
            (item) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: Text(
                      item.deskripsi,
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.foreground,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      '${item.jumlah}',
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.foreground,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: Text(
                      item.formattedSubtotal,
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.foreground,
                        fontWeight: FontWeight.w500,
                      ),
                      textAlign: TextAlign.right,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTotalCard(Tagihan tagihan) {
    return AppCard(
      borderColor: AppColors.primary,
      content: Column(
        children: [
          if (tagihan.deposit > 0) ...[
            _buildTotalRow(
              'Total Biaya',
              tagihan.formattedTotal,
              isTotal: false,
            ),
            _buildTotalRow(
              'Deposit',
              'Rp ${Formatters.formatNumber(tagihan.deposit)}',
              isTotal: false,
            ),
          ],
          const Divider(),
          _buildTotalRow(
            'Jumlah Dibayar',
            tagihan.formattedAmountDue,
            isTotal: true,
          ),
          if (tagihan.terbilang != null) ...[
            const SizedBox(height: 8),
            Text(
              tagihan.terbilang!,
              style: AppTypography.caption.copyWith(
                color: AppColors.mutedForeground,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildTotalRow(String label, String value, {bool isTotal = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              label,
              style: isTotal
                  ? AppTypography.h4.copyWith(
                      color: AppColors.foreground,
                      fontWeight: FontWeight.w600,
                    )
                  : AppTypography.body
                      .copyWith(color: AppColors.mutedForeground),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            value,
            style: isTotal
                ? AppTypography.h2.copyWith(color: AppColors.primary)
                : AppTypography.body.copyWith(color: AppColors.foreground),
          ),
        ],
      ),
    );
  }

  Widget _buildMarkAsPaidButton(
    BuildContext context,
    Tagihan tagihan,
    bool isLoading,
  ) {
    return Column(
      children: [
        AppButton(
          onPressed: isLoading
              ? null
              : () {
                  _showConfirmDialog(context, tagihan);
                },
          isLoading: isLoading,
          fullWidth: true,
          size: ButtonSize.lg,
          icon: Icons.check_circle_outline_rounded,
          child: const Text('Tandai Lunas'),
        ),
        const SizedBox(height: 16),
        AppButton(
          onPressed: () {
            context.read<TagihanDetailBloc>().add(
              DownloadPdfEvent(tagihanId: tagihan.id),
            );
          },
          variant: ButtonVariant.outline,
          fullWidth: true,
          size: ButtonSize.lg,
          icon: Icons.picture_as_pdf_rounded,
          child: const Text('Cetak / Download PDF'),
        ),
      ],
    );
  }

  void _showConfirmDialog(BuildContext context, Tagihan tagihan) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Konfirmasi Pembayaran'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Apakah Anda yakin ingin menandai tagihan ${tagihan.noInvoice} sebagai lunas?',
            ),
            const SizedBox(height: 16),
            const Text(
              'Nama Kasir / Penerima',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: controller,
              decoration: const InputDecoration(
                hintText: 'Masukkan nama...',
                border: OutlineInputBorder(),
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              if (controller.text.trim().isEmpty) {
                // Simple validation
                return;
              }
              Navigator.of(dialogContext).pop();
              context.read<TagihanDetailBloc>().add(
                MarkAsPaidEvent(
                  tagihanId: tagihan.id,
                  dicetakOleh: controller.text.trim(),
                ),
              );
            },
            child: const Text('Ya, Tandai Lunas'),
          ),
        ],
      ),
    );
  }
}
