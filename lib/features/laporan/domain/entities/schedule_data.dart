import 'package:equatable/equatable.dart';
import '../../../registrasi/domain/entities/registrasi.dart';
import 'status_count.dart';

class ScheduleData extends Equatable {
  final List<Registrasi> registrasis;
  final StatusCount statusCounts;

  const ScheduleData({
    required this.registrasis,
    required this.statusCounts,
  });

  @override
  List<Object?> get props => [registrasis, statusCounts];
}
