import '../../domain/entities/tindakan.dart';

/// Tindakan model with JSON serialization.
class TindakanModel extends Tindakan {
  const TindakanModel({
    required super.id,
    required super.kode,
    required super.deskripsi,
    required super.tarif,
    super.isActive = true,
    super.pivot,
    super.createdAt,
    super.updatedAt,
  });

  /// Helper to parse double values that may be String or num
  static double? _parseDouble(dynamic value) {
    if (value == null) return null;
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value);
    return null;
  }

  /// Create from JSON map.
  factory TindakanModel.fromJson(Map<String, dynamic> json) {
    return TindakanModel(
      id: json['id'] as int,
      kode: json['kode'] as String? ?? '',
      deskripsi:
          json['deskripsi'] as String? ??
          json['tindakan_desc'] as String? ??
          json['nama_tindakan'] as String? ??
          '',
      tarif: _parseDouble(json['tarif']) ?? 0.0,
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
    return {'id': id, 'kode': kode, 'deskripsi': deskripsi, 'tarif': tarif};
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
    this.dokterId,
    this.poliId,
  });

  /// Doctor ID from pivot
  final int? dokterId;

  /// Poli ID from pivot
  final int? poliId;

  /// Helper to parse values that may be String or num
  static double? _parseDouble(dynamic value) {
    if (value == null) return null;
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value);
    return null;
  }

  static int? _parseInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is String) return int.tryParse(value);
    return null;
  }

  factory TindakanPivotModel.fromJson(Map<String, dynamic> json) {
    return TindakanPivotModel(
      jumlah: _parseInt(json['jumlah']) ?? 1,
      hargaSatuan: _parseDouble(json['harga_satuan']) ?? 0.0,
      diskon: _parseDouble(json['diskon']) ?? 0.0,
      subtotal: _parseDouble(json['subtotal']),
      petugasNama: json['petugas_nama'] as String? ?? '',
      keterangan: json['keterangan'] as String?,
      kunjunganKe: _parseInt(json['kunjungan_ke']),
      isFree: json['is_free'] == true || json['is_free'] == 1,
      tanggalLayanan: json['tanggal_layanan'] != null
          ? DateTime.tryParse(json['tanggal_layanan'] as String)
          : null,
      dokterId: _parseInt(json['dokter_id']),
      poliId: _parseInt(json['poli_id']),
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
      if (dokterId != null) 'dokter_id': dokterId,
      if (poliId != null) 'poli_id': poliId,
    };
  }
}
