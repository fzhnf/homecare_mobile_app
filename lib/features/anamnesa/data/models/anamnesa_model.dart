import '../../domain/entities/anamnesa.dart';

/// Anamnesa model with JSON serialization.
class AnamnesaModel extends Anamnesa {
  const AnamnesaModel({
    required super.id,
    super.registrasiId,
    super.keluhan,
    super.tekananDarah,
    super.suhu,
    super.nadi,
    super.pernapasan,
    super.beratBadan,
    super.tinggiBadan,
    super.imt,
    super.lingkarKepala,
    super.alatBantu,
    super.prothesa,
    super.cacatTubuh,
    super.adl,
    super.resikoJatuh,
    super.riwayat,
    super.riwayatAlergi,
    super.jalanNafas,
    super.polaNafas,
    super.hipertermia,
    super.nyeriKronik,
    super.nyeriAkut,
    super.mual,
    super.gangguanPerfusi,
    super.gangguanCairan,
    super.lainnya,
    super.pemeriksaanFisik,
    super.rencanaDanTerapi,
    super.pemeriksaanPenunjang,
    super.tanggal,
    super.poliId,
    super.dokterId,
    super.createdAt,
    super.updatedAt,
  });

  /// Create from JSON map.
  factory AnamnesaModel.fromJson(Map<String, dynamic> json) {
    return AnamnesaModel(
      id: json['id'] as int,
      registrasiId: json['registrasi_id'] as int?,
      keluhan: json['keluhan'] as String?,
      tekananDarah: json['tekanan_darah'] as String?,
      suhu: json['suhu'] as String?,
      nadi: json['nadi'] as String?,
      pernapasan: json['pernapasan'] as String?,
      beratBadan: json['berat_badan'] as String?,
      tinggiBadan: json['tinggi_badan'] as String?,
      imt: json['imt'] as String?,
      lingkarKepala: json['lingkar_kepala'] as String?,
      alatBantu: json['alat_bantu'] as String?,
      prothesa: json['prothesa'] as String?,
      cacatTubuh: json['cacat_tubuh'] as String?,
      adl: json['adl'] as String?,
      resikoJatuh: json['resiko_jatuh'] as String?,
      riwayat: json['riwayat'] as String?,
      riwayatAlergi: json['riwayat_alergi'] as String?,
      jalanNafas: json['jalan_nafas'] as String?,
      polaNafas: json['pola_nafas'] as String?,
      hipertermia: json['hipertermia'] == true || json['hipertermia'] == 1,
      nyeriKronik: json['nyeri_kronik'] == true || json['nyeri_kronik'] == 1,
      nyeriAkut: json['nyeri_akut'] == true || json['nyeri_akut'] == 1,
      mual: json['mual'] == true || json['mual'] == 1,
      gangguanPerfusi:
          json['gangguan_perfusi'] == true || json['gangguan_perfusi'] == 1,
      gangguanCairan:
          json['gangguan_cairan'] == true || json['gangguan_cairan'] == 1,
      lainnya: json['lainnya'] as String?,
      pemeriksaanFisik: json['pemeriksaan_fisik'] as String?,
      rencanaDanTerapi: json['rencana_dan_terapi'] as String?,
      pemeriksaanPenunjang: json['pemeriksaan_penunjang'] as String?,
      tanggal: json['tanggal'] != null
          ? DateTime.tryParse(json['tanggal'] as String)
          : null,
      poliId: json['poli_id'] as int?,
      dokterId: json['dokter_id'] as int?,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'] as String)
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.tryParse(json['updated_at'] as String)
          : null,
    );
  }

  /// Convert to JSON map for create/update.
  Map<String, dynamic> toJson() {
    return {
      if (registrasiId != null) 'registrasi_id': registrasiId,
      if (keluhan != null) 'keluhan': keluhan,
      if (tekananDarah != null) 'tekanan_darah': tekananDarah,
      if (suhu != null) 'suhu': suhu,
      if (nadi != null) 'nadi': nadi,
      if (pernapasan != null) 'pernapasan': pernapasan,
      if (beratBadan != null) 'berat_badan': beratBadan,
      if (tinggiBadan != null) 'tinggi_badan': tinggiBadan,
      if (imt != null) 'imt': imt,
      if (riwayat != null) 'riwayat': riwayat,
      if (riwayatAlergi != null) 'riwayat_alergi': riwayatAlergi,
      if (pemeriksaanFisik != null) 'pemeriksaan_fisik': pemeriksaanFisik,
      if (rencanaDanTerapi != null) 'rencana_dan_terapi': rencanaDanTerapi,
      'hipertermia': hipertermia == true ? 1 : 0,
      'nyeri_kronik': nyeriKronik == true ? 1 : 0,
      'nyeri_akut': nyeriAkut == true ? 1 : 0,
      'mual': mual == true ? 1 : 0,
      'gangguan_perfusi': gangguanPerfusi == true ? 1 : 0,
      'gangguan_cairan': gangguanCairan == true ? 1 : 0,
    };
  }
}
