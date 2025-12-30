import 'package:equatable/equatable.dart';

/// ICD (International Classification of Diseases) entity.
class Icd extends Equatable {
  const Icd({
    required this.id,
    required this.kode,
    required this.nama,
    this.katIcd,
    this.isActive = true,
    this.pivot,
    this.createdAt,
    this.updatedAt,
  });

  final int id;

  /// ICD code (e.g., "A00.0")
  final String kode;

  /// Disease name
  final String nama;

  /// ICD category
  final String? katIcd;

  /// Whether this ICD is active
  final bool isActive;

  /// Pivot data when attached to a registration
  final IcdPivot? pivot;

  final DateTime? createdAt;
  final DateTime? updatedAt;

  @override
  List<Object?> get props => [id, kode, nama];

  /// Get display text (code + name).
  String get displayText => '$kode - $nama';
}

/// Pivot data for ICD-Registrasi relationship.
class IcdPivot extends Equatable {
  const IcdPivot({this.isPrimary = false, this.kasus});

  /// Whether this is the primary diagnosis
  final bool isPrimary;

  /// Case type (e.g., "Baru", "Lama")
  final String? kasus;

  @override
  List<Object?> get props => [isPrimary, kasus];
}
