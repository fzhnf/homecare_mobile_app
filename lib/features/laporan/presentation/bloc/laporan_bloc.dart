import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/repositories/laporan_repository.dart';
import 'laporan_event_state.dart';

class LaporanBloc extends Bloc<LaporanEvent, LaporanState> {
  final LaporanRepository repository;

  LaporanBloc({required this.repository})
      : super(LaporanInitial()) {
    on<LoadScheduleEvent>(_onLoadSchedule);
    on<LoadReportEvent>(_onLoadReport);
  }

  Future<void> _onLoadSchedule(
    LoadScheduleEvent event,
    Emitter<LaporanState> emit,
  ) async {
    emit(LaporanLoading());
    final result = await repository.getSchedule(
      search: event.search,
      status: event.status,
    ).run();

    result.fold(
      (failure) => emit(LaporanError(message: failure.message)),
      (data) => emit(ScheduleLoaded(scheduleData: data)),
    );
  }

  Future<void> _onLoadReport(
    LoadReportEvent event,
    Emitter<LaporanState> emit,
  ) async {
    emit(LaporanLoading());
    final result = await repository.getReport(
      search: event.search,
    ).run();

    result.fold(
      (failure) => emit(LaporanError(message: failure.message)),
      (data) => emit(ReportLoaded(tagihans: data)),
    );
  }
}
