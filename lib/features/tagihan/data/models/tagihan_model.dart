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
    super.primaryIcd,
    super.terbilang,
    super.printLocation,
    super.serverTime,
    super.computerTime,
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
      // Handle String or num for financial fields
      totalBiaya: json['total_biaya'] is String
          ? double.tryParse(json['total_biaya'] as String) ?? 0.0
          : (json['total_biaya'] as num?)?.toDouble() ?? 0.0,
      deposit: json['deposit'] is String
          ? double.tryParse(json['deposit'] as String) ?? 0.0
          : (json['deposit'] as num?)?.toDouble() ?? 0.0,
      biayaYangHarusDibayar: json['biaya_yang_harus_dibayar'] is String
          ? double.tryParse(json['biaya_yang_harus_dibayar'] as String) ?? 0.0
          : (json['biaya_yang_harus_dibayar'] as num?)?.toDouble() ?? 0.0,
      statusPembayaran: StatusPembayaran.fromString(
        json['status_pembayaran'] as String?,
      ),
      // Handle String or Int for dicetak_oleh
      dicetakOleh: json['dicetak_oleh'] is String
          ? int.tryParse(json['dicetak_oleh'] as String)
          : json['dicetak_oleh'] as int?,
      tanggalCetak: json['tanggal_cetak'] != null
          ? DateTime.tryParse(json['tanggal_cetak'] as String)
          : null,
      // Additional fields from PHP model
      primaryIcd: json['primary_icd'] as String?,
      terbilang: json['terbilang'] as String?,
      printLocation: json['print_location'] as String?,
      serverTime: json['server_time'] != null
          ? DateTime.tryParse(json['server_time'] as String)
          : null,
      computerTime: json['computer_time'] != null
          ? DateTime.tryParse(json['computer_time'] as String)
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
    required super.deskripsi,
    required super.jumlah,
    required super.hargaSatuan,
    super.diskon = 0,
    required super.subtotal,
    super.kategoriLayananId,
    super.kodeLayanan,
    super.tanggalLayanan,
    super.urutan,
  });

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

  factory TagihanItemModel.fromJson(Map<String, dynamic> json) {
    return TagihanItemModel(
      id: json['id'] as int,
      tagihanId: _parseInt(json['tagihan_id']) ?? 0,
      // Support both 'deskripsi' (PHP field name) and 'nama' (legacy)
      deskripsi: json['deskripsi'] as String? ?? json['nama'] as String? ?? '',
      jumlah: _parseInt(json['jumlah']) ?? 1,
      hargaSatuan: _parseDouble(json['harga_satuan']) ?? 0.0,
      diskon: _parseDouble(json['diskon']) ?? 0.0,
      subtotal: _parseDouble(json['subtotal']) ?? 0.0,
      // Additional fields from PHP model
      kategoriLayananId: _parseInt(json['kategori_layanan_id']),
      kodeLayanan: json['kode_layanan'] as String?,
      tanggalLayanan: json['tanggal_layanan'] != null
          ? DateTime.tryParse(json['tanggal_layanan'] as String)
          : null,
      urutan: _parseInt(json['urutan']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'tagihan_id': tagihanId,
      'deskripsi': deskripsi,
      'jumlah': jumlah,
      'harga_satuan': hargaSatuan,
      'diskon': diskon,
      'subtotal': subtotal,
      if (kategoriLayananId != null) 'kategori_layanan_id': kategoriLayananId,
      if (kodeLayanan != null) 'kode_layanan': kodeLayanan,
      if (tanggalLayanan != null)
        'tanggal_layanan': tanggalLayanan!.toIso8601String().split('T').first,
      if (urutan != null) 'urutan': urutan,
    };
  }
}
