import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/repositories/tagihan_repository.dart';
import 'tagihan_detail_event_state.dart';

/// Tagihan detail BLoC.
class TagihanDetailBloc extends Bloc<TagihanDetailEvent, TagihanDetailState> {
  TagihanDetailBloc({required this.repository})
    : super(const TagihanDetailInitial()) {
    on<LoadTagihanDetailEvent>(_onLoad);
    on<RefreshTagihanDetailEvent>(_onRefresh);
    on<MarkAsPaidEvent>(_onMarkAsPaid);
    on<DownloadPdfEvent>(_onDownloadPdf);
  }

  final TagihanRepository repository;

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

    final result = await repository.markAsPaid(event.tagihanId, event.dicetakOleh).run();

    result.fold(
      (failure) {
        emit(TagihanDetailError(message: failure.message ?? 'Gagal menandai lunas'));
      },
      (tagihan) {
        emit(PaymentMarkedState(tagihan: tagihan));
      },
    );
  }

  Future<void> _onDownloadPdf(
    DownloadPdfEvent event,
    Emitter<TagihanDetailState> emit,
  ) async {
    final currentState = state;
    if (currentState is! TagihanDetailLoaded) return;

    emit(currentState.copyWith(isProcessing: true));

    final result = await repository.downloadPdf(event.tagihanId).run();

    result.fold(
      (failure) {
        emit(TagihanDetailError(message: failure.message ?? 'Gagal mengunduh PDF'));
      },
      (filePath) {
        emit(PdfDownloadedState(filePath: filePath));
      },
    );
  }

  Future<void> _fetchDetail(Emitter<TagihanDetailState> emit, int id) async {
    final result = await repository.getTagihanDetail(id).run();

    result.fold(
      (failure) {
        emit(TagihanDetailError(message: failure.message ?? 'Terjadi kesalahan'));
      },
      (tagihan) {
        emit(TagihanDetailLoaded(tagihan: tagihan));
      },
    );
  }
}
