import '../../domain/entities/icd.dart';

/// ICD model with JSON serialization.
class IcdModel extends Icd {
  const IcdModel({
    required super.id,
    required super.kode,
    required super.nama,
    super.katIcd,
    super.isActive = true,
    super.pivot,
    super.createdAt,
    super.updatedAt,
  });

  /// Create from JSON map.
  factory IcdModel.fromJson(Map<String, dynamic> json) {
    return IcdModel(
      id: json['id'] as int,
      kode: json['kode'] as String? ?? '',
      nama:
          json['deskripsi'] as String? ??
          json['nama'] as String? ??
          json['nama_penyakit'] as String? ??
          '',
      katIcd: json['kat_icd'] as String?,
      isActive: json['is_active'] == true || json['is_active'] == 1,
      pivot: json['pivot'] != null
          ? IcdPivotModel.fromJson(json['pivot'] as Map<String, dynamic>)
          : null,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'] as String)
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.tryParse(json['updated_at'] as String)
          : null,
    );
  }

  /// Convert to JSON map for search/select.
  Map<String, dynamic> toJson() {
    return {'id': id, 'kode': kode, 'nama': nama};
  }
}

/// ICD pivot model.
class IcdPivotModel extends IcdPivot {
  const IcdPivotModel({super.isPrimary = false, super.kasus});

  factory IcdPivotModel.fromJson(Map<String, dynamic> json) {
    return IcdPivotModel(
      isPrimary: json['is_primary'] == true || json['is_primary'] == 1,
      kasus: json['kasus'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {'is_primary': isPrimary ? 1 : 0, if (kasus != null) 'kasus': kasus};
  }
}
