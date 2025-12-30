import 'package:equatable/equatable.dart';
import '../../../registrasi/domain/entities/registrasi.dart';

/// Payment status enum.
enum StatusPembayaran {
  belumDicetak('belum_dicetak', 'Belum Dicetak'),
  belumDibayar('belum_dibayar', 'Belum Dibayar'),
  sudahDibayar('sudah_dibayar', 'Lunas'),
  partial('partial', 'Bayar Sebagian'),
  batal('batal', 'Batal');

  const StatusPembayaran(this.value, this.label);

  final String value;
  final String label;

  static StatusPembayaran fromString(String? value) {
    return StatusPembayaran.values.firstWhere(
      (s) => s.value == value,
      orElse: () => StatusPembayaran.belumDicetak,
    );
  }

  /// Check if this status represents a pending payment.
  bool get isPending => this == belumDibayar || this == partial;

  /// Check if this status represents a completed payment.
  bool get isPaid => this == sudahDibayar;
}

/// Tagihan (Invoice) entity.
class Tagihan extends Equatable {
  const Tagihan({
    required this.id,
    required this.noInvoice,
    required this.registrasiId,
    required this.tanggalInvoice,
    required this.totalBiaya,
    this.deposit = 0,
    required this.biayaYangHarusDibayar,
    required this.statusPembayaran,
    this.dicetakOleh,
    this.tanggalCetak,
    // Additional fields from PHP model
    this.primaryIcd,
    this.terbilang,
    this.printLocation,
    this.serverTime,
    this.computerTime,
    // Relationships
    this.items,
    this.registrasi,
    this.createdAt,
    this.updatedAt,
  });

  final int id;

  /// Invoice number
  final String noInvoice;

  /// Registration ID (foreign key)
  final int registrasiId;

  /// Invoice date
  final DateTime tanggalInvoice;

  /// Total cost
  final double totalBiaya;

  /// Deposit/down payment
  final double deposit;

  /// Amount to be paid (total - deposit)
  final double biayaYangHarusDibayar;

  /// Payment status
  final StatusPembayaran statusPembayaran;

  /// Printed by (user ID)
  final int? dicetakOleh;

  /// Print date
  final DateTime? tanggalCetak;

  // Additional fields from PHP model
  /// Primary ICD diagnosis
  final String? primaryIcd;

  /// Amount in words (terbilang)
  final String? terbilang;

  /// Print location
  final String? printLocation;

  /// Server timestamp
  final DateTime? serverTime;

  /// Computer timestamp
  final DateTime? computerTime;

  /// Invoice line items
  final List<TagihanItem>? items;

  /// Related registration
  final Registrasi? registrasi;

  final DateTime? createdAt;
  final DateTime? updatedAt;

  @override
  List<Object?> get props => [
    id,
    noInvoice,
    registrasiId,
    totalBiaya,
    statusPembayaran,
  ];

  /// Check if invoice is printed.
  bool get isPrinted => tanggalCetak != null;

  /// Get formatted total.
  String get formattedTotal {
    return 'Rp ${totalBiaya.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.')}';
  }

  /// Get formatted amount due.
  String get formattedAmountDue {
    return 'Rp ${biayaYangHarusDibayar.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.')}';
  }
}

/// Invoice line item.
class TagihanItem extends Equatable {
  const TagihanItem({
    required this.id,
    required this.tagihanId,
    required this.deskripsi,
    required this.jumlah,
    required this.hargaSatuan,
    this.diskon = 0,
    required this.subtotal,
    // Additional fields from PHP model
    this.kategoriLayananId,
    this.kodeLayanan,
    this.tanggalLayanan,
    this.urutan,
  });

  final int id;
  final int tagihanId;

  /// Item description
  final String deskripsi;

  /// Quantity
  final int jumlah;

  /// Unit price
  final double hargaSatuan;

  /// Discount
  final double diskon;

  /// Subtotal
  final double subtotal;

  // Additional fields from PHP model
  /// Service category ID
  final int? kategoriLayananId;

  /// Service code
  final String? kodeLayanan;

  /// Service date
  final DateTime? tanggalLayanan;

  /// Display order
  final int? urutan;

  @override
  List<Object?> get props => [id, tagihanId, deskripsi, subtotal];

  /// Get formatted subtotal.
  String get formattedSubtotal {
    return 'Rp ${subtotal.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.')}';
  }
}
