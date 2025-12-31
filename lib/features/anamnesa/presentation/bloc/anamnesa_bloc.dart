import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../data/models/anamnesa_model.dart';
import 'anamnesa_event_state.dart';

/// Anamnesa BLoC.
class AnamnesaBloc extends Bloc<AnamnesaEvent, AnamnesaState> {
  AnamnesaBloc({required this.apiClient}) : super(const AnamnesaInitial()) {
    on<LoadAnamnesaEvent>(_onLoad);
    on<CreateAnamnesaEvent>(_onCreate);
    on<UpdateAnamnesaEvent>(_onUpdate);
    on<DeleteAnamnesaEvent>(_onDelete);
  }

  final ApiClient apiClient;

  Future<void> _onLoad(
    LoadAnamnesaEvent event,
    Emitter<AnamnesaState> emit,
  ) async {
    emit(const AnamnesaLoading());
    try {
      final response = await apiClient.get(
        ApiEndpoints.registrasiAnamnesa(event.registrasiId),
      );
      final responseData = response.data as Map<String, dynamic>;
      
      // Check if anamnesa data exists
      final anamnesaData = responseData['anamnesa'] as Map<String, dynamic>?;
      if (anamnesaData == null || anamnesaData.isEmpty) {
        emit(const AnamnesaEmpty());
        return;
      }
      
      final anamnesa = AnamnesaModel.fromJson(anamnesaData);
      emit(AnamnesaLoaded(anamnesa: anamnesa));
    } catch (e) {
      final message = e.toString().replaceAll('Exception: ', '');
      // If 404, treat as empty
      if (message.contains('404') || message.contains('not found')) {
        emit(const AnamnesaEmpty());
      } else {
        emit(AnamnesaError(message: message));
      }
    }
  }

  Future<void> _onCreate(
    CreateAnamnesaEvent event,
    Emitter<AnamnesaState> emit,
  ) async {
    emit(const AnamnesaProcessing());
    try {
      final anamnesaModel = event.anamnesa as AnamnesaModel;
      final response = await apiClient.post(
        ApiEndpoints.registrasiAnamnesa(event.registrasiId),
        data: anamnesaModel.toJson(),
      );
      
      final responseData = response.data as Map<String, dynamic>;
      final anamnesaData = responseData['anamnesa'] as Map<String, dynamic>?;
      final createdAnamnesa = anamnesaData != null 
          ? AnamnesaModel.fromJson(anamnesaData)
          : null;
      
      emit(AnamnesaSuccess(
        message: 'Anamnesa berhasil disimpan',
        anamnesa: createdAnamnesa,
      ));
    } catch (e) {
      final message = e.toString().replaceAll('Exception: ', '');
      emit(AnamnesaError(message: message));
    }
  }

  Future<void> _onUpdate(
    UpdateAnamnesaEvent event,
    Emitter<AnamnesaState> emit,
  ) async {
    emit(const AnamnesaProcessing());
    try {
      final anamnesaModel = event.anamnesa as AnamnesaModel;
      final response = await apiClient.put(
        ApiEndpoints.anamnesaUpdate(event.id),
        data: anamnesaModel.toJson(),
      );
      
      final responseData = response.data as Map<String, dynamic>;
      final anamnesaData = responseData['anamnesa'] as Map<String, dynamic>?;
      final updatedAnamnesa = anamnesaData != null 
          ? AnamnesaModel.fromJson(anamnesaData)
          : null;
      
      emit(AnamnesaSuccess(
        message: 'Anamnesa berhasil diperbarui',
        anamnesa: updatedAnamnesa,
      ));
    } catch (e) {
      final message = e.toString().replaceAll('Exception: ', '');
      emit(AnamnesaError(message: message));
    }
  }

  Future<void> _onDelete(
    DeleteAnamnesaEvent event,
    Emitter<AnamnesaState> emit,
  ) async {
    emit(const AnamnesaProcessing());
    try {
      await apiClient.delete(ApiEndpoints.anamnesaDelete(event.id));
      emit(const AnamnesaSuccess(message: 'Anamnesa berhasil dihapus'));
    } catch (e) {
      final message = e.toString().replaceAll('Exception: ', '');
      emit(AnamnesaError(message: message));
    }
  }
}
