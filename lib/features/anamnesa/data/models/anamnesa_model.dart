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
    super.diagnosis,
    super.rencanaDanTerapi,
    super.pemeriksaanPenunjang,
    super.caraBerjalan,
    super.caraBerjalan2,
    super.menopang,
    super.risiko,
    super.nutrisiBb,
    super.asupMakan,
    super.strongKids1,
    super.strongKids2,
    super.strongKids3,
    super.strongKids4,
    super.kontrol,
    super.jenisPerawatan,
    super.edukasi,
    super.edukasiKet,
    super.rencUsiaLanjut,
    super.rencHmbtnMobil,
    super.rencLayananMedis,
    super.rencTergntOrg,
    super.tanggal,
    super.poliId,
    super.dokterId,
    super.createdAt,
    super.updatedAt,
  });

  /// Helper to convert values that may be String, num, or null to String?
  static String? _toString(dynamic value) {
    if (value == null) return null;
    if (value is String) return value;
    return value.toString();
  }

  /// Helper to parse int from dynamic (may be String or int)
  static int? _parseInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is String) return int.tryParse(value);
    return null;
  }

  /// Create from JSON map.
  factory AnamnesaModel.fromJson(Map<String, dynamic> json) {
    return AnamnesaModel(
      id: json['id'] as int,
      registrasiId: _parseInt(json['registrasi_id']),
      keluhan: json['keluhan'] as String?,
      tekananDarah: json['tekanan_darah'] as String?,
      suhu: _toString(json['suhu']),
      nadi: _toString(json['nadi']),
      pernapasan: _toString(json['pernapasan']),
      beratBadan: _toString(json['berat_badan']),
      tinggiBadan: _toString(json['tinggi_badan']),
      imt: _toString(json['imt']),
      lingkarKepala: _toString(json['lingkar_kepala']),
      alatBantu: json['alat_bantu'] as String?,
      prothesa: json['prothesa'] as String?,
      cacatTubuh: json['cacat_tubuh'] as String?,
      adl: _toString(json['adl']),
      resikoJatuh: _toString(json['resiko_jatuh']),
      riwayat: json['riwayat'] as String?,
      riwayatAlergi: _toString(json['riwayat_alergi']),
      jalanNafas: _toString(json['jalan_nafas']),
      polaNafas: _toString(json['pola_nafas']),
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
      diagnosis: json['diagnosis'] as String?,
      rencanaDanTerapi: json['rencana_dan_terapi'] as String?,
      pemeriksaanPenunjang: json['pemeriksaan_penunjang'] as String?,
      // Fall risk assessment
      caraBerjalan: _toString(json['cara_berjalan']),
      caraBerjalan2: _toString(json['cara_berjalan2']),
      menopang: _toString(json['menopang']),
      risiko: json['risiko'] as String?,
      // Nutrition assessment
      nutrisiBb: json['nutrisi_bb'] as String?,
      asupMakan: json['asup_makan'] as String?,
      strongKids1: _toString(json['strong_kids1']),
      strongKids2: _toString(json['strong_kids2']),
      strongKids3: _toString(json['strong_kids3']),
      strongKids4: _toString(json['strong_kids4']),
      // Care plan
      kontrol: json['kontrol'] as String?,
      jenisPerawatan: json['jenis_perawatan'] as String?,
      edukasi: _toString(json['edukasi']),
      edukasiKet: json['edukasi_ket'] as String?,
      rencUsiaLanjut: _toString(json['renc_usia_lanjut']),
      rencHmbtnMobil: _toString(json['renc_hmbtn_mobil']),
      rencLayananMedis: _toString(json['renc_layanan_medis']),
      rencTergntOrg: _toString(json['renc_tergnt_org']),
      tanggal: json['tanggal'] != null
          ? DateTime.tryParse(json['tanggal'] as String)
          : null,
      poliId: _parseInt(json['poli_id']),
      dokterId: _parseInt(json['dokter_id']),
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
      if (lingkarKepala != null) 'lingkar_kepala': lingkarKepala,
      if (alatBantu != null) 'alat_bantu': alatBantu,
      if (prothesa != null) 'prothesa': prothesa,
      if (cacatTubuh != null) 'cacat_tubuh': cacatTubuh,
      if (adl != null) 'adl': adl,
      if (resikoJatuh != null) 'resiko_jatuh': resikoJatuh,
      if (riwayat != null) 'riwayat': riwayat,
      if (riwayatAlergi != null) 'riwayat_alergi': riwayatAlergi,
      if (jalanNafas != null) 'jalan_nafas': jalanNafas,
      if (polaNafas != null) 'pola_nafas': polaNafas,
      if (pemeriksaanFisik != null) 'pemeriksaan_fisik': pemeriksaanFisik,
      if (diagnosis != null) 'diagnosis': diagnosis,
      if (rencanaDanTerapi != null) 'rencana_dan_terapi': rencanaDanTerapi,
      if (pemeriksaanPenunjang != null)
        'pemeriksaan_penunjang': pemeriksaanPenunjang,
      'hipertermia': hipertermia == true ? 1 : 0,
      'nyeri_kronik': nyeriKronik == true ? 1 : 0,
      'nyeri_akut': nyeriAkut == true ? 1 : 0,
      'mual': mual == true ? 1 : 0,
      'gangguan_perfusi': gangguanPerfusi == true ? 1 : 0,
      'gangguan_cairan': gangguanCairan == true ? 1 : 0,
      if (lainnya != null) 'lainnya': lainnya,
      // Fall risk assessment
      if (caraBerjalan != null) 'cara_berjalan': caraBerjalan,
      if (caraBerjalan2 != null) 'cara_berjalan2': caraBerjalan2,
      if (menopang != null) 'menopang': menopang,
      if (risiko != null) 'risiko': risiko,
      // Nutrition assessment
      if (nutrisiBb != null) 'nutrisi_bb': nutrisiBb,
      if (asupMakan != null) 'asup_makan': asupMakan,
      if (strongKids1 != null) 'strong_kids1': strongKids1,
      if (strongKids2 != null) 'strong_kids2': strongKids2,
      if (strongKids3 != null) 'strong_kids3': strongKids3,
      if (strongKids4 != null) 'strong_kids4': strongKids4,
      // Care plan
      if (kontrol != null) 'kontrol': kontrol,
      if (jenisPerawatan != null) 'jenis_perawatan': jenisPerawatan,
      if (edukasi != null) 'edukasi': edukasi,
      if (edukasiKet != null) 'edukasi_ket': edukasiKet,
      if (rencUsiaLanjut != null) 'renc_usia_lanjut': rencUsiaLanjut,
      if (rencHmbtnMobil != null) 'renc_hmbtn_mobil': rencHmbtnMobil,
      if (rencLayananMedis != null) 'renc_layanan_medis': rencLayananMedis,
      if (rencTergntOrg != null) 'renc_tergnt_org': rencTergntOrg,
      if (tanggal != null) 'tanggal': tanggal!.toIso8601String(),
    };
  }
}
