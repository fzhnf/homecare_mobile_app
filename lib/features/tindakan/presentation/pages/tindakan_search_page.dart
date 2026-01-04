import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/app_decorations.dart';
import '../../../../core/widgets/app_input.dart';
import '../../../../core/widgets/app_skeleton.dart';
import '../../../../core/widgets/app_button.dart';
import '../../domain/repositories/tindakan_repository.dart';
import '../../domain/entities/tindakan.dart';
import '../bloc/tindakan_bloc.dart';
import '../bloc/tindakan_event_state.dart';

/// Page for searching and selecting Tindakan (procedures) to add to a registration.
class TindakanSearchPage extends StatelessWidget {
  const TindakanSearchPage({
    super.key,
    required this.registrasiId,
    this.existingTindakanIds = const [],
    required this.petugasNama,
  });

  final int registrasiId;
  final List<int> existingTindakanIds;
  final String petugasNama;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => TindakanBloc(repository: context.read<TindakanRepository>()),
      child: _TindakanSearchView(
        registrasiId: registrasiId,
        existingTindakanIds: existingTindakanIds,
        petugasNama: petugasNama,
      ),
    );
  }
}

class _TindakanSearchView extends StatefulWidget {
  const _TindakanSearchView({
    required this.registrasiId,
    required this.existingTindakanIds,
    required this.petugasNama,
  });

  final int registrasiId;
  final List<int> existingTindakanIds;
  final String petugasNama;

  @override
  State<_TindakanSearchView> createState() => _TindakanSearchViewState();
}

class _TindakanSearchViewState extends State<_TindakanSearchView> {
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _petugasController = TextEditingController();
  final TextEditingController _keteranganController = TextEditingController();
  final TextEditingController _jumlahController = TextEditingController(
    text: '1',
  );
  final TextEditingController _diskonController = TextEditingController(
    text: '0',
  );

  Tindakan? _selectedTindakan;
  bool _isFree = false;

  @override
  void initState() {
    super.initState();
    _petugasController.text = widget.petugasNama;
  }

  @override
  void dispose() {
    _searchController.dispose();
    _petugasController.dispose();
    _keteranganController.dispose();
    _jumlahController.dispose();
    _diskonController.dispose();
    super.dispose();
  }

  void _search(String query) {
    context.read<TindakanBloc>().add(SearchTindakanEvent(query: query));
  }

