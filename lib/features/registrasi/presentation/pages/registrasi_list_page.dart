import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/repositories/registrasi_repository.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/app_decorations.dart';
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
          RegistrasiListBloc(repository: context.read<RegistrasiRepository>())
            ..add(const LoadRegistrasiListEvent()),
      child: const _RegistrasiListView(),
    );
  }
}

/// Registrasi list content widget (for embedding in tabs without Scaffold/AppBar).
class RegistrasiListContent extends StatelessWidget {
  const RegistrasiListContent({super.key});

  @override
  Widget build(BuildContext context) {
    return const _RegistrasiListView(embedded: true);
  }
}

class _RegistrasiListView extends StatefulWidget {
  const _RegistrasiListView({this.embedded = false});

  final bool embedded;

  @override
  State<_RegistrasiListView> createState() => _RegistrasiListViewState();
}

class _RegistrasiListViewState extends State<_RegistrasiListView> {
  final _searchController = TextEditingController();
  final _scrollController = ScrollController();
  RegistrasiStatus? _selectedStatus;
  String? _selectedPeriod;
  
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
      context.read<RegistrasiListBloc>().add(const LoadMoreRegistrasiEvent());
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
                _buildPeriodFilterSection(),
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
          'Kunjungan',
          style: AppTypography.h3.copyWith(color: AppColors.foreground),
        ),
        elevation: 0,
      ),
      body: body,
    );
  }

  Widget _buildStatsBar() {
    return BlocBuilder<RegistrasiListBloc, RegistrasiState>(
      builder: (context, state) {
        int total = 0;
        int belumDiisi = 0;
        int siapBilling = 0;
        int selesai = 0;

        if (state is RegistrasiLoaded) {
          total = state.total;
          belumDiisi = state.registrasiList
              .where((e) => e.status == RegistrasiStatus.belumDiisi)
              .length;
          siapBilling = state.registrasiList
              .where(
                (e) =>
                    e.isReadyForBilling && e.status != RegistrasiStatus.selesai,
              )
              .length;
          selesai = state.registrasiList
              .where((e) => e.status == RegistrasiStatus.selesai)
              .length;
        }

        if (total == 0) return const SizedBox.shrink();

        return Column(
          children: [
            // Segmented Bar
            SizedBox(
              height: 4,
              child: Row(
                children: [
                  if (belumDiisi > 0)
                    Expanded(
                      flex: belumDiisi,
                      child: Container(color: Colors.amber),
                    ),
                  if (siapBilling > 0)
                    Expanded(
                      flex: siapBilling,
                      child: Container(color: Colors.blueAccent),
                    ),
                  if (selesai > 0)
                    Expanded(
                      flex: selesai,
                      child: Container(color: Colors.green),
                    ),
                  if (total > (belumDiisi + siapBilling + selesai))
                    Expanded(
                      flex: total - (belumDiisi + siapBilling + selesai),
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
                    _buildCompactStat('Total', total.toString(), Colors.blue),
                    const SizedBox(width: 12),
                    _buildCompactStat(
                      'Belum Diisi',
                      belumDiisi.toString(),
                      Colors.amber,
                    ),
                    const SizedBox(width: 12),
                    _buildCompactStat(
                      'Siap Billing',
                      siapBilling.toString(),
                      Colors.blueAccent,
                    ),
                    const SizedBox(width: 12),
                    _buildCompactStat(
                      'Selesai',
                      selesai.toString(),
                      Colors.green,
                    ),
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
          style: TextStyle(
            fontSize: 12,
            color: AppColors.foreground,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildStatusFilter() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      color: AppColors.background,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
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
    );
  }

  Widget _buildPeriodFilterSection() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: _buildPeriodFilter(),
    );
  }

  Widget _buildPeriodFilter() {
    return DropdownButtonFormField<String>(
      initialValue: _selectedPeriod,
      decoration: InputDecoration(
        labelText: 'Periode',
        filled: true,
        fillColor: AppColors.card,
        border: OutlineInputBorder(
          borderRadius: AppRadius.borderRadiusMd,
          borderSide: BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: AppRadius.borderRadiusMd,
          borderSide: BorderSide(color: AppColors.border),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 12,
        ),
      ),
      items: const [
        DropdownMenuItem(value: null, child: Text('Semua Waktu')),
        DropdownMenuItem(value: 'today', child: Text('Hari Ini')),
        DropdownMenuItem(value: '7days', child: Text('7 Hari Terakhir')),
        DropdownMenuItem(value: '30days', child: Text('30 Hari Terakhir')),
        DropdownMenuItem(value: 'this_month', child: Text('Bulan Ini')),
        DropdownMenuItem(value: 'last_month', child: Text('Bulan Lalu')),
        DropdownMenuItem(value: 'this_year', child: Text('Tahun Ini')),
      ],
      onChanged: (value) {
        setState(() => _selectedPeriod = value);
        context.read<RegistrasiListBloc>().add(
          FilterByPeriodEvent(period: value),
        );
      },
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
              'Tidak ada kunjungan',
              style: AppTypography.h3.copyWith(color: AppColors.foreground),
            ),
            const SizedBox(height: 8),
            Text(
              state.search != null
                  ? 'Tidak ditemukan hasil untuk "${state.search}"'
                  : 'Belum ada data kunjungan',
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

              const SizedBox(height: 12),
              const Divider(height: 1),
              const SizedBox(height: 8),

              // Actions
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton.icon(
                    onPressed: onTap,
                    icon: const Icon(Icons.visibility_rounded, size: 16),
                    label: const Text('Lihat Detail'),
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.primary,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                  ),
                ],
              ),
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
