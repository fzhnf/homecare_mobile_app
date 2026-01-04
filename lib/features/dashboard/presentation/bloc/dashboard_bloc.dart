import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/repositories/dashboard_repository.dart';
import 'dashboard_event_state.dart';

/// Dashboard BLoC.
class DashboardBloc extends Bloc<DashboardEvent, DashboardState> {
  DashboardBloc({required this.repository}) : super(const DashboardInitial()) {
    on<LoadDashboardEvent>(_onLoad);
    on<RefreshDashboardEvent>(_onRefresh);
  }

  final DashboardRepository repository;

  Future<void> _onLoad(
    LoadDashboardEvent event,
    Emitter<DashboardState> emit,
  ) async {
    emit(const DashboardLoading());
    await _fetchDashboard(emit);
  }

  Future<void> _onRefresh(
    RefreshDashboardEvent event,
    Emitter<DashboardState> emit,
  ) async {
    // Don't show loading for refresh, just update data
    await _fetchDashboard(emit);
  }

  Future<void> _fetchDashboard(Emitter<DashboardState> emit) async {
    final result = await repository.getDashboardStats().run();

    result.fold(
      (failure) {
        emit(DashboardError(message: failure.message ?? 'Gagal memuat dashboard'));
      },
      (stats) {
        emit(DashboardLoaded(stats: stats));
      },
    );
  }
}
