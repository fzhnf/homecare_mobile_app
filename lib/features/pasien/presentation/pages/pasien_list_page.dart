import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/app_decorations.dart';
import '../../../../core/widgets/app_skeleton.dart';
import '../../../../core/widgets/app_button.dart';
import '../../domain/repositories/pasien_repository.dart';
import '../../domain/entities/pasien.dart';
import '../bloc/pasien_bloc.dart';
import '../bloc/pasien_event_state.dart';
import 'pasien_form_page.dart';
import 'pasien_detail_page.dart';

/// Pasien list page with search and pagination.
class PasienListPage extends StatelessWidget {
  const PasienListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          PasienBloc(repository: context.read<PasienRepository>())
            ..add(const LoadPasienListEvent()),
      child: const _PasienListView(),
    );
  }
}

/// Pasien list content widget (for embedding in tabs without Scaffold/AppBar).
class PasienListContent extends StatelessWidget {
  const PasienListContent({super.key});

  @override
  Widget build(BuildContext context) {
    return const _PasienListView(embedded: true);
  }
}


class _PasienListView extends StatefulWidget {
  const _PasienListView({this.embedded = false});
  
  final bool embedded;

  @override
  State<_PasienListView> createState() => _PasienListViewState();
}

class _PasienListViewState extends State<_PasienListView> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();
  
  // Filter state
  String? _selectedGender;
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
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onScroll() {
    // Handle infinite scroll
    if (_isBottom) {
      context.read<PasienBloc>().add(const LoadMorePasienEvent());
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

  bool get _isBottom {
    if (!_scrollController.hasClients) return false;
    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.offset;
    return currentScroll >= (maxScroll * 0.9);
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
                _buildFilterBar(),
              ],
            ),
            secondChild: const SizedBox.shrink(),
            crossFadeState: _showStats 
                ? CrossFadeState.showFirst 
                : CrossFadeState.showSecond,
          ),

          // List Content
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async {
                context.read<PasienBloc>().add(const RefreshPasienListEvent());
              },
              child: BlocBuilder<PasienBloc, PasienState>(
                builder: (context, state) {
                  if (state is PasienLoading) {
                    return _buildLoading();
                  }

                  if (state is PasienError) {
                    return _buildError(state.message);
                  }

                  if (state is PasienListLoaded) {
                    if (state.pasienList.isEmpty) {
                      return _buildEmpty();
                    }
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
      return Stack(
        children: [
          body,
          Positioned(
            right: 16,
            bottom: 16,
            child: FloatingActionButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const PasienFormPage()),
                ).then((_) {
                  if (context.mounted) {
                    context.read<PasienBloc>().add(const RefreshPasienListEvent());
                  }
                });
              },
              backgroundColor: AppColors.primary,
              child: const Icon(Icons.add),
            ),
          ),
        ],
      );
    }
    
    // Full page mode with Scaffold and AppBar
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Data Pasien'),
        backgroundColor: AppColors.card,
        foregroundColor: AppColors.foreground,
        elevation: 0,
        centerTitle: true,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const PasienFormPage()),
          ).then((_) {
            // Refresh list after returning from form
            if (context.mounted) {
              context.read<PasienBloc>().add(const RefreshPasienListEvent());
            }
          });
        },
        backgroundColor: AppColors.primary,
        child: const Icon(Icons.add),
      ),
      body: body,
    );
  }


  Widget _buildStatsBar() {
    return BlocBuilder<PasienBloc, PasienState>(
      builder: (context, state) {
        int total = 0;
        int laki = 0;
        int perempuan = 0;

        if (state is PasienListLoaded) {
          total = state.total;
          laki = state.pasienList.where((e) => e.jenisKelamin == 'L').length;
          perempuan = state.pasienList.where((e) => e.jenisKelamin == 'P').length;
        }

        if (total == 0) return const SizedBox.shrink();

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
                 _buildCompactStat('Total Pasien', total.toString()),
                 if (laki > 0) ...[
                   const SizedBox(width: 16),
                   _buildCompactStat('Laki-laki', laki.toString()),
                 ],
                 if (perempuan > 0) ...[
                   const SizedBox(width: 16),
                   _buildCompactStat('Perempuan', perempuan.toString()),
                 ],
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildCompactStat(String label, String value) {
    return Row(
      children: [
        Text(
          '$label: ',
          style: const TextStyle(fontSize: 12, color: AppColors.mutedForeground, fontWeight: FontWeight.w500),
        ),
        Text(
          value,
          style: const TextStyle(fontSize: 12, color: AppColors.foreground, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  Widget _buildFilterBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: const BoxDecoration(
        color: AppColors.card,
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          // Gender Filter
          Expanded(
            child: _buildFilterDropdown(
              value: _selectedGender,
              hint: 'Jenis Kelamin',
              items: const [
                DropdownMenuItem(value: null, child: Text('Semua')),
                DropdownMenuItem(value: 'L', child: Row(
                  children: [
                    Text('♂ ', style: TextStyle(color: Colors.blue)),
                    Text('Laki-laki'),
                  ],
                )),
                DropdownMenuItem(value: 'P', child: Row(
                  children: [
                    Text('♀ ', style: TextStyle(color: Colors.pink)),
                    Text('Perempuan'),
                  ],
                )),
              ],
              onChanged: (value) {
                setState(() {
                  _selectedGender = value;
                });
                _applyFilters();
              },
            ),
          ),
          const SizedBox(width: 12),
          // Period Filter
          Expanded(
            child: _buildFilterDropdown(
              value: _selectedPeriod,
              hint: 'Periode',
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
                setState(() {
                  _selectedPeriod = value;
                });
                _applyFilters();
              },
            ),
          ),
          // Clear filters button
          if (_selectedGender != null || _selectedPeriod != null) ...[
            const SizedBox(width: 8),
            IconButton(
              onPressed: () {
                setState(() {
                  _selectedGender = null;
                  _selectedPeriod = null;
                });
                _applyFilters();
              },
              icon: const Icon(Icons.filter_alt_off_rounded, size: 20),
              tooltip: 'Reset Filter',
              style: IconButton.styleFrom(
                foregroundColor: AppColors.mutedForeground,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildFilterDropdown({
    required String? value,
    required String hint,
    required List<DropdownMenuItem<String?>> items,
    required void Function(String?) onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String?>(
          value: value,
          hint: Text(hint, style: const TextStyle(fontSize: 13, color: AppColors.mutedForeground)),
          isExpanded: true,
          icon: const Icon(Icons.arrow_drop_down, size: 20),
          style: const TextStyle(fontSize: 13, color: AppColors.foreground),
          items: items,
          onChanged: onChanged,
        ),
      ),
    );
  }

  void _applyFilters() {
    context.read<PasienBloc>().add(LoadPasienListEvent(
      gender: _selectedGender,
      period: _selectedPeriod,
    ));
  }

  Widget _buildLoading() {
    return ListView.builder(
      padding: AppSpacing.pagePadding,
      itemCount: 6,
      itemBuilder: (context, index) => const Padding(
        padding: EdgeInsets.only(bottom: 12),
        child: AppSkeleton(height: 100),
      ),
    );
  }

  Widget _buildError(String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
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
              'Gagal Memuat Data',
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
            AppButton(
              onPressed: () {
                context.read<PasienBloc>().add(const LoadPasienListEvent());
              },
              icon: Icons.refresh_rounded,
              child: const Text('Coba Lagi'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmpty() {
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.person_off_rounded,
                  size: 64,
                  color: AppColors.mutedForeground.withValues(alpha: 0.3),
                ),
                const SizedBox(height: 16),
                Text(
                  'Belum Ada Detail',
                  style: AppTypography.h3.copyWith(color: AppColors.foreground),
                ),
                const SizedBox(height: 8),
                Text(
                  'Data pasien tidak ditemukan.',
                  style: AppTypography.body.copyWith(
                    color: AppColors.mutedForeground,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildList(PasienListLoaded state) {
    return ListView.builder(
      controller: _scrollController,
      padding: AppSpacing.pagePadding,
      itemCount: state.isLoadingMore
          ? state.pasienList.length + 1
          : state.pasienList.length,
      itemBuilder: (context, index) {
        if (index >= state.pasienList.length) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Center(child: CircularProgressIndicator()),
          );
        }

        final pasien = state.pasienList[index];
        return _PasienListItem(
          pasien: pasien,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => PasienDetailPage(pasienId: pasien.id),
              ),
            );
          },
        );
      },
    );
  }
}

class _PasienListItem extends StatelessWidget {
  const _PasienListItem({required this.pasien, required this.onTap});

  final Pasien pasien;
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
          child: Row(
            children: [
              // Avatar with Initials
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Text(
                  _getInitials(pasien.nama),
                  style: AppTypography.h4.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 16),

              // Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            pasien.nama,
                            style: AppTypography.h4.copyWith(
                              fontWeight: FontWeight.w600,
                              color: AppColors.foreground,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (pasien.jenisKelamin != null)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: pasien.jenisKelamin == 'L'
                                  ? Colors.blue.withValues(alpha: 0.1)
                                  : Colors.pink.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              pasien.jenisKelamin!,
                              style: AppTypography.caption.copyWith(
                                color: pasien.jenisKelamin == 'L'
                                    ? Colors.blue
                                    : Colors.pink,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'MRN: ${pasien.mrn}',
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.mutedForeground,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    if (pasien.alamat != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        pasien.alamat!,
                        style: AppTypography.caption.copyWith(
                          color: AppColors.mutedForeground,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                Icons.chevron_right_rounded,
                color: AppColors.mutedForeground,
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _getInitials(String name) {
    if (name.isEmpty) return '?';
    final parts = name.split(' ');
    if (parts.length > 1) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return name[0].toUpperCase();
  }
}
