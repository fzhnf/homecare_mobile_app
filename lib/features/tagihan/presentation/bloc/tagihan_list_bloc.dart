import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/tagihan.dart';
import '../../domain/repositories/tagihan_repository.dart';
import 'tagihan_list_event_state.dart';

/// Tagihan list BLoC.
class TagihanListBloc extends Bloc<TagihanEvent, TagihanState> {
  TagihanListBloc({required this.repository}) : super(const TagihanInitial()) {
    on<LoadTagihanListEvent>(_onLoad);
    on<RefreshTagihanListEvent>(_onRefresh);
    on<LoadMoreTagihanEvent>(_onLoadMore);
    on<FilterTagihanByStatusEvent>(_onFilterByStatus);
    on<SearchTagihanEvent>(_onSearch);
  }

  final TagihanRepository repository;
  String? _currentSearch;
  StatusPembayaran? _currentStatus;

  Future<void> _onLoad(
    LoadTagihanListEvent event,
    Emitter<TagihanState> emit,
  ) async {
    emit(const TagihanLoading());
    _currentSearch = event.search;
    _currentStatus = event.status;
    await _fetchList(emit, page: event.page);
  }

  Future<void> _onRefresh(
    RefreshTagihanListEvent event,
    Emitter<TagihanState> emit,
  ) async {
    await _fetchList(emit, page: 1);
  }

  Future<void> _onLoadMore(
    LoadMoreTagihanEvent event,
    Emitter<TagihanState> emit,
  ) async {
    final currentState = state;
    if (currentState is! TagihanLoaded ||
        !currentState.hasMore ||
        currentState.isLoadingMore) {
      return;
    }

    emit(currentState.copyWith(isLoadingMore: true));
    await _fetchList(emit, page: currentState.currentPage + 1, append: true);
  }

  Future<void> _onFilterByStatus(
    FilterTagihanByStatusEvent event,
    Emitter<TagihanState> emit,
  ) async {
    _currentStatus = event.status;
    emit(const TagihanLoading());
    await _fetchList(emit, page: 1);
  }

  Future<void> _onSearch(
    SearchTagihanEvent event,
    Emitter<TagihanState> emit,
  ) async {
    _currentSearch = event.query.isEmpty ? null : event.query;
    emit(const TagihanLoading());
    await _fetchList(emit, page: 1);
  }

  Future<void> _fetchList(
    Emitter<TagihanState> emit, {
    required int page,
    bool append = false,
  }) async {
    final result = await repository.getTagihanList(
      page: page,
      search: _currentSearch,
      status: _currentStatus,
    ).run();

    result.fold(
      (failure) {
        emit(TagihanError(message: failure.message ?? 'Terjadi kesalahan'));
      },
      (data) {
        if (append && state is TagihanLoaded) {
          final currentState = state as TagihanLoaded;
          emit(
            TagihanLoaded(
              tagihanList: [...currentState.tagihanList, ...data.items],
              currentPage: data.currentPage,
              lastPage: data.lastPage,
              search: _currentSearch,
              statusFilter: _currentStatus,
            ),
          );
        } else {
          emit(
            TagihanLoaded(
              tagihanList: data.items,
              currentPage: data.currentPage,
              lastPage: data.lastPage,
              search: _currentSearch,
              statusFilter: _currentStatus,
            ),
          );
        }
      },
    );
  }
}
