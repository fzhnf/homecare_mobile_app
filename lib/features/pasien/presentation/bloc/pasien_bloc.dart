import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../data/models/pasien_model.dart';
import 'pasien_event_state.dart';

/// Pasien BLoC.
class PasienBloc extends Bloc<PasienEvent, PasienState> {
  PasienBloc({required this.apiClient}) : super(const PasienInitial()) {
    on<LoadPasienListEvent>(_onLoadList);
    on<RefreshPasienListEvent>(_onRefreshList);
    on<LoadMorePasienEvent>(_onLoadMore);
    on<SearchPasienEvent>(_onSearch);
    on<LoadPasienDetailEvent>(_onLoadDetail);
    on<CreatePasienEvent>(_onCreate);
    on<UpdatePasienEvent>(_onUpdate);
    on<DeletePasienEvent>(_onDelete);
  }

  final ApiClient apiClient;
  String? _currentSearch;

  Future<void> _onLoadList(
    LoadPasienListEvent event,
    Emitter<PasienState> emit,
  ) async {
    emit(const PasienLoading());
    _currentSearch = event.search;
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
    try {
      final queryParams = <String, dynamic>{'page': page, 'per_page': 15};

      if (_currentSearch != null && _currentSearch!.isNotEmpty) {
        queryParams['search'] = _currentSearch;
      }

      final response = await apiClient.get(
        ApiEndpoints.pasien,
        queryParameters: queryParams,
      );

      final responseData = response.data as Map<String, dynamic>;
      final data =
          responseData['pasien'] as Map<String, dynamic>? ?? responseData;
      final items = (data['data'] as List<dynamic>? ?? [])
          .map((e) => PasienModel.fromJson(e as Map<String, dynamic>))
          .toList();

      final currentPage = data['current_page'] as int? ?? 1;
      final lastPage = data['last_page'] as int? ?? 1;

      if (append && state is PasienListLoaded) {
        final currentState = state as PasienListLoaded;
        emit(
          PasienListLoaded(
            pasienList: [...currentState.pasienList, ...items],
            currentPage: currentPage,
            lastPage: lastPage,
            search: _currentSearch,
          ),
        );
      } else {
        emit(
          PasienListLoaded(
            pasienList: items,
            currentPage: currentPage,
            lastPage: lastPage,
            search: _currentSearch,
          ),
        );
      }
    } catch (e) {
      final message = e.toString().replaceAll('Exception: ', '');
      emit(PasienError(message: message));
    }
  }

  Future<void> _onLoadDetail(
    LoadPasienDetailEvent event,
    Emitter<PasienState> emit,
  ) async {
    emit(const PasienLoading());
    try {
      final response = await apiClient.get(ApiEndpoints.pasienDetail(event.id));
      final responseData = response.data as Map<String, dynamic>;
      final pasienData =
          responseData['pasien'] as Map<String, dynamic>? ?? responseData;
      final pasien = PasienModel.fromJson(pasienData);
      emit(PasienDetailLoaded(pasien: pasien));
    } catch (e) {
      final message = e.toString().replaceAll('Exception: ', '');
      emit(PasienError(message: message));
    }
  }

  Future<void> _onCreate(
    CreatePasienEvent event,
    Emitter<PasienState> emit,
  ) async {
    emit(const PasienProcessing());
    try {
      final pasienModel =
          event.pasien as PasienModel; // Ensure it's a model for toJson
      await apiClient.post(
        ApiEndpoints.pasienStore,
        data: pasienModel.toJson(),
      );
      emit(const PasienSuccess(message: 'Pasien berhasil ditambahkan'));
    } catch (e) {
      final message = e.toString().replaceAll('Exception: ', '');
      emit(PasienError(message: message));
    }
  }

  Future<void> _onUpdate(
    UpdatePasienEvent event,
    Emitter<PasienState> emit,
  ) async {
    emit(const PasienProcessing());
    try {
      final pasienModel = event.pasien as PasienModel;
      await apiClient.put(
        ApiEndpoints.pasienUpdate(event.id),
        data: pasienModel.toJson(),
      );
      emit(const PasienSuccess(message: 'Data pasien berhasil diperbarui'));
    } catch (e) {
      final message = e.toString().replaceAll('Exception: ', '');
      emit(PasienError(message: message));
    }
  }

  Future<void> _onDelete(
    DeletePasienEvent event,
    Emitter<PasienState> emit,
  ) async {
    emit(const PasienProcessing());
    try {
      await apiClient.delete(ApiEndpoints.pasienDelete(event.id));
      emit(const PasienSuccess(message: 'Pasien berhasil dihapus'));
    } catch (e) {
      final message = e.toString().replaceAll('Exception: ', '');
      emit(PasienError(message: message));
    }
  }
}
