import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../data/models/tagihan_model.dart';
import '../../domain/entities/tagihan.dart';
import 'tagihan_list_event_state.dart';

/// Tagihan list BLoC.
class TagihanListBloc extends Bloc<TagihanEvent, TagihanState> {
  TagihanListBloc({required this.apiClient}) : super(const TagihanInitial()) {
    on<LoadTagihanListEvent>(_onLoad);
    on<RefreshTagihanListEvent>(_onRefresh);
    on<LoadMoreTagihanEvent>(_onLoadMore);
    on<FilterTagihanByStatusEvent>(_onFilterByStatus);
    on<SearchTagihanEvent>(_onSearch);
  }

  final ApiClient apiClient;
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
    try {
      final queryParams = <String, dynamic>{'page': page, 'per_page': 15};

      if (_currentSearch != null && _currentSearch!.isNotEmpty) {
        queryParams['search'] = _currentSearch;
      }

      if (_currentStatus != null) {
        queryParams['status_pembayaran'] = _currentStatus!.value;
      }

      final response = await apiClient.get(
        ApiEndpoints.tagihan,
        queryParameters: queryParams,
      );

      final responseData = response.data as Map<String, dynamic>;
      // The API nests pagination data under 'tagihan' key
      final data =
          responseData['tagihan'] as Map<String, dynamic>? ?? responseData;
      final items = (data['data'] as List<dynamic>? ?? [])
          .map((e) => TagihanModel.fromJson(e as Map<String, dynamic>))
          .toList();

      final currentPage = data['current_page'] as int? ?? 1;
      final lastPage = data['last_page'] as int? ?? 1;

      if (append && state is TagihanLoaded) {
        final currentState = state as TagihanLoaded;
        emit(
          TagihanLoaded(
            tagihanList: [...currentState.tagihanList, ...items],
            currentPage: currentPage,
            lastPage: lastPage,
            search: _currentSearch,
            statusFilter: _currentStatus,
          ),
        );
      } else {
        emit(
          TagihanLoaded(
            tagihanList: items,
            currentPage: currentPage,
            lastPage: lastPage,
            search: _currentSearch,
            statusFilter: _currentStatus,
          ),
        );
      }
    } catch (e) {
      final message = e.toString().replaceAll('Exception: ', '');
      emit(TagihanError(message: message));
    }
  }
}
