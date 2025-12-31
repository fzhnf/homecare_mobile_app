import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/app_decorations.dart';
import '../../../../core/widgets/app_input.dart';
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
          TagihanListBloc(apiClient: context.read<ApiClient>())
            ..add(const LoadTagihanListEvent()),
      child: const _TagihanListView(),
    );
  }
}

class _TagihanListView extends StatefulWidget {
  const _TagihanListView();

  @override
  State<_TagihanListView> createState() => _TagihanListViewState();
}

class _TagihanListViewState extends State<_TagihanListView> {
  final _searchController = TextEditingController();
  final _scrollController = ScrollController();
  StatusPembayaran? _selectedStatus;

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
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      context.read<TagihanListBloc>().add(const LoadMoreTagihanEvent());
    }
  }

  @override
  Widget build(BuildContext context) {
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
      body: Column(
        children: [
          _buildSearchAndFilter(),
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
  }

  Widget _buildSearchAndFilter() {
    return Container(
      padding: const EdgeInsets.all(16),
      color: AppColors.card,
      child: Column(
        children: [
          SearchInput(
            controller: _searchController,
            hint: 'Cari No. Invoice, Nama Pasien...',
            onChanged: (value) {
              context.read<TagihanListBloc>().add(
                SearchTagihanEvent(query: value),
              );
            },
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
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
        ],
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
