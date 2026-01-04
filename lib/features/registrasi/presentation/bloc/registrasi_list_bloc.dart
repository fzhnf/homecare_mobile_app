import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/registrasi.dart';
import '../../domain/repositories/registrasi_repository.dart';
import 'registrasi_list_event_state.dart';

/// Registrasi list BLoC.
class RegistrasiListBloc extends Bloc<RegistrasiEvent, RegistrasiState> {
  RegistrasiListBloc({required this.repository})
    : super(const RegistrasiInitial()) {
    on<LoadRegistrasiListEvent>(_onLoad);
    on<RefreshRegistrasiListEvent>(_onRefresh);
    on<LoadMoreRegistrasiEvent>(_onLoadMore);
    on<FilterByStatusEvent>(_onFilterByStatus);
    on<FilterByPeriodEvent>(_onFilterByPeriod);
    on<SearchRegistrasiEvent>(_onSearch);
  }

  final RegistrasiRepository repository;
  String? _currentSearch;
  RegistrasiStatus? _currentStatus;
  String? _currentPeriod; // 'today', '7days', '30days', 'this_month', 'last_month', 'this_year'

  Future<void> _onLoad(
    LoadRegistrasiListEvent event,
    Emitter<RegistrasiState> emit,
  ) async {
    emit(const RegistrasiLoading());
    _currentSearch = event.search;
    _currentStatus = event.status;
    await _fetchList(emit, page: event.page);
  }

  Future<void> _onRefresh(
    RefreshRegistrasiListEvent event,
    Emitter<RegistrasiState> emit,
  ) async {
    await _fetchList(emit, page: 1);
  }

  Future<void> _onLoadMore(
    LoadMoreRegistrasiEvent event,
    Emitter<RegistrasiState> emit,
  ) async {
    final currentState = state;
    if (currentState is! RegistrasiLoaded ||
        !currentState.hasMore ||
        currentState.isLoadingMore) {
      return;
    }

    emit(currentState.copyWith(isLoadingMore: true));
    await _fetchList(emit, page: currentState.currentPage + 1, append: true);
  }

  Future<void> _onFilterByStatus(
    FilterByStatusEvent event,
    Emitter<RegistrasiState> emit,
  ) async {
    _currentStatus = event.status;
    emit(const RegistrasiLoading());
    await _fetchList(emit, page: 1);
  }

  Future<void> _onFilterByPeriod(
    FilterByPeriodEvent event,
    Emitter<RegistrasiState> emit,
  ) async {
    _currentPeriod = event.period;
    emit(const RegistrasiLoading());
    await _fetchList(emit, page: 1);
  }

  Future<void> _onSearch(
    SearchRegistrasiEvent event,
    Emitter<RegistrasiState> emit,
  ) async {
    _currentSearch = event.query.isEmpty ? null : event.query;
    emit(const RegistrasiLoading());
    await _fetchList(emit, page: 1);
  }

  Future<void> _fetchList(
    Emitter<RegistrasiState> emit, {
    required int page,
    bool append = false,
  }) async {
    final result = await repository.getRegistrasiList(
      page: page,
      search: _currentSearch,
      status: _currentStatus,
      period: _currentPeriod,
    ).run();

    result.fold(
      (failure) {
        emit(RegistrasiError(message: failure.message ?? 'Terjadi kesalahan'));
      },
      (data) {
        if (append && state is RegistrasiLoaded) {
          final currentState = state as RegistrasiLoaded;
          emit(
            RegistrasiLoaded(
              registrasiList: [...currentState.registrasiList, ...data.items],
              currentPage: data.currentPage,
              lastPage: data.lastPage,
              total: data.total,
              search: _currentSearch,
              statusFilter: _currentStatus,
              periodFilter: _currentPeriod,
            ),
          );
        } else {
          emit(
            RegistrasiLoaded(
              registrasiList: data.items,
              currentPage: data.currentPage,
              lastPage: data.lastPage,
              total: data.total,
              search: _currentSearch,
              statusFilter: _currentStatus,
              periodFilter: _currentPeriod,
            ),
          );
        }
      },
    );
  }
}
