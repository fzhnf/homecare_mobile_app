import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../data/models/registrasi_model.dart';
import 'registrasi_detail_event_state.dart';

/// Registrasi detail BLoC.
class RegistrasiDetailBloc
    extends Bloc<RegistrasiDetailEvent, RegistrasiDetailState> {
  RegistrasiDetailBloc({required this.apiClient})
    : super(const RegistrasiDetailInitial()) {
    on<LoadRegistrasiDetailEvent>(_onLoad);
    on<RefreshRegistrasiDetailEvent>(_onRefresh);
    on<GenerateTagihanEvent>(_onGenerateTagihan);
  }

  final ApiClient apiClient;

  Future<void> _onLoad(
    LoadRegistrasiDetailEvent event,
    Emitter<RegistrasiDetailState> emit,
  ) async {
    emit(const RegistrasiDetailLoading());
    await _fetchDetail(emit, event.id);
  }

  Future<void> _onRefresh(
    RefreshRegistrasiDetailEvent event,
    Emitter<RegistrasiDetailState> emit,
  ) async {
    await _fetchDetail(emit, event.id);
  }

  Future<void> _onGenerateTagihan(
    GenerateTagihanEvent event,
    Emitter<RegistrasiDetailState> emit,
  ) async {
    final currentState = state;
    if (currentState is! RegistrasiDetailLoaded) return;

    emit(currentState.copyWith(isGeneratingTagihan: true));

    try {
      final response = await apiClient.post(
        ApiEndpoints.registrasiTagihanGenerate(event.registrasiId),
      );

      final data = response.data as Map<String, dynamic>;
      final tagihanId = data['tagihan_id'] as int? ?? data['id'] as int?;

      if (tagihanId != null) {
        // Refresh the detail to get updated data
        final detailResponse = await apiClient.get(
          ApiEndpoints.registrasiDetail(event.registrasiId),
        );
        final detailData = detailResponse.data as Map<String, dynamic>;
        final registrasiData =
            detailData['registrasi'] as Map<String, dynamic>? ?? detailData;
        final registrasi = RegistrasiModel.fromJson(registrasiData);

        emit(
          TagihanGeneratedState(registrasi: registrasi, tagihanId: tagihanId),
        );
      } else {
        emit(currentState.copyWith(isGeneratingTagihan: false));
      }
    } catch (e) {
      final message = e.toString().replaceAll('Exception: ', '');
      emit(RegistrasiDetailError(message: message));
    }
  }

  Future<void> _fetchDetail(Emitter<RegistrasiDetailState> emit, int id) async {
    try {
      final response = await apiClient.get(ApiEndpoints.registrasiDetail(id));
      final responseData = response.data as Map<String, dynamic>;
      // The API nests registrasi data under 'registrasi' key
      final registrasiData =
          responseData['registrasi'] as Map<String, dynamic>? ?? responseData;
      final registrasi = RegistrasiModel.fromJson(registrasiData);
      emit(RegistrasiDetailLoaded(registrasi: registrasi));
    } catch (e) {
      final message = e.toString().replaceAll('Exception: ', '');
      emit(RegistrasiDetailError(message: message));
    }
  }
}
