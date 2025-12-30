import 'package:equatable/equatable.dart';

/// Tindakan (Medical Procedure) entity.
class Tindakan extends Equatable {
  const Tindakan({
    required this.id,
    required this.tindakanId,
    required this.kode,
    required this.tindakanDesc,
    required this.tarif,
    this.isActive = true,
    this.pivot,
    this.createdAt,
    this.updatedAt,
  });

  final int id;

  /// Procedure ID (internal reference)
  final String tindakanId;

  /// Procedure code
  final String kode;

  /// Procedure description
  final String tindakanDesc;

  /// Base tariff/price
  final double tarif;

  /// Whether this procedure is active
  final bool isActive;

  /// Pivot data when attached to a registration
  final TindakanPivot? pivot;

  final DateTime? createdAt;
  final DateTime? updatedAt;

  @override
  List<Object?> get props => [id, kode, tindakanDesc, tarif];

  /// Get display text (code + description).
  String get displayText => '$kode - $tindakanDesc';

  /// Get formatted tariff.
  String get formattedTarif {
    return 'Rp ${tarif.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.')}';
  }
}

/// Pivot data for Tindakan-Registrasi relationship.
class TindakanPivot extends Equatable {
  const TindakanPivot({
    this.jumlah = 1,
    required this.hargaSatuan,
    this.diskon = 0,
    this.subtotal,
    required this.petugasNama,
    this.keterangan,
    this.kunjunganKe,
    this.isFree = false,
    this.tanggalLayanan,
  });

  /// Quantity
  final int jumlah;

  /// Unit price
  final double hargaSatuan;

  /// Discount amount
  final double diskon;

  /// Subtotal (calculated)
  final double? subtotal;

  /// Operator/staff name
  final String petugasNama;

  /// Additional notes
  final String? keterangan;

  /// Visit number
  final int? kunjunganKe;

  /// Whether service is free
  final bool isFree;

  /// Service date
  final DateTime? tanggalLayanan;

  @override
  List<Object?> get props => [jumlah, hargaSatuan, diskon, petugasNama, isFree];

  /// Calculate subtotal.
  double get calculatedSubtotal {
    if (isFree) return 0;
    return (hargaSatuan * jumlah) - diskon;
  }
}
