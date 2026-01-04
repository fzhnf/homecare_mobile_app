import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import '../../features/registrasi/presentation/pages/registrasi_list_page.dart';
import '../../features/registrasi/presentation/bloc/registrasi_list_bloc.dart';
import '../../features/registrasi/presentation/bloc/registrasi_list_event_state.dart';
import '../../features/registrasi/domain/repositories/registrasi_repository.dart';
import '../../features/tagihan/presentation/pages/tagihan_list_page.dart';
import '../../features/tagihan/presentation/bloc/tagihan_list_bloc.dart';
import '../../features/tagihan/presentation/bloc/tagihan_list_event_state.dart';
import '../../features/tagihan/domain/repositories/tagihan_repository.dart';
import '../../features/pasien/presentation/pages/pasien_list_page.dart';
import '../../features/pasien/presentation/bloc/pasien_bloc.dart';
import '../../features/pasien/presentation/bloc/pasien_event_state.dart';
import '../../features/pasien/domain/repositories/pasien_repository.dart';

/// Data tab page containing Registrasi, Tagihan, and Pasien sub-tabs.
/// This matches the web's "Data" submenu structure.
class DataTabPage extends StatefulWidget {
  const DataTabPage({super.key, this.initialTab = 0});

  final int initialTab;

  @override
  State<DataTabPage> createState() => _DataTabPageState();
}

class _DataTabPageState extends State<DataTabPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _searchController = TextEditingController();
  final _searchFocusNode = FocusNode();
  bool _isSearching = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: 3,
      vsync: this,
      initialIndex: widget.initialTab,
    );
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) {
        // Optionally clear search when tab changes, or re-trigger search for new tab
        if (_isSearching && _searchController.text.isNotEmpty) {
          _triggerSearch(_searchController.text);
        }
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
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
        _triggerSearch('');
      }
    });
  }

  void _triggerSearch(String query) {
    if (_tabController.index == 0) {
      context.read<RegistrasiListBloc>().add(SearchRegistrasiEvent(query: query));
    } else if (_tabController.index == 1) {
      context.read<TagihanListBloc>().add(SearchTagihanEvent(query: query));
    } else if (_tabController.index == 2) {
      context.read<PasienBloc>().add(SearchPasienEvent(query: query));
    }
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) => RegistrasiListBloc(
            repository: context.read<RegistrasiRepository>(),
          )..add(const LoadRegistrasiListEvent()),
        ),
        BlocProvider(
          create: (context) => TagihanListBloc(
            repository: context.read<TagihanRepository>(),
          )..add(const LoadTagihanListEvent()),
        ),
        BlocProvider(
          create: (context) => PasienBloc(
            repository: context.read<PasienRepository>(),
          )..add(const LoadPasienListEvent()),
        ),
      ],
      child: Builder(builder: (context) {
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
                      hintText: _getSearchHint(),
                      hintStyle: AppTypography.body.copyWith(
                        color: AppColors.mutedForeground,
                      ),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.zero,
                    ),
                    onChanged: _triggerSearch,
                  )
                : Text(
                    'Data',
                    style: AppTypography.h3.copyWith(color: AppColors.foreground),
                  ),
            elevation: 0,
            automaticallyImplyLeading: false,
            actions: [
              IconButton(
                icon: Icon(
                  _isSearching ? Icons.close : Icons.search,
                  color: AppColors.foreground,
                ),
                onPressed: _toggleSearch,
              ),
            ],
            bottom: TabBar(
              controller: _tabController,
              labelColor: AppColors.primary,
              unselectedLabelColor: AppColors.mutedForeground,
              indicatorColor: AppColors.primary,
              indicatorWeight: 3,
              labelStyle: AppTypography.body.copyWith(fontWeight: FontWeight.w600),
              unselectedLabelStyle: AppTypography.body,
              tabs: const [
                Tab(
                  icon: Icon(Icons.assignment_outlined, size: 20),
                  text: 'Kunjungan',
                  iconMargin: EdgeInsets.only(bottom: 4),
                ),
                Tab(
                  icon: Icon(Icons.receipt_long_outlined, size: 20),
                  text: 'Tagihan',
                  iconMargin: EdgeInsets.only(bottom: 4),
                ),
                Tab(
                  icon: Icon(Icons.people_outline_rounded, size: 20),
                  text: 'Pasien',
                  iconMargin: EdgeInsets.only(bottom: 4),
                ),
              ],
            ),
          ),
          body: TabBarView(
            controller: _tabController,
            children: const [
              RegistrasiListContent(),
              TagihanListContent(),
              PasienListContent(),
            ],
          ),
        );
      }),
    );
  }

  String _getSearchHint() {
    switch (_tabController.index) {
      case 0:
        return 'Cari No. Kunjungan, Nama...';
      case 1:
        return 'Cari No. Invoice, Nama...';
      case 2:
        return 'Cari Nama, MRN, NIK...';
      default:
        return 'Cari...';
    }
  }
}