  void _addTindakan() {
    if (_selectedTindakan == null) return;

    final jumlah = int.tryParse(_jumlahController.text) ?? 1;
    final diskon = double.tryParse(_diskonController.text) ?? 0.0;

    context.read<TindakanBloc>().add(
      AddTindakanToRegistrasiEvent(
        registrasiId: widget.registrasiId,
        tindakanId: _selectedTindakan!.id,
        harga: _selectedTindakan!.tarif,
        jumlah: jumlah,
        diskon: diskon,
        petugasNama: _petugasController.text,
        keterangan: _keteranganController.text.isNotEmpty
            ? _keteranganController.text
            : null,
        isFree: _isFree,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<TindakanBloc, TindakanState>(
      listener: (context, state) {
        if (state is TindakanSuccess) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: AppColors.statusSuccess,
            ),
          );
          Navigator.pop(context, true); // Return true to refresh
        } else if (state is TindakanError) {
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
          title: const Text('Tambah Tindakan'),
          backgroundColor: AppColors.card,
          foregroundColor: AppColors.foreground,
          elevation: 0,
        ),
        body: Column(
          children: [
            // Search Input
            if (_selectedTindakan == null)
              Container(
                padding: AppSpacing.pagePadding,
                decoration: BoxDecoration(
                  color: AppColors.card,
                  border: Border(bottom: BorderSide(color: AppColors.border)),
                ),
                child: SearchInput(
                  controller: _searchController,
                  hint: 'Cari kode atau nama tindakan...',
                  onChanged: _search,
                  autofocus: true,
                ),
              ),

            // Search Results or Selected Tindakan Form
            Expanded(
              child: _selectedTindakan != null
                  ? _buildSelectedTindakanForm()
                  : _buildSearchResults(),
            ),
          ],
        ),
        bottomNavigationBar: _selectedTindakan != null
            ? Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.card,
                  border: Border(top: BorderSide(color: AppColors.border)),
                ),
                child: SafeArea(
                  child: BlocBuilder<TindakanBloc, TindakanState>(
                    builder: (context, state) {
                      return AppButton(
                        onPressed: _addTindakan,
                        isLoading: state is TindakanProcessing,
                        fullWidth: true,
                        child: const Text('Simpan Tindakan'),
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
    return BlocBuilder<TindakanBloc, TindakanState>(
      builder: (context, state) {
        if (state is TindakanLoading) {
          return ListView.builder(
            padding: AppSpacing.pagePadding,
            itemCount: 5,
            itemBuilder: (_, _) => const Padding(
              padding: EdgeInsets.only(bottom: 8),
              child: AppSkeleton(height: 60),
            ),
          );
        }

        if (state is TindakanSearchLoaded) {
          if (state.results.isEmpty) {
            return _buildEmptySearch(state.query);
          }

          return ListView.builder(
            padding: AppSpacing.pagePadding,
            itemCount: state.results.length,
            itemBuilder: (context, index) {
              final tindakan = state.results[index];
              final isAlreadyAdded = widget.existingTindakanIds.contains(
                tindakan.id,
              );

              return _TindakanListItem(
                tindakan: tindakan,
                isAlreadyAdded: isAlreadyAdded,
                onTap: () => setState(() => _selectedTindakan = tindakan),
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
                  Icons.content_cut_rounded,
                  size: 64,
                  color: AppColors.mutedForeground.withValues(alpha: 0.3),
                ),
                const SizedBox(height: 16),
                Text(
                  'Cari Tindakan',
                  style: AppTypography.h3.copyWith(color: AppColors.foreground),
                ),
                const SizedBox(height: 8),
                Text(
                  'Masukkan kode atau nama tindakan untuk menambahkan layanan.',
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
              'Tidak ada tindakan yang cocok dengan "$query".',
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

  Widget _buildSelectedTindakanForm() {
    return SingleChildScrollView(
      padding: AppSpacing.pagePadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Selected Tindakan Card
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
                        _selectedTindakan!.kode,
                        style: AppTypography.h4.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _selectedTindakan!.deskripsi,
                        style: AppTypography.body.copyWith(
                          color: AppColors.foreground,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _selectedTindakan!.formattedTarif,
                        style: AppTypography.h4.copyWith(
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => setState(() => _selectedTindakan = null),
                  icon: const Icon(Icons.close_rounded),
                  color: AppColors.mutedForeground,
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Options Header
          Text(
            'Detail Layanan',
            style: AppTypography.h4.copyWith(color: AppColors.foreground),
          ),
          const SizedBox(height: 16),

          // Form Fields
          AppInput(
            controller: _petugasController,
            label: 'Petugas Pelaksana',
            hint: 'Nama petugas (e.g. Dokter/Perawat)',
          ),
          const SizedBox(height: 16),

          Row(
            children: [
              Expanded(
                child: AppInput(
                  controller: _jumlahController,
                  label: 'Jumlah',
                  keyboardType: TextInputType.number,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: AppInput(
                  controller: _diskonController,
                  label: 'Diskon (Rp)',
                  keyboardType: TextInputType.number,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          AppInput(
            controller: _keteranganController,
            label: 'Keterangan Tambahan', // Optional
            hint: 'Catatan tambahan jika ada',
          ),
          const SizedBox(height: 24),

          // Is Free Switch
          SwitchListTile(
            value: _isFree,
            onChanged: (value) => setState(() => _isFree = value),
            title: const Text('Gratis (Free)'),
            subtitle: const Text('Tandai layanan ini sebagai gratis (Rp 0)'),
            activeThumbColor: AppColors.primary,
            contentPadding: EdgeInsets.zero,
          ),
        ],
      ),
    );
  }
}

class _TindakanListItem extends StatelessWidget {
  const _TindakanListItem({
    required this.tindakan,
    required this.isAlreadyAdded,
    this.onTap,
  });

  final Tindakan tindakan;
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
                  tindakan.kode,
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tindakan.deskripsi,
                      style: AppTypography.body.copyWith(
                        color: AppColors.foreground,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      tindakan.formattedTarif,
                      style: AppTypography.caption.copyWith(
                        color: AppColors.mutedForeground,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              if (isAlreadyAdded)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: AppColors.mutedForeground.withValues(alpha: 0.3),
                    ),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    'Added',
                    style: TextStyle(
                      fontSize: 10,
                      color: AppColors.mutedForeground,
                    ),
                  ),
                )
              else
                Icon(
                  Icons.add_circle_outline_rounded,
                  color: AppColors.primary,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
