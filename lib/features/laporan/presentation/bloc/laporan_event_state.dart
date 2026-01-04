import 'package:equatable/equatable.dart';
import '../../../tagihan/domain/entities/tagihan.dart';
import '../../domain/entities/schedule_data.dart';

// Events
abstract class LaporanEvent extends Equatable {
  const LaporanEvent();

  @override
  List<Object?> get props => [];
}

class LoadScheduleEvent extends LaporanEvent {
  final String? search;
  final String? status;

  const LoadScheduleEvent({this.search, this.status});

  @override
  List<Object?> get props => [search, status];
}

class LoadReportEvent extends LaporanEvent {
  final String? search;

  const LoadReportEvent({this.search});

  @override
  List<Object?> get props => [search];
}

// States
abstract class LaporanState extends Equatable {
  const LaporanState();

  @override
  List<Object?> get props => [];
}

class LaporanInitial extends LaporanState {}

class LaporanLoading extends LaporanState {}

class ScheduleLoaded extends LaporanState {
  final ScheduleData scheduleData;

  const ScheduleLoaded({required this.scheduleData});

  @override
  List<Object?> get props => [scheduleData];
}

class ReportLoaded extends LaporanState {
  final List<Tagihan> tagihans;

  const ReportLoaded({required this.tagihans});

  @override
  List<Object?> get props => [tagihans];
}

class LaporanError extends LaporanState {
  final String? message;

  const LaporanError({required this.message});

  @override
  List<Object?> get props => [message];
}
