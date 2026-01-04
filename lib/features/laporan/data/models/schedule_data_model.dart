import 'package:homecare_mobile_app/features/registrasi/data/models/registrasi_model.dart';

import '../../domain/entities/schedule_data.dart';
import 'status_count_model.dart';

class ScheduleDataModel extends ScheduleData {
  const ScheduleDataModel({
    required super.registrasis,
    required super.statusCounts,
  });

  factory ScheduleDataModel.fromJson(Map<String, dynamic> json) {
    return ScheduleDataModel(
      registrasis:
          (json['registrasis'] as List<dynamic>?)
              ?.map((e) => RegistrasiModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      statusCounts: StatusCountModel.fromJson(
        json['statusCounts'] as Map<String, dynamic>,
      ),
    );
  }
}
