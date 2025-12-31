import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/app_decorations.dart';
import '../../../../core/widgets/app_input.dart';
import '../../../../core/widgets/app_skeleton.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/network/api_client.dart';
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
          PasienBloc(apiClient: context.read<ApiClient>())
            ..add(const LoadPasienListEvent()),
      child: const _PasienListView(),
    );
  }
}

class _PasienListView extends StatefulWidget {
  const _PasienListView();

  @override
  State<_PasienListView> createState() => _PasienListViewState();
}

class _PasienListViewState extends State<_PasienListView> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();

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
    if (_isBottom) {
      context.read<PasienBloc>().add(const LoadMorePasienEvent());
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
      body: Column(
        children: [
          // Header with Search
          Container(
            padding: AppSpacing.pagePadding,
            decoration: BoxDecoration(
              color: AppColors.card,
              border: Border(bottom: BorderSide(color: AppColors.border)),
            ),
            child: Column(
              children: [
                SearchInput(
                  controller: _searchController,
                  hint: 'Cari Nama, MRN, atau NIK...',
                  onChanged: (value) {
                    context.read<PasienBloc>().add(
                      SearchPasienEvent(query: value),
                    );
                  },
                ),
              ],
            ),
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
