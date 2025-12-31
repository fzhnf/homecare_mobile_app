import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../data/models/tagihan_model.dart';
import 'tagihan_detail_event_state.dart';

/// Tagihan detail BLoC.
class TagihanDetailBloc extends Bloc<TagihanDetailEvent, TagihanDetailState> {
  TagihanDetailBloc({required this.apiClient})
    : super(const TagihanDetailInitial()) {
    on<LoadTagihanDetailEvent>(_onLoad);
    on<RefreshTagihanDetailEvent>(_onRefresh);
    on<MarkAsPaidEvent>(_onMarkAsPaid);
    on<DownloadPdfEvent>(_onDownloadPdf);
  }

  final ApiClient apiClient;

  Future<void> _onLoad(
    LoadTagihanDetailEvent event,
    Emitter<TagihanDetailState> emit,
  ) async {
    emit(const TagihanDetailLoading());
    await _fetchDetail(emit, event.id);
  }

  Future<void> _onRefresh(
    RefreshTagihanDetailEvent event,
    Emitter<TagihanDetailState> emit,
  ) async {
    await _fetchDetail(emit, event.id);
  }

  Future<void> _onMarkAsPaid(
    MarkAsPaidEvent event,
    Emitter<TagihanDetailState> emit,
  ) async {
    final currentState = state;
    if (currentState is! TagihanDetailLoaded) return;

    emit(currentState.copyWith(isProcessing: true));

    try {
      await apiClient.post(ApiEndpoints.tagihanMarkPaid(event.tagihanId));

      // Refresh the detail to get updated status
      final response = await apiClient.get(
        ApiEndpoints.tagihanDetail(event.tagihanId),
      );
      final responseData = response.data as Map<String, dynamic>;
      final tagihanData =
          responseData['tagihan'] as Map<String, dynamic>? ?? responseData;
      final tagihan = TagihanModel.fromJson(tagihanData);

      emit(PaymentMarkedState(tagihan: tagihan));
    } catch (e) {
      final message = e.toString().replaceAll('Exception: ', '');
      emit(TagihanDetailError(message: message));
    }
  }

  Future<void> _onDownloadPdf(
    DownloadPdfEvent event,
    Emitter<TagihanDetailState> emit,
  ) async {
    final currentState = state;
    if (currentState is! TagihanDetailLoaded) return;

    emit(currentState.copyWith(isProcessing: true));

    try {
      final fileName = 'tagihan_${event.tagihanId}.pdf';
      await apiClient.downloadFile(
        ApiEndpoints.tagihanDownloadPdf(event.tagihanId),
        fileName,
      );

      emit(PdfDownloadedState(filePath: fileName));
    } catch (e) {
      final message = e.toString().replaceAll('Exception: ', '');
      emit(TagihanDetailError(message: message));
    }
  }

  Future<void> _fetchDetail(Emitter<TagihanDetailState> emit, int id) async {
    try {
      final response = await apiClient.get(ApiEndpoints.tagihanDetail(id));
      final responseData = response.data as Map<String, dynamic>;
      // The API nests tagihan data under 'tagihan' key
      final tagihanData =
          responseData['tagihan'] as Map<String, dynamic>? ?? responseData;
      final tagihan = TagihanModel.fromJson(tagihanData);
      emit(TagihanDetailLoaded(tagihan: tagihan));
    } catch (e) {
      final message = e.toString().replaceAll('Exception: ', '');
      emit(TagihanDetailError(message: message));
    }
  }
}
