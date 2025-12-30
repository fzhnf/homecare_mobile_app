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
    this.diagnosis,
    this.rencanaDanTerapi,
    this.pemeriksaanPenunjang,
    // Fall risk assessment
    this.caraBerjalan,
    this.caraBerjalan2,
    this.menopang,
    this.risiko,
    // Nutrition assessment
    this.nutrisiBb,
    this.asupMakan,
    this.strongKids1,
    this.strongKids2,
    this.strongKids3,
    this.strongKids4,
    // Care plan
    this.kontrol,
    this.jenisPerawatan,
    this.edukasi,
    this.edukasiKet,
    this.rencUsiaLanjut,
    this.rencHmbtnMobil,
    this.rencLayananMedis,
    this.rencTergntOrg,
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
  final String? diagnosis;
  final String? rencanaDanTerapi;
  final String? pemeriksaanPenunjang;

  // Fall risk assessment (Risiko Jatuh)
  final String? caraBerjalan;
  final String? caraBerjalan2;
  final String? menopang;
  final String? risiko;

  // Nutrition assessment (Skrining Gizi)
  final String? nutrisiBb;
  final String? asupMakan;
  final String? strongKids1;
  final String? strongKids2;
  final String? strongKids3;
  final String? strongKids4;

  // Care plan (Rencana Perawatan)
  final String? kontrol;
  final String? jenisPerawatan;
  final String? edukasi;
  final String? edukasiKet;
  final String? rencUsiaLanjut;
  final String? rencHmbtnMobil;
  final String? rencLayananMedis;
  final String? rencTergntOrg;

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
