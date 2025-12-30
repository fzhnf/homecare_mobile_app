import '../../domain/entities/tagihan.dart';
import '../../../registrasi/data/models/registrasi_model.dart';

/// Tagihan model with JSON serialization.
class TagihanModel extends Tagihan {
  const TagihanModel({
    required super.id,
    required super.noInvoice,
    required super.registrasiId,
    required super.tanggalInvoice,
    required super.totalBiaya,
    super.deposit = 0,
    required super.biayaYangHarusDibayar,
    required super.statusPembayaran,
    super.dicetakOleh,
    super.tanggalCetak,
    super.items,
    super.registrasi,
    super.createdAt,
    super.updatedAt,
  });

  /// Create from JSON map.
  factory TagihanModel.fromJson(Map<String, dynamic> json) {
    return TagihanModel(
      id: json['id'] as int,
      noInvoice: json['no_invoice'] as String? ?? '',
      registrasiId: json['registrasi_id'] as int,
      tanggalInvoice:
          DateTime.tryParse(json['tanggal_invoice'] as String? ?? '') ??
          DateTime.now(),
      totalBiaya: (json['total_biaya'] as num?)?.toDouble() ?? 0.0,
      deposit: (json['deposit'] as num?)?.toDouble() ?? 0.0,
      biayaYangHarusDibayar:
          (json['biaya_yang_harus_dibayar'] as num?)?.toDouble() ?? 0.0,
      statusPembayaran: StatusPembayaran.fromString(
        json['status_pembayaran'] as String?,
      ),
      dicetakOleh: json['dicetak_oleh'] as String?,
      tanggalCetak: json['tanggal_cetak'] != null
          ? DateTime.tryParse(json['tanggal_cetak'] as String)
          : null,
      items: json['items'] != null
          ? (json['items'] as List<dynamic>)
                .map(
                  (e) => TagihanItemModel.fromJson(e as Map<String, dynamic>),
                )
                .toList()
          : null,
      registrasi: json['registrasi'] != null
          ? RegistrasiModel.fromJson(json['registrasi'] as Map<String, dynamic>)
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
      'no_invoice': noInvoice,
      'registrasi_id': registrasiId,
      'total_biaya': totalBiaya,
      'status_pembayaran': statusPembayaran.value,
    };
  }
}

/// TagihanItem model with JSON serialization.
class TagihanItemModel extends TagihanItem {
  const TagihanItemModel({
    required super.id,
    required super.tagihanId,
    required super.tindakanId,
    required super.nama,
    required super.jumlah,
    required super.hargaSatuan,
    super.diskon = 0,
    required super.subtotal,
  });

  factory TagihanItemModel.fromJson(Map<String, dynamic> json) {
    return TagihanItemModel(
      id: json['id'] as int,
      tagihanId: json['tagihan_id'] as int,
      tindakanId: json['tindakan_id'] as int,
      nama: json['nama'] as String? ?? '',
      jumlah: json['jumlah'] as int? ?? 1,
      hargaSatuan: (json['harga_satuan'] as num?)?.toDouble() ?? 0.0,
      diskon: (json['diskon'] as num?)?.toDouble() ?? 0.0,
      subtotal: (json['subtotal'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'tagihan_id': tagihanId,
      'tindakan_id': tindakanId,
      'nama': nama,
      'jumlah': jumlah,
      'harga_satuan': hargaSatuan,
      'diskon': diskon,
      'subtotal': subtotal,
    };
  }
}
