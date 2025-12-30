import '../../domain/entities/tindakan.dart';

/// Tindakan model with JSON serialization.
class TindakanModel extends Tindakan {
  const TindakanModel({
    required super.id,
    required super.tindakanId,
    required super.kode,
    required super.tindakanDesc,
    required super.tarif,
    super.isActive = true,
    super.pivot,
    super.createdAt,
    super.updatedAt,
  });

  /// Create from JSON map.
  factory TindakanModel.fromJson(Map<String, dynamic> json) {
    return TindakanModel(
      id: json['id'] as int,
      tindakanId: json['tindakan_id']?.toString() ?? '',
      kode: json['kode'] as String? ?? '',
      tindakanDesc:
          json['tindakan_desc'] as String? ??
          json['nama_tindakan'] as String? ??
          '',
      tarif: (json['tarif'] as num?)?.toDouble() ?? 0.0,
      isActive: json['is_active'] == true || json['is_active'] == 1,
      pivot: json['pivot'] != null
          ? TindakanPivotModel.fromJson(json['pivot'] as Map<String, dynamic>)
          : null,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'] as String)
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.tryParse(json['updated_at'] as String)
          : null,
    );
  }

  /// Convert to JSON map.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'tindakan_id': tindakanId,
      'kode': kode,
      'tindakan_desc': tindakanDesc,
      'tarif': tarif,
    };
  }
}

/// Tindakan pivot model.
class TindakanPivotModel extends TindakanPivot {
  const TindakanPivotModel({
    super.jumlah = 1,
    required super.hargaSatuan,
    super.diskon = 0,
    super.subtotal,
    required super.petugasNama,
    super.keterangan,
    super.kunjunganKe,
    super.isFree = false,
    super.tanggalLayanan,
  });

  factory TindakanPivotModel.fromJson(Map<String, dynamic> json) {
    return TindakanPivotModel(
      jumlah: json['jumlah'] as int? ?? 1,
      hargaSatuan: (json['harga_satuan'] as num?)?.toDouble() ?? 0.0,
      diskon: (json['diskon'] as num?)?.toDouble() ?? 0.0,
      subtotal: (json['subtotal'] as num?)?.toDouble(),
      petugasNama: json['petugas_nama'] as String? ?? '',
      keterangan: json['keterangan'] as String?,
      kunjunganKe: json['kunjungan_ke'] as int?,
      isFree: json['is_free'] == true || json['is_free'] == 1,
      tanggalLayanan: json['tanggal_layanan'] != null
          ? DateTime.tryParse(json['tanggal_layanan'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'jumlah': jumlah,
      'harga_satuan': hargaSatuan,
      'diskon': diskon,
      'petugas_nama': petugasNama,
      if (keterangan != null) 'keterangan': keterangan,
      if (kunjunganKe != null) 'kunjungan_ke': kunjunganKe,
      'is_free': isFree ? 1 : 0,
      if (tanggalLayanan != null)
        'tanggal_layanan': tanggalLayanan!.toIso8601String().split('T').first,
    };
  }
}
