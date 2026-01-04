import 'package:equatable/equatable.dart';
import 'package:homecare_mobile_app/features/registrasi/domain/entities/registrasi.dart';

/// Pasien (Patient) entity.
class Pasien extends Equatable {
  const Pasien({
    required this.id,
    required this.mrn,
    required this.nama,
    this.alamat,
    this.telepon,
    this.tanggalLahir,
    this.jenisKelamin,
    this.createdAt,
    this.updatedAt,
    this.registrasi,
  });

  final int id;

  /// Medical Record Number
  final String mrn;

  /// Patient name
  final String nama;

  /// Address
  final String? alamat;

  /// Phone number
  final String? telepon;

  /// Date of birth
  final DateTime? tanggalLahir;

  /// Gender: 'L' (Laki-laki/Male) or 'P' (Perempuan/Female)
  final String? jenisKelamin;

  final DateTime? createdAt;
  final DateTime? updatedAt;
  final List<Registrasi>? registrasi;

  @override
  List<Object?> get props => [
    id,
    mrn,
    nama,
    alamat,
    telepon,
    tanggalLahir,
    jenisKelamin,
    registrasi,
  ];

  /// Get gender display text.
  String get genderDisplay {
    switch (jenisKelamin) {
      case 'L':
        return 'Laki-laki';
      case 'P':
        return 'Perempuan';
      default:
        return '-';
    }
  }

  /// Get age in years.
  int? get age {
    if (tanggalLahir == null) return null;
    final now = DateTime.now();
    int years = now.year - tanggalLahir!.year;
    if (now.month < tanggalLahir!.month ||
        (now.month == tanggalLahir!.month && now.day < tanggalLahir!.day)) {
      years--;
    }
    return years;
  }
}
