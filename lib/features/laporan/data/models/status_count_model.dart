import '../../domain/entities/status_count.dart';

class StatusCountModel extends StatusCount {
  const StatusCountModel({
    required super.total,
    required super.perluPersetujuan,
    required super.belumDiisi,
    required super.belumDibuatTagihan,
  });

  factory StatusCountModel.fromJson(Map<String, dynamic> json) {
    return StatusCountModel(
      total: json['total'] as int? ?? 0,
      perluPersetujuan: json['perlu_persetujuan'] as int? ?? 0,
      belumDiisi: json['belum_diisi'] as int? ?? 0,
      belumDibuatTagihan: json['belum_dibuat_tagihan'] as int? ?? 0,
    );
  }
}
