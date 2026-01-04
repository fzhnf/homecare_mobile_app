import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/app_decorations.dart';
import '../../../../core/widgets/app_input.dart';
import '../../../../core/widgets/app_skeleton.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_badge.dart';
import '../../domain/repositories/icd_repository.dart';
import '../../domain/entities/icd.dart';
import '../bloc/icd_bloc.dart';
import '../bloc/icd_event_state.dart';

/// Page for searching and selecting ICD codes to add to a registration.
class IcdSearchPage extends StatelessWidget {
  const IcdSearchPage({
    super.key,
    required this.registrasiId,
    this.existingIcdIds = const [],
  });

  final int registrasiId;
  final List<int> existingIcdIds;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => IcdBloc(repository: context.read<IcdRepository>()),
      child: _IcdSearchView(
        registrasiId: registrasiId,
        existingIcdIds: existingIcdIds,
      ),
    );
  }
}

class _IcdSearchView extends StatefulWidget {
  const _IcdSearchView({
    required this.registrasiId,
    required this.existingIcdIds,
  });

  final int registrasiId;
  final List<int> existingIcdIds;

  @override
  State<_IcdSearchView> createState() => _IcdSearchViewState();
}

class _IcdSearchViewState extends State<_IcdSearchView> {
  final TextEditingController _searchController = TextEditingController();
  Icd? _selectedIcd;
  bool _isPrimary = false;
  String _kasus = 'Baru';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _search(String query) {
    context.read<IcdBloc>().add(SearchIcdEvent(query: query));
  }

