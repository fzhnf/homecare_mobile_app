import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/repositories/tagihan_repository.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/app_decorations.dart';
import '../../../../core/widgets/app_skeleton.dart';
import '../../../../core/utils/formatters.dart';
import '../../domain/entities/tagihan.dart';
import '../bloc/tagihan_list_bloc.dart';
import '../bloc/tagihan_list_event_state.dart';
import 'tagihan_detail_page.dart';

/// Tagihan list page.
class TagihanListPage extends StatelessWidget {
  const TagihanListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          TagihanListBloc(repository: context.read<TagihanRepository>())
            ..add(const LoadTagihanListEvent()),
      child: const _TagihanListView(),
    );
  }
}

/// Tagihan list content widget (for embedding in tabs without Scaffold/AppBar).
class TagihanListContent extends StatelessWidget {
  const TagihanListContent({super.key});

  @override
  Widget build(BuildContext context) {
    return const _TagihanListView(embedded: true);
  }
}


class _TagihanListView extends StatefulWidget {
  const _TagihanListView({this.embedded = false});
  
  final bool embedded;

  @override
  State<_TagihanListView> createState() => _TagihanListViewState();
}

class _TagihanListViewState extends State<_TagihanListView> {
  final _searchController = TextEditingController();
  final _scrollController = ScrollController();
  StatusPembayaran? _selectedStatus;
  
