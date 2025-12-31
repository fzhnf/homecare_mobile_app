import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../data/models/registrasi_model.dart';
import '../../domain/entities/registrasi.dart';
import 'registrasi_list_event_state.dart';

/// Registrasi list BLoC.
class RegistrasiListBloc extends Bloc<RegistrasiEvent, RegistrasiState> {
  RegistrasiListBloc({required this.apiClient})
    : super(const RegistrasiInitial()) {
    on<LoadRegistrasiListEvent>(_onLoad);
    on<RefreshRegistrasiListEvent>(_onRefresh);
    on<LoadMoreRegistrasiEvent>(_onLoadMore);
    on<FilterByStatusEvent>(_onFilterByStatus);
    on<SearchRegistrasiEvent>(_onSearch);
  }

  final ApiClient apiClient;
  String? _currentSearch;
  RegistrasiStatus? _currentStatus;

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
    try {
      final queryParams = <String, dynamic>{'page': page, 'per_page': 15};

      if (_currentSearch != null && _currentSearch!.isNotEmpty) {
        queryParams['search'] = _currentSearch;
      }

      if (_currentStatus != null) {
        queryParams['status'] = _currentStatus!.value;
      }

      final response = await apiClient.get(
        ApiEndpoints.registrasi,
        queryParameters: queryParams,
      );

      final responseData = response.data as Map<String, dynamic>;
      // The API nests pagination data under 'registrasi' key
      final data =
          responseData['registrasi'] as Map<String, dynamic>? ?? responseData;
      final items = (data['data'] as List<dynamic>? ?? [])
          .map((e) => RegistrasiModel.fromJson(e as Map<String, dynamic>))
          .toList();

      final currentPage = data['current_page'] as int? ?? 1;
      final lastPage = data['last_page'] as int? ?? 1;

      if (append && state is RegistrasiLoaded) {
        final currentState = state as RegistrasiLoaded;
        emit(
          RegistrasiLoaded(
            registrasiList: [...currentState.registrasiList, ...items],
            currentPage: currentPage,
            lastPage: lastPage,
            search: _currentSearch,
            statusFilter: _currentStatus,
          ),
        );
      } else {
        emit(
          RegistrasiLoaded(
            registrasiList: items,
            currentPage: currentPage,
            lastPage: lastPage,
            search: _currentSearch,
            statusFilter: _currentStatus,
          ),
        );
      }
    } catch (e) {
      final message = e.toString().replaceAll('Exception: ', '');
      emit(RegistrasiError(message: message));
    }
  }
}
