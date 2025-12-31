import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/app_decorations.dart';
import '../../../../core/widgets/app_input.dart';
import '../../../../core/widgets/app_badge.dart';
import '../../../../core/widgets/app_skeleton.dart';
import '../../../../core/utils/formatters.dart';
import '../../domain/entities/registrasi.dart';
import '../bloc/registrasi_list_bloc.dart';
import '../bloc/registrasi_list_event_state.dart';
import 'registrasi_detail_page.dart';

/// Registrasi list page.
class RegistrasiListPage extends StatelessWidget {
  const RegistrasiListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          RegistrasiListBloc(apiClient: context.read<ApiClient>())
            ..add(const LoadRegistrasiListEvent()),
      child: const _RegistrasiListView(),
    );
  }
}

class _RegistrasiListView extends StatefulWidget {
  const _RegistrasiListView();

  @override
  State<_RegistrasiListView> createState() => _RegistrasiListViewState();
}

class _RegistrasiListViewState extends State<_RegistrasiListView> {
  final _searchController = TextEditingController();
  final _scrollController = ScrollController();
  RegistrasiStatus? _selectedStatus;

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
      context.read<RegistrasiListBloc>().add(const LoadMoreRegistrasiEvent());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.card,
        title: Text(
          'Registrasi',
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
                context.read<RegistrasiListBloc>().add(
                  const RefreshRegistrasiListEvent(),
                );
              },
              child: BlocBuilder<RegistrasiListBloc, RegistrasiState>(
                builder: (context, state) {
                  if (state is RegistrasiLoading) {
                    return _buildLoadingSkeleton();
                  } else if (state is RegistrasiError) {
                    return _buildErrorState(state.message);
                  } else if (state is RegistrasiLoaded) {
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
          // Search bar
          SearchInput(
            controller: _searchController,
            hint: 'Cari No. Registrasi, Nama Pasien...',
            onChanged: (value) {
              context.read<RegistrasiListBloc>().add(
                SearchRegistrasiEvent(query: value),
              );
            },
          ),
          const SizedBox(height: 12),
          // Status filter chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildStatusChip(null, 'Semua'),
                const SizedBox(width: 8),
                ...RegistrasiStatus.values.map(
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

  Widget _buildStatusChip(RegistrasiStatus? status, String label) {
    final isSelected = _selectedStatus == status;
    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (selected) {
        setState(() => _selectedStatus = selected ? status : null);
        context.read<RegistrasiListBloc>().add(
          FilterByStatusEvent(status: _selectedStatus),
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
                context.read<RegistrasiListBloc>().add(
                  const LoadRegistrasiListEvent(),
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

  Widget _buildList(RegistrasiLoaded state) {
    if (state.registrasiList.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.assignment_outlined,
              size: 64,
              color: AppColors.mutedForeground.withValues(alpha: 0.3),
            ),
            const SizedBox(height: 16),
            Text(
              'Tidak ada registrasi',
              style: AppTypography.h3.copyWith(color: AppColors.foreground),
            ),
            const SizedBox(height: 8),
            Text(
              state.search != null
                  ? 'Tidak ditemukan hasil untuk "${state.search}"'
                  : 'Belum ada data registrasi',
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
      itemCount: state.registrasiList.length + (state.isLoadingMore ? 1 : 0),
      itemBuilder: (context, index) {
        if (index == state.registrasiList.length) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: CircularProgressIndicator(),
            ),
          );
        }

        final registrasi = state.registrasiList[index];
        return _RegistrasiListItem(
          registrasi: registrasi,
          onTap: () => _navigateToDetail(registrasi),
        );
      },
    );
  }

  void _navigateToDetail(Registrasi registrasi) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => RegistrasiDetailPage(registrasiId: registrasi.id),
      ),
    );
  }
}

/// Registrasi list item widget.
class _RegistrasiListItem extends StatelessWidget {
  const _RegistrasiListItem({required this.registrasi, required this.onTap});

  final Registrasi registrasi;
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
              // Header: No. Reg + Status
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      registrasi.noReg,
                      style: AppTypography.h4.copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppColors.foreground,
                      ),
                    ),
                  ),
                  StatusBadge(status: registrasi.status.value),
                ],
              ),
              const SizedBox(height: 8),

              // Patient name
              if (registrasi.pasien != null) ...[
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
                        registrasi.pasien!.nama,
                        style: AppTypography.body.copyWith(
                          color: AppColors.foreground,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
              ],

              // Visit type + Date
              Row(
                children: [
                  VisitTypeBadge(type: registrasi.jenisKunjungan),
                  const SizedBox(width: 8),
                  Icon(
                    Icons.calendar_today_rounded,
                    size: 14,
                    color: AppColors.mutedForeground,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    Formatters.formatDate(registrasi.tglJamReg),
                    style: AppTypography.caption.copyWith(
                      color: AppColors.mutedForeground,
                    ),
                  ),
                ],
              ),

              // Billing requirements progress
              if (!registrasi.isReadyForBilling &&
                  registrasi.status != RegistrasiStatus.selesai &&
                  registrasi.status != RegistrasiStatus.batal) ...[
                const SizedBox(height: 12),
                _buildProgressIndicator(),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProgressIndicator() {
    final completed = registrasi.completedRequirementsCount;
    final total = registrasi.billingRequirements.length;
    final progress = completed / total;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Kelengkapan Data',
              style: AppTypography.caption.copyWith(
                color: AppColors.mutedForeground,
              ),
            ),
            Text(
              '$completed/$total',
              style: AppTypography.caption.copyWith(
                color: progress < 1
                    ? AppColors.statusPending
                    : AppColors.secondary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: AppRadius.borderRadiusFull,
          child: LinearProgressIndicator(
            value: progress,
            backgroundColor: AppColors.muted,
            valueColor: AlwaysStoppedAnimation(
              progress < 1 ? AppColors.statusPending : AppColors.secondary,
            ),
            minHeight: 6,
          ),
        ),
      ],
    );
  }
}
