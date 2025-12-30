import 'package:equatable/equatable.dart';
import '../../domain/entities/dashboard_stats.dart';

/// Dashboard events.
abstract class DashboardEvent extends Equatable {
  const DashboardEvent();

  @override
  List<Object?> get props => [];
}

/// Load dashboard data.
class LoadDashboardEvent extends DashboardEvent {
  const LoadDashboardEvent();
}

/// Refresh dashboard data.
class RefreshDashboardEvent extends DashboardEvent {
  const RefreshDashboardEvent();
}

/// Dashboard states.
abstract class DashboardState extends Equatable {
  const DashboardState();

  @override
  List<Object?> get props => [];
}

/// Initial state.
class DashboardInitial extends DashboardState {
  const DashboardInitial();
}

/// Loading state.
class DashboardLoading extends DashboardState {
  const DashboardLoading();
}

/// Loaded state with stats data.
class DashboardLoaded extends DashboardState {
  const DashboardLoaded({required this.stats});

  final DashboardStats stats;

  @override
  List<Object?> get props => [stats];
}

/// Error state.
class DashboardError extends DashboardState {
  const DashboardError({required this.message});

  final String message;

  @override
  List<Object?> get props => [message];
}
