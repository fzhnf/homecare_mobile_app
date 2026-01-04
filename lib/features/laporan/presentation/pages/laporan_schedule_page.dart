import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/repositories/laporan_repository.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_decorations.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_skeleton.dart';
import '../../../registrasi/domain/entities/registrasi.dart';
import '../../../registrasi/presentation/pages/registrasi_detail_page.dart';
import '../bloc/laporan_bloc.dart';
import '../bloc/laporan_event_state.dart';
import '../widgets/laporan_registrasi_item.dart';

class LaporanSchedulePage extends StatelessWidget {
  const LaporanSchedulePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          LaporanBloc(repository: context.read<LaporanRepository>())
            ..add(const LoadScheduleEvent()),
      child: const _LaporanScheduleView(),
    );
  }
}

class _LaporanScheduleView extends StatefulWidget {
  const _LaporanScheduleView();

  @override
  State<_LaporanScheduleView> createState() => _LaporanScheduleViewState();
}

class _LaporanScheduleViewState extends State<_LaporanScheduleView> {
  final _searchController = TextEditingController();
  final _searchFocusNode = FocusNode();
  String _selectedStatus = ''; // '' means all active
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
        context.read<LaporanBloc>().add(
          LoadScheduleEvent(search: '', status: _selectedStatus),
        );
      }
    });
  }

  void _onStatusChanged(String status) {
    setState(() => _selectedStatus = status);
    context.read<LaporanBloc>().add(
      LoadScheduleEvent(search: _searchController.text, status: status),
    );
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
                  hintText: 'Cari No. Kunjungan, Nama Pasien...',
                  hintStyle: AppTypography.body.copyWith(
                    color: AppColors.mutedForeground,
                  ),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.zero,
                ),
                onChanged: (value) {
                  context.read<LaporanBloc>().add(
                    LoadScheduleEvent(search: value, status: _selectedStatus),
                  );
                },
              )
            : Text(
                'Schedule',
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
          _buildSearchAndTabs(),
          _buildStatsBar(),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async {
                context.read<LaporanBloc>().add(
                  LoadScheduleEvent(
                    search: _searchController.text,
                    status: _selectedStatus,
                  ),
                );
              },
              child: BlocBuilder<LaporanBloc, LaporanState>(
                builder: (context, state) {
                  if (state is LaporanLoading) {
                    return _buildLoadingSkeleton();
                  } else if (state is LaporanError) {
                    return _buildErrorState(
                      state.message ?? 'Terjadi kesalahan',
                    );
                  } else if (state is ScheduleLoaded) {
                    // Update stats if needed, but for now just show list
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
        int total = 0;
        int perluPersetujuan = 0;
        int belumDiisi = 0;
        int belumTagihan = 0;

        if (state is ScheduleLoaded) {
          total = state.scheduleData.statusCounts.total;
          perluPersetujuan = state.scheduleData.statusCounts.perluPersetujuan;
          belumDiisi = state.scheduleData.statusCounts.belumDiisi;
          belumTagihan = state.scheduleData.statusCounts.belumDibuatTagihan;
        }

        if (total == 0) return const SizedBox.shrink();

        return Column(
          children: [
            // The thin segmented bar
            SizedBox(
              height: 4,
              child: Row(
                children: [
                  if (perluPersetujuan > 0)
                    Expanded(
                      flex: perluPersetujuan,
                      child: Container(color: AppColors.purple),
                    ),
                  if (belumDiisi > 0)
                    Expanded(
                      flex: belumDiisi,
                      child: Container(color: AppColors.amber),
                    ),
                  if (belumTagihan > 0)
                    Expanded(
                      flex: belumTagihan,
                      child: Container(color: AppColors.indigo),
                    ),
                  // If there are other statuses not accounted for in specific buckets but in total
                  if (total > (perluPersetujuan + belumDiisi + belumTagihan))
                    Expanded(
                      flex:
                          total -
                          (perluPersetujuan + belumDiisi + belumTagihan),
                      child: Container(color: AppColors.muted),
                    ),
                ],
              ),
            ),
            // Compact Legend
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
                    _buildCompactStat(
                      'Total',
                      total.toString(),
                      AppColors.primary,
                    ),
                    const SizedBox(width: 12),
                    _buildCompactStat(
                      'Persetujuan',
                      perluPersetujuan.toString(),
                      AppColors.purple,
                    ),
                    const SizedBox(width: 12),
                    _buildCompactStat(
                      'Belum Diisi',
                      belumDiisi.toString(),
                      AppColors.amber,
                    ),
                    const SizedBox(width: 12),
                    _buildCompactStat(
                      'Siap Billing',
                      belumTagihan.toString(),
                      AppColors.indigo,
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

  Widget _buildSearchAndTabs() {
    return Container(
      color: AppColors.card,
      child: Column(
        children: [
          BlocBuilder<LaporanBloc, LaporanState>(
            builder: (context, state) {
              int total = 0;
              int perluPersetujuan = 0;
              int belumDiisi = 0;
              int belumTagihan = 0;

              if (state is ScheduleLoaded) {
                total = state.scheduleData.statusCounts.total;
                perluPersetujuan =
                    state.scheduleData.statusCounts.perluPersetujuan;
                belumDiisi = state.scheduleData.statusCounts.belumDiisi;
                belumTagihan =
                    state.scheduleData.statusCounts.belumDibuatTagihan;
              }

              return SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: Row(
                  children: [
                    _buildTabItem('Semua', '', total, _selectedStatus == ''),
                    const SizedBox(width: 12),
                    _buildTabItem(
                      'Perlu Persetujuan',
                      RegistrasiStatus.perluPersetujuan.value,
                      perluPersetujuan,
                      _selectedStatus ==
                          RegistrasiStatus.perluPersetujuan.value,
                    ),
                    const SizedBox(width: 12),
                    _buildTabItem(
                      'Belum Diisi',
                      RegistrasiStatus.belumDiisi.value,
                      belumDiisi,
                      _selectedStatus == RegistrasiStatus.belumDiisi.value,
                    ),
                    const SizedBox(width: 12),
                    _buildTabItem(
                      'Belum Billing',
                      RegistrasiStatus.belumDibuatTagihan.value,
                      belumTagihan,
                      _selectedStatus ==
                          RegistrasiStatus.belumDibuatTagihan.value,
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildTabItem(String label, String value, int count, bool isSelected) {
    return InkWell(
      onTap: () => _onStatusChanged(value),
      borderRadius: AppRadius.borderRadiusLg,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? _getTabColor(value).withValues(alpha: 0.1)
              : AppColors.muted,
          borderRadius: AppRadius.borderRadiusLg,
          border: Border.all(
            color: isSelected ? _getTabColor(value) : Colors.transparent,
          ),
        ),
        child: Row(
          children: [
            Text(
              label,
              style: TextStyle(
                color: isSelected
                    ? _getTabColor(value)
                    : AppColors.mutedForeground,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                fontSize: 13,
              ),
            ),
            if (count > 0) ...[
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: isSelected
                      ? _getTabColor(value)
                      : AppColors.mutedForeground,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  count.toString(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ],
        ),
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
                context.read<LaporanBloc>().add(const LoadScheduleEvent());
              },
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Coba Lagi'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildList(ScheduleLoaded state) {
    if (state.scheduleData.registrasis.isEmpty) {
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
              'Tidak ada data',
              style: AppTypography.h3.copyWith(color: AppColors.foreground),
            ),
            const SizedBox(height: 8),
            Text(
              'Tidak ada kunjungan yang sesuai filter',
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
      itemCount: state.scheduleData.registrasis.length,
      itemBuilder: (context, index) {
        final registrasi = state.scheduleData.registrasis[index];
        return LaporanRegistrasiItem(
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

  Color _getTabColor(String value) {
    if (value == RegistrasiStatus.perluPersetujuan.value) return AppColors.purple;
    if (value == RegistrasiStatus.belumDiisi.value) return AppColors.amber;
    if (value == RegistrasiStatus.belumDibuatTagihan.value) return AppColors.indigo;
    return AppColors.primary;
  }
}
