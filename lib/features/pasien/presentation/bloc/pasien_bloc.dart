import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/repositories/pasien_repository.dart';
import 'pasien_event_state.dart';

/// Pasien BLoC.
class PasienBloc extends Bloc<PasienEvent, PasienState> {
  PasienBloc({required this.repository}) : super(const PasienInitial()) {
    on<LoadPasienListEvent>(_onLoadList);
    on<RefreshPasienListEvent>(_onRefreshList);
    on<LoadMorePasienEvent>(_onLoadMore);
    on<SearchPasienEvent>(_onSearch);
    on<LoadPasienDetailEvent>(_onLoadDetail);
    on<CreatePasienEvent>(_onCreate);
    on<UpdatePasienEvent>(_onUpdate);
    on<DeletePasienEvent>(_onDelete);
  }

  final PasienRepository repository;
  String? _currentSearch;
  String? _currentGender;
  String? _currentPeriod;

  Future<void> _onLoadList(
    LoadPasienListEvent event,
    Emitter<PasienState> emit,
  ) async {
    emit(const PasienLoading());
    _currentSearch = event.search;
    _currentGender = event.gender;
    _currentPeriod = event.period;
    await _fetchList(emit, page: event.page);
  }

  Future<void> _onRefreshList(
    RefreshPasienListEvent event,
    Emitter<PasienState> emit,
  ) async {
    await _fetchList(emit, page: 1);
  }

  Future<void> _onLoadMore(
    LoadMorePasienEvent event,
    Emitter<PasienState> emit,
  ) async {
    final currentState = state;
    if (currentState is! PasienListLoaded ||
        !currentState.hasMore ||
        currentState.isLoadingMore) {
      return;
    }

    emit(currentState.copyWith(isLoadingMore: true));
    await _fetchList(emit, page: currentState.currentPage + 1, append: true);
  }

  Future<void> _onSearch(
    SearchPasienEvent event,
    Emitter<PasienState> emit,
  ) async {
    _currentSearch = event.query.isEmpty ? null : event.query;
    emit(const PasienLoading());
    await _fetchList(emit, page: 1);
  }

  Future<void> _fetchList(
    Emitter<PasienState> emit, {
    required int page,
    bool append = false,
  }) async {
    final result = await repository.getPasienList(
      page: page,
      search: _currentSearch,
      gender: _currentGender,
      period: _currentPeriod,
    ).run();

    result.fold(
      (failure) {
        emit(PasienError(message: failure.message ?? 'Gagal memuat pasien'));
      },
      (data) {
        if (append && state is PasienListLoaded) {
          final currentState = state as PasienListLoaded;
          emit(
            PasienListLoaded(
              pasienList: [...currentState.pasienList, ...data.pasienList],
              currentPage: data.currentPage,
              lastPage: data.lastPage,
              total: data.total,
              search: _currentSearch,
              gender: _currentGender,
              period: _currentPeriod,
            ),
          );
        } else {
          emit(
            PasienListLoaded(
              pasienList: data.pasienList,
              currentPage: data.currentPage,
              lastPage: data.lastPage,
              total: data.total,
              search: _currentSearch,
              gender: _currentGender,
              period: _currentPeriod,
            ),
          );
        }
      },
    );
  }

  Future<void> _onLoadDetail(
    LoadPasienDetailEvent event,
    Emitter<PasienState> emit,
  ) async {
    emit(const PasienLoading());
    final result = await repository.getPasienDetail(event.id).run();

    result.fold(
      (failure) {
        emit(PasienError(message: failure.message ?? 'Gagal memuat detail pasien'));
      },
      (pasien) {
        emit(PasienDetailLoaded(pasien: pasien));
      },
    );
  }

  Future<void> _onCreate(
    CreatePasienEvent event,
    Emitter<PasienState> emit,
  ) async {
    emit(const PasienProcessing());
    final result = await repository.createPasien(event.pasien).run();

    result.fold(
      (failure) {
        emit(PasienError(message: failure.message ?? 'Gagal membuat pasien'));
      },
      (_) {
        emit(const PasienSuccess(message: 'Pasien berhasil ditambahkan'));
      },
    );
  }

  Future<void> _onUpdate(
    UpdatePasienEvent event,
    Emitter<PasienState> emit,
  ) async {
    emit(const PasienProcessing());
    final result = await repository.updatePasien(event.id, event.pasien).run();

    result.fold(
      (failure) {
        emit(PasienError(message: failure.message ?? 'Gagal memperbarui pasien'));
      },
      (_) {
        emit(const PasienSuccess(message: 'Data pasien berhasil diperbarui'));
      },
    );
  }

  Future<void> _onDelete(
    DeletePasienEvent event,
    Emitter<PasienState> emit,
  ) async {
    emit(const PasienProcessing());
    final result = await repository.deletePasien(event.id).run();

    result.fold(
      (failure) {
        emit(PasienError(message: failure.message ?? 'Gagal menghapus pasien'));
      },
      (_) {
        emit(const PasienSuccess(message: 'Pasien berhasil dihapus'));
      },
    );
  }
}