  void _addIcd() {
    if (_selectedIcd == null) return;

    context.read<IcdBloc>().add(
      AddIcdToRegistrasiEvent(
        registrasiId: widget.registrasiId,
        icdId: _selectedIcd!.id,
        isPrimary: _isPrimary,
        kasus: _kasus,
      ),
    );
  }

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
          Navigator.pop(context, true); // Return true to refresh
        } else if (state is IcdError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: AppColors.destructive,
            ),
          );
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: const Text('Tambah Diagnosis (ICD)'),
          backgroundColor: AppColors.card,
          foregroundColor: AppColors.foreground,
          elevation: 0,
        ),
        body: Column(
          children: [
            // Search Input
            Container(
              padding: AppSpacing.pagePadding,
              decoration: BoxDecoration(
                color: AppColors.card,
                border: Border(bottom: BorderSide(color: AppColors.border)),
              ),
              child: SearchInput(
                controller: _searchController,
                hint: 'Cari kode atau nama ICD...',
                onChanged: _search,
                autofocus: true,
              ),
            ),

            // Search Results or Selected ICD
            Expanded(
              child: _selectedIcd != null
                  ? _buildSelectedIcdForm()
                  : _buildSearchResults(),
            ),
          ],
        ),
        bottomNavigationBar: _selectedIcd != null
            ? Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.card,
                  border: Border(top: BorderSide(color: AppColors.border)),
                ),
                child: SafeArea(
                  child: BlocBuilder<IcdBloc, IcdState>(
                    builder: (context, state) {
                      return AppButton(
                        onPressed: _addIcd,
                        isLoading: state is IcdProcessing,
                        fullWidth: true,
                        child: const Text('Tambah Diagnosis'),
                      );
                    },
                  ),
                ),
              )
            : null,
      ),
    );
  }

  Widget _buildSearchResults() {
    return BlocBuilder<IcdBloc, IcdState>(
      builder: (context, state) {
        if (state is IcdLoading) {
          return ListView.builder(
            padding: AppSpacing.pagePadding,
            itemCount: 5,
            itemBuilder: (_, _) => const Padding(
              padding: EdgeInsets.only(bottom: 8),
              child: AppSkeleton(height: 60),
            ),
          );
        }

        if (state is IcdSearchLoaded) {
          if (state.results.isEmpty) {
            return _buildEmptySearch(state.query);
          }

          return ListView.builder(
            padding: AppSpacing.pagePadding,
            itemCount: state.results.length,
            itemBuilder: (context, index) {
              final icd = state.results[index];
              final isAlreadyAdded = widget.existingIcdIds.contains(icd.id);

              return _IcdListItem(
                icd: icd,
                isAlreadyAdded: isAlreadyAdded,
                onTap: isAlreadyAdded
                    ? null
                    : () => setState(() => _selectedIcd = icd),
              );
            },
          );
        }

        // Initial state - show hint
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.search_rounded,
                  size: 64,
                  color: AppColors.mutedForeground.withValues(alpha: 0.3),
                ),
                const SizedBox(height: 16),
                Text(
                  'Cari Kode ICD',
                  style: AppTypography.h3.copyWith(color: AppColors.foreground),
                ),
                const SizedBox(height: 8),
                Text(
                  'Masukkan kode atau nama penyakit untuk mencari diagnosis.',
                  style: AppTypography.body.copyWith(
                    color: AppColors.mutedForeground,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildEmptySearch(String query) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.search_off_rounded,
              size: 64,
              color: AppColors.mutedForeground.withValues(alpha: 0.3),
            ),
            const SizedBox(height: 16),
            Text(
              'Tidak Ditemukan',
              style: AppTypography.h3.copyWith(color: AppColors.foreground),
            ),
            const SizedBox(height: 8),
            Text(
              'Tidak ada ICD yang cocok dengan "$query".',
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

  Widget _buildSelectedIcdForm() {
    return SingleChildScrollView(
      padding: AppSpacing.pagePadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Selected ICD Card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.1),
              borderRadius: AppRadius.borderRadiusLg,
              border: Border.all(
                color: AppColors.primary.withValues(alpha: 0.3),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _selectedIcd!.kode,
                        style: AppTypography.h4.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _selectedIcd!.nama,
                        style: AppTypography.body.copyWith(
                          color: AppColors.foreground,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => setState(() => _selectedIcd = null),
                  icon: const Icon(Icons.close_rounded),
                  color: AppColors.mutedForeground,
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Options
          Text(
            'Opsi Diagnosis',
            style: AppTypography.h4.copyWith(color: AppColors.foreground),
          ),
          const SizedBox(height: 16),

          // Is Primary
          SwitchListTile(
            value: _isPrimary,
            onChanged: (value) => setState(() => _isPrimary = value),
            title: const Text('Diagnosis Utama'),
            subtitle: const Text('Tandai sebagai diagnosis primer'),
            activeThumbColor: AppColors.primary,
            contentPadding: EdgeInsets.zero,
          ),

          const SizedBox(height: 16),

          // Kasus Type
          Text(
            'Jenis Kasus',
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.foreground,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              _buildKasusChip('Baru'),
              const SizedBox(width: 8),
              _buildKasusChip('Lama'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildKasusChip(String label) {
    final isSelected = _kasus == label;
    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (_) => setState(() => _kasus = label),
      selectedColor: AppColors.primary.withValues(alpha: 0.15),
      checkmarkColor: AppColors.primary,
      labelStyle: AppTypography.bodySmall.copyWith(
        color: isSelected ? AppColors.primary : AppColors.foreground,
        fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
      ),
      side: BorderSide(
        color: isSelected ? AppColors.primary : AppColors.border,
      ),
    );
  }
}

class _IcdListItem extends StatelessWidget {
  const _IcdListItem({
    required this.icd,
    required this.isAlreadyAdded,
    this.onTap,
  });

  final Icd icd;
  final bool isAlreadyAdded;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      shape: RoundedRectangleBorder(borderRadius: AppRadius.borderRadiusMd),
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.borderRadiusMd,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  borderRadius: AppRadius.borderRadiusSm,
                ),
                child: Text(
                  icd.kode,
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  icd.nama,
                  style: AppTypography.body.copyWith(
                    color: isAlreadyAdded
                        ? AppColors.mutedForeground
                        : AppColors.foreground,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (isAlreadyAdded)
                const AppBadge(
                  label: 'Sudah Ditambahkan',
                  variant: BadgeVariant.outline,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
