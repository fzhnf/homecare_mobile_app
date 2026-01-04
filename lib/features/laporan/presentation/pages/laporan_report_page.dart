import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../domain/repositories/laporan_repository.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_decorations.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_skeleton.dart';
import '../../../tagihan/domain/entities/tagihan.dart';
import '../../../tagihan/presentation/pages/tagihan_detail_page.dart';
import '../bloc/laporan_bloc.dart';
import '../bloc/laporan_event_state.dart';
import '../widgets/laporan_tagihan_item.dart';

class LaporanReportPage extends StatelessWidget {
  const LaporanReportPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => LaporanBloc(repository: context.read<LaporanRepository>())
        ..add(const LoadReportEvent()),
      child: const _LaporanReportView(),
    );
  }
}

class _LaporanReportView extends StatefulWidget {
  const _LaporanReportView();

  @override
  State<_LaporanReportView> createState() => _LaporanReportViewState();
}

class _LaporanReportViewState extends State<_LaporanReportView> {
  final _searchController = TextEditingController();
  final _searchFocusNode = FocusNode();
  final _currencyFormat = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );


  bool _isSearching = false;

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  void _toggleSearch() {
    setState(() {
      _isSearching = !_isSearching;
      if (_isSearching) {
        _searchFocusNode.requestFocus();
      } else {
        _searchController.clear();
        _searchFocusNode.unfocus();
        // Refresh with empty search
        context.read<LaporanBloc>().add(const LoadReportEvent());
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.card,
        title: _isSearching
            ? TextField(
                controller: _searchController,
                focusNode: _searchFocusNode,
                autofocus: true,
                style: AppTypography.body.copyWith(color: AppColors.foreground),
                decoration: InputDecoration(
                  hintText: 'Cari No. Invoice, Nama Pasien...',
                  hintStyle: AppTypography.body.copyWith(
                    color: AppColors.mutedForeground,
                  ),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.zero,
                ),
                onChanged: (value) {
                  context.read<LaporanBloc>().add(
                        LoadReportEvent(search: value),
                      );
                },
              )
            : Text(
                'Laporan Tagihan',
                style: AppTypography.h3.copyWith(color: AppColors.foreground),
              ),
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(
              _isSearching ? Icons.close : Icons.search,
              color: AppColors.foreground,
            ),
            onPressed: _toggleSearch,
          ),
        ],
      ),
      body: Column(
        children: [
          _buildStatsBar(),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async {
                context
                    .read<LaporanBloc>()
                    .add(LoadReportEvent(search: _searchController.text));
              },
              child: BlocBuilder<LaporanBloc, LaporanState>(
                builder: (context, state) {
                  if (state is LaporanLoading) {
                    return _buildLoadingSkeleton();
                  } else if (state is LaporanError) {
                    return _buildErrorState(state.message ?? 'Terjadi kesalahan');
                  } else if (state is ReportLoaded) {
                    return _buildList(state);
                  }
                  return const SizedBox.shrink();
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsBar() {
    return BlocBuilder<LaporanBloc, LaporanState>(
      builder: (context, state) {
        int totalCount = 0;
        double totalValue = 0;

        if (state is ReportLoaded) {
          totalCount = state.tagihans.length;
          totalValue = state.tagihans.fold(
            0.0,
            (sum, tagihan) => sum + tagihan.biayaYangHarusDibayar,
          );
        }

        if (totalCount == 0) return const SizedBox.shrink();

        return Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: const BoxDecoration(
            color: AppColors.card,
            border: Border(bottom: BorderSide(color: AppColors.border)),
          ),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildCompactStat(
                  'Total',
                  totalCount.toString(),
                  AppColors.amber,
                ),
                const SizedBox(width: 24),
                _buildCompactStat(
                  'Total Nilai',
                  _currencyFormat.format(totalValue),
                  AppColors.orange,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildCompactStat(String label, String value, Color color) {
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(
          '$label: ',
          style: const TextStyle(
            fontSize: 12,
            color: AppColors.mutedForeground,
            fontWeight: FontWeight.w500,
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 12,
            color: AppColors.foreground,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }


  Widget _buildLoadingSkeleton() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: 6,
      itemBuilder: (context, index) => const Padding(
        padding: EdgeInsets.only(bottom: 12),
        child: ListItemSkeleton(),
      ),
    );
  }

  Widget _buildErrorState(String message) {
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
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () {
                context.read<LaporanBloc>().add(const LoadReportEvent());
              },
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Coba Lagi'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildList(ReportLoaded state) {
    if (state.tagihans.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.receipt_long_outlined,
              size: 64,
              color: AppColors.mutedForeground.withValues(alpha: 0.3),
            ),
            const SizedBox(height: 16),
            Text(
              'Tidak ada tagihan',
              style: AppTypography.h3.copyWith(color: AppColors.foreground),
            ),
            const SizedBox(height: 8),
            Text(
              'Semua tagihan sudah dicetak',
              style: AppTypography.body.copyWith(
                color: AppColors.mutedForeground,
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      itemCount: state.tagihans.length,
      itemBuilder: (context, index) {
        final tagihan = state.tagihans[index];
        return LaporanTagihanItem(
          tagihan: tagihan,
          onTap: () => _navigateToDetail(tagihan),
        );
      },
    );
  }

  void _navigateToDetail(Tagihan tagihan) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => TagihanDetailPage(tagihanId: tagihan.id),
      ),
    );
  }
}
