import 'package:equatable/equatable.dart';

/// Anamnesa (Medical History) entity.
class Anamnesa extends Equatable {
  const Anamnesa({
    required this.id,
    this.registrasiId,
    this.keluhan,
    this.tekananDarah,
    this.suhu,
    this.nadi,
    this.pernapasan,
    this.beratBadan,
    this.tinggiBadan,
    this.imt,
    this.lingkarKepala,
    this.alatBantu,
    this.prothesa,
    this.cacatTubuh,
    this.adl,
    this.resikoJatuh,
    this.riwayat,
    this.riwayatAlergi,
    this.jalanNafas,
    this.polaNafas,
    this.hipertermia,
    this.nyeriKronik,
    this.nyeriAkut,
    this.mual,
    this.gangguanPerfusi,
    this.gangguanCairan,
    this.lainnya,
    this.pemeriksaanFisik,
    this.rencanaDanTerapi,
    this.pemeriksaanPenunjang,
    this.tanggal,
    this.poliId,
    this.dokterId,
    this.createdAt,
    this.updatedAt,
  });

  final int id;
  final int? registrasiId;

  // Chief complaint
  final String? keluhan;

  // Vital signs
  final String? tekananDarah;
  final String? suhu;
  final String? nadi;
  final String? pernapasan;

  // Physical measurements
  final String? beratBadan;
  final String? tinggiBadan;
  final String? imt;
  final String? lingkarKepala;

  // Aids and protheses
  final String? alatBantu;
  final String? prothesa;
  final String? cacatTubuh;

  // Functional status
  final String? adl;
  final String? resikoJatuh;

  // Medical history
  final String? riwayat;
  final String? riwayatAlergi;

  // Respiratory assessment
  final String? jalanNafas;
  final String? polaNafas;

  // Conditions
  final bool? hipertermia;
  final bool? nyeriKronik;
  final bool? nyeriAkut;
  final bool? mual;
  final bool? gangguanPerfusi;
  final bool? gangguanCairan;
  final String? lainnya;

  // Clinical notes
  final String? pemeriksaanFisik;
  final String? rencanaDanTerapi;
  final String? pemeriksaanPenunjang;

  // References
  final DateTime? tanggal;
  final int? poliId;
  final int? dokterId;

  final DateTime? createdAt;
  final DateTime? updatedAt;

  @override
  List<Object?> get props => [id, registrasiId, keluhan, tekananDarah];

  /// Check if vital signs are filled.
  bool get hasVitalSigns {
    return tekananDarah != null ||
        suhu != null ||
        nadi != null ||
        pernapasan != null;
  }

  /// Check if physical measurements are filled.
  bool get hasPhysicalMeasurements {
    return beratBadan != null || tinggiBadan != null;
  }

  /// Get formatted vital signs summary.
  String get vitalSignsSummary {
    final parts = <String>[];
    if (tekananDarah != null) parts.add('TD: $tekananDarah');
    if (suhu != null) parts.add('S: $suhu°C');
    if (nadi != null) parts.add('N: $nadi x/m');
    if (pernapasan != null) parts.add('RR: $pernapasan x/m');
    return parts.isEmpty ? '-' : parts.join(' | ');
  }
}
