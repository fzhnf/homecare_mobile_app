import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../data/models/icd_model.dart';
import 'icd_event_state.dart';

/// ICD BLoC.
class IcdBloc extends Bloc<IcdEvent, IcdState> {
  IcdBloc({required this.apiClient}) : super(const IcdInitial()) {
    on<SearchIcdEvent>(_onSearch);
    on<LoadRegistrasiIcdEvent>(_onLoadRegistrasiIcd);
    on<AddIcdToRegistrasiEvent>(_onAddIcd);
    on<RemoveIcdFromRegistrasiEvent>(_onRemoveIcd);
    on<UpdateIcdEvent>(_onUpdateIcd);
  }

  final ApiClient apiClient;

  Future<void> _onSearch(
    SearchIcdEvent event,
    Emitter<IcdState> emit,
  ) async {
    if (event.query.isEmpty) {
      emit(const IcdSearchLoaded(results: []));
      return;
    }

    emit(const IcdLoading());
    try {
      // Search ICD endpoint - assumes GET /icd?search=query
      final response = await apiClient.get(
        '/icd',
        queryParameters: {'search': event.query, 'per_page': 20},
      );

      final responseData = response.data as Map<String, dynamic>;
      final dataList = responseData['data'] as List<dynamic>? ?? 
          responseData['icd'] as List<dynamic>? ?? [];
      
      final results = dataList
          .map((e) => IcdModel.fromJson(e as Map<String, dynamic>))
          .toList();

      emit(IcdSearchLoaded(results: results, query: event.query));
    } catch (e) {
      final message = e.toString().replaceAll('Exception: ', '');
      emit(IcdError(message: message));
    }
  }

  Future<void> _onLoadRegistrasiIcd(
    LoadRegistrasiIcdEvent event,
    Emitter<IcdState> emit,
  ) async {
    emit(const IcdLoading());
    try {
      final response = await apiClient.get(
        ApiEndpoints.registrasiIcd(event.registrasiId),
      );

      final responseData = response.data as Map<String, dynamic>;
      final dataList = responseData['icd'] as List<dynamic>? ?? 
          responseData['data'] as List<dynamic>? ?? [];
      
      final icdList = dataList
          .map((e) => IcdModel.fromJson(e as Map<String, dynamic>))
          .toList();

      emit(IcdListLoaded(icdList: icdList));
    } catch (e) {
      final message = e.toString().replaceAll('Exception: ', '');
      emit(IcdError(message: message));
    }
  }

  Future<void> _onAddIcd(
    AddIcdToRegistrasiEvent event,
    Emitter<IcdState> emit,
  ) async {
    emit(const IcdProcessing());
    try {
      await apiClient.post(
        ApiEndpoints.registrasiIcd(event.registrasiId),
        data: {
          'icd_id': event.icdId,
          'is_primary': event.isPrimary ? 1 : 0,
          if (event.kasus != null) 'kasus': event.kasus,
        },
      );

      emit(const IcdSuccess(message: 'ICD berhasil ditambahkan'));
    } catch (e) {
      final message = e.toString().replaceAll('Exception: ', '');
      emit(IcdError(message: message));
    }
  }

  Future<void> _onRemoveIcd(
    RemoveIcdFromRegistrasiEvent event,
    Emitter<IcdState> emit,
  ) async {
    emit(const IcdProcessing());
    try {
      await apiClient.delete(
        ApiEndpoints.registrasiIcdDelete(event.registrasiId, event.icdId),
      );

      emit(const IcdSuccess(message: 'ICD berhasil dihapus'));
    } catch (e) {
      final message = e.toString().replaceAll('Exception: ', '');
      emit(IcdError(message: message));
    }
  }

  Future<void> _onUpdateIcd(
    UpdateIcdEvent event,
    Emitter<IcdState> emit,
  ) async {
    emit(const IcdProcessing());
    try {
      await apiClient.put(
        ApiEndpoints.registrasiIcdUpdate(event.registrasiId, event.icdId),
        data: {
          'is_primary': event.isPrimary ? 1 : 0,
          if (event.kasus != null) 'kasus': event.kasus,
        },
      );

      emit(const IcdSuccess(message: 'ICD berhasil diperbarui'));
    } catch (e) {
      final message = e.toString().replaceAll('Exception: ', '');
      emit(IcdError(message: message));
    }
  }
}
