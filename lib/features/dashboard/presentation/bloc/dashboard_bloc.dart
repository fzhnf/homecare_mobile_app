import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/network/api_client.dart';
import '../../domain/entities/dashboard_stats.dart';
import 'dashboard_event_state.dart';

/// Dashboard BLoC.
class DashboardBloc extends Bloc<DashboardEvent, DashboardState> {
  DashboardBloc({required this.apiClient}) : super(const DashboardInitial()) {
    on<LoadDashboardEvent>(_onLoad);
    on<RefreshDashboardEvent>(_onRefresh);
  }

  final ApiClient apiClient;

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
    try {
      final response = await apiClient.get('/dashboard');
      final stats = DashboardStats.fromJson(
        response.data as Map<String, dynamic>,
      );
      emit(DashboardLoaded(stats: stats));
    } catch (e) {
      final message = e.toString().replaceAll('Exception: ', '');
      emit(DashboardError(message: message));
    }
  }
}