  // Stats visibility
  bool _showStats = true;
  double _lastScrollOffset = 0;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    // Handle infinite scroll
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      context.read<TagihanListBloc>().add(const LoadMoreTagihanEvent());
    }
    
    // Handle stats visibility based on scroll direction
    final currentOffset = _scrollController.offset;
    if ((currentOffset - _lastScrollOffset).abs() > 10) {
      final scrollingDown = currentOffset > _lastScrollOffset && currentOffset > 50;
      final scrollingUp = currentOffset < _lastScrollOffset;
      
      if (scrollingDown && _showStats) {
        setState(() => _showStats = false);
      } else if (scrollingUp && !_showStats) {
        setState(() => _showStats = true);
      }
      _lastScrollOffset = currentOffset;
    }
  }

  @override
  Widget build(BuildContext context) {
    final body = Container(
      color: AppColors.background,
      child: Column(
        children: [
          // Collapsible stats and filter bar with smooth animation
          AnimatedCrossFade(
            duration: const Duration(milliseconds: 250),
            sizeCurve: Curves.easeInOut,
            firstChild: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildStatsBar(),
                _buildStatusFilter(),
              ],
            ),
            secondChild: const SizedBox.shrink(),
            crossFadeState: _showStats 
                ? CrossFadeState.showFirst 
                : CrossFadeState.showSecond,
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async {
                context.read<TagihanListBloc>().add(
                  const RefreshTagihanListEvent(),
                );
              },
              child: BlocBuilder<TagihanListBloc, TagihanState>(
                builder: (context, state) {
                  if (state is TagihanLoading) {
                    return _buildLoadingSkeleton();
                  } else if (state is TagihanError) {
                    return _buildErrorState(state.message);
                  } else if (state is TagihanLoaded) {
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
    
    // In embedded mode, return body directly (no Scaffold wrapper)
    if (widget.embedded) {
      return body;
    }
    
    // Full page mode with Scaffold and AppBar
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.card,
        title: Text(
          'Tagihan',
          style: AppTypography.h3.copyWith(color: AppColors.foreground),
        ),
        elevation: 0,
      ),
      body: body,
    );
  }


  Widget _buildStatsBar() {
    return BlocBuilder<TagihanListBloc, TagihanState>(
      builder: (context, state) {
        int total = 0;
        int lunas = 0;
        int belumBayar = 0;
        double totalNilai = 0;

        if (state is TagihanLoaded) {
          total = state.tagihanList.length; // Approximate total from loaded list
          lunas = state.tagihanList.where((e) => e.statusPembayaran == StatusPembayaran.sudahDibayar).length;
          belumBayar = state.tagihanList.where((e) => e.statusPembayaran == StatusPembayaran.belumDibayar).length;
          totalNilai = state.tagihanList.fold(0, (sum, e) => sum + e.biayaYangHarusDibayar);
        }

        if (total == 0) return const SizedBox.shrink();

        return Column(
          children: [
            // Segmented Bar
            SizedBox(
              height: 4,
              child: Row(
                children: [
                  if (lunas > 0)
                    Expanded(
                      flex: lunas,
                      child: Container(color: AppColors.secondary),
                    ),
                  if (belumBayar > 0)
                    Expanded(
                      flex: belumBayar,
                      child: Container(color: AppColors.statusPending),
                    ),
                  if (total > (lunas + belumBayar))
                    Expanded(
                      flex: total - (lunas + belumBayar),
                      child: Container(color: AppColors.muted),
                    ),
                ],
              ),
            ),
            // Legend
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: const BoxDecoration(
                color: AppColors.card,
                border: Border(bottom: BorderSide(color: AppColors.border)),
              ),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _buildCompactStat('Total', total.toString(), AppColors.primary),
                    const SizedBox(width: 12),
                    _buildCompactStat('Lunas', lunas.toString(), AppColors.secondary),
                    const SizedBox(width: 12),
                    _buildCompactStat('Belum Bayar', belumBayar.toString(), AppColors.statusPending),
                    const SizedBox(width: 12),
                    _buildCompactStat('Nilai: ${Formatters.formatCurrency(totalNilai)}', '', Colors.transparent),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildCompactStat(String label, String value, Color color) {
    return Row(
      children: [
        if (color != Colors.transparent) ...[
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
        ],
        Text(
          '$label: ',
          style: const TextStyle(fontSize: 12, color: AppColors.mutedForeground, fontWeight: FontWeight.w500),
        ),
        if (value.isNotEmpty)
          Text(
            value,
            style: const TextStyle(fontSize: 12, color: AppColors.foreground, fontWeight: FontWeight.bold),
          ),
      ],
    );
  }

  Widget _buildStatusFilter() {
    return Container(
      padding: const EdgeInsets.all(16),
      color: AppColors.card,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            _buildStatusChip(null, 'Semua'),
            const SizedBox(width: 8),
            ...StatusPembayaran.values.map(
              (status) => Padding(
                padding: const EdgeInsets.only(right: 8),
                child: _buildStatusChip(status, status.label),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusChip(StatusPembayaran? status, String label) {
    final isSelected = _selectedStatus == status;
    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (selected) {
        setState(() => _selectedStatus = selected ? status : null);
        context.read<TagihanListBloc>().add(
          FilterTagihanByStatusEvent(status: _selectedStatus),
        );
      },
      backgroundColor: AppColors.muted,
      selectedColor: AppColors.primary.withValues(alpha: 0.2),
      labelStyle: TextStyle(
        color: isSelected ? AppColors.primary : AppColors.mutedForeground,
        fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
      ),
      side: BorderSide(
        color: isSelected ? AppColors.primary : Colors.transparent,
      ),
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
                context.read<TagihanListBloc>().add(
                  const LoadTagihanListEvent(),
                );
              },
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Coba Lagi'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildList(TagihanLoaded state) {
    if (state.tagihanList.isEmpty) {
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
              state.search != null
                  ? 'Tidak ditemukan hasil untuk "${state.search}"'
                  : 'Belum ada data tagihan',
              style: AppTypography.body.copyWith(
                color: AppColors.mutedForeground,
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.all(16),
      itemCount: state.tagihanList.length + (state.isLoadingMore ? 1 : 0),
      itemBuilder: (context, index) {
        if (index == state.tagihanList.length) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: CircularProgressIndicator(),
            ),
          );
        }

        final tagihan = state.tagihanList[index];
        return _TagihanListItem(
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

/// Tagihan list item widget.
class _TagihanListItem extends StatelessWidget {
  const _TagihanListItem({required this.tagihan, required this.onTap});

  final Tagihan tagihan;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: AppRadius.borderRadiusLg),
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.borderRadiusLg,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header: Invoice number + Status
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      tagihan.noInvoice,
                      style: AppTypography.h4.copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppColors.foreground,
                      ),
                    ),
                  ),
                  _buildPaymentStatusBadge(tagihan.statusPembayaran),
                ],
              ),
              const SizedBox(height: 8),

              // Patient name (if available via registrasi)
              if (tagihan.registrasi?.pasien != null) ...[
                Row(
                  children: [
                    const Icon(
                      Icons.person_outline_rounded,
                      size: 16,
                      color: AppColors.mutedForeground,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        tagihan.registrasi!.pasien!.nama,
                        style: AppTypography.body.copyWith(
                          color: AppColors.foreground,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
              ],

              // Amount and date
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    tagihan.formattedTotal,
                    style: AppTypography.h3.copyWith(color: AppColors.primary),
                  ),
                  Row(
                    children: [
                      Icon(
                        Icons.calendar_today_rounded,
                        size: 14,
                        color: AppColors.mutedForeground,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        Formatters.formatDate(tagihan.tanggalInvoice),
                        style: AppTypography.caption.copyWith(
                          color: AppColors.mutedForeground,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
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
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: AppRadius.borderRadiusSm,
      ),
      child: Text(
        status.label,
        style: AppTypography.caption.copyWith(
          color: foregroundColor,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
