import 'package:homecare_mobile_app/features/registrasi/data/models/registrasi_model.dart';

import '../../domain/entities/pasien.dart';

/// Pasien model with JSON serialization.
class PasienModel extends Pasien {
  const PasienModel({
    required super.id,
    required super.mrn,
    required super.nama,
    super.alamat,
    super.telepon,
    super.tanggalLahir,
    super.jenisKelamin,
    super.createdAt,
    super.updatedAt,
    super.registrasi,
  });

  /// Create from JSON map.
  factory PasienModel.fromJson(Map<String, dynamic> json) {
    return PasienModel(
      id: json['id'] as int,
      mrn: json['mrn'] as String? ?? '',
      nama: json['nama'] as String? ?? '',
      alamat: json['alamat'] as String?,
      telepon: json['telepon'] as String?,
      tanggalLahir: json['tanggal_lahir'] != null
          ? DateTime.tryParse(json['tanggal_lahir'] as String)
          : null,
      jenisKelamin: json['jenis_kelamin'] as String?,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'] as String)
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.tryParse(json['updated_at'] as String)
          : null,
      registrasi: json['registrasi'] != null
          ? (json['registrasi'] as List)
                .map((e) => RegistrasiModel.fromJson(e as Map<String, dynamic>))
                .toList()
          : null,
    );
  }

  /// Convert to JSON map for create/update requests.
  Map<String, dynamic> toJson() {
    return {
      'mrn': mrn,
      'nama': nama,
      if (alamat != null) 'alamat': alamat,
      if (telepon != null) 'telepon': telepon,
      if (tanggalLahir != null)
        'tanggal_lahir': tanggalLahir!.toIso8601String().split('T').first,
      if (jenisKelamin != null) 'jenis_kelamin': jenisKelamin,
    };
  }

  /// Create entity from model.
  Pasien toEntity() => Pasien(
    id: id,
    mrn: mrn,
    nama: nama,
    alamat: alamat,
    telepon: telepon,
    tanggalLahir: tanggalLahir,
    jenisKelamin: jenisKelamin,
    createdAt: createdAt,
    updatedAt: updatedAt,
    registrasi: registrasi,
  );
}
