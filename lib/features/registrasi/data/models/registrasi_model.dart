import '../../domain/entities/registrasi.dart';
import '../../../pasien/data/models/pasien_model.dart';
import '../../../anamnesa/data/models/anamnesa_model.dart';
import '../../../icd/data/models/icd_model.dart';
import '../../../tindakan/data/models/tindakan_model.dart';
import '../../../tagihan/data/models/tagihan_model.dart';

/// Registrasi model with JSON serialization.
class RegistrasiModel extends Registrasi {
  const RegistrasiModel({
    required super.id,
    required super.noReg,
    required super.pasienId,
    required super.tglJamReg,
    required super.jenisKunjungan,
    super.tipePasien,
    super.penanggungNama,
    super.penanggungNoPegawai,
    super.penanggungAlamat,
    super.penanggungTelepon,
    super.penanggungId,
    super.eselon,
    required super.status,
    super.filePersetujuan,
    super.asalPasien,
    super.dokterId,
    super.isCash,
    super.isPribadi,
    super.kodePoli,
    super.noUrut,
    super.pagiSore,
    super.pasienBaru,
    // Relationships
    super.pasien,
    super.anamnesa,
    super.icdList,
    super.tindakanList,
    super.tagihan,
    super.readyForBilling,
    super.createdAt,
    super.updatedAt,
  });

  /// Create from JSON map.
  factory RegistrasiModel.fromJson(Map<String, dynamic> json) {
    return RegistrasiModel(
      id: json['id'] as int,
      noReg: json['no_reg'] as String? ?? '',
      pasienId: json['pasien_id'] as int,
      tglJamReg:
          DateTime.tryParse(json['tgl_jam_reg'] as String? ?? '') ??
          DateTime.now(),
      jenisKunjungan: json['jenis_kunjungan'] as String? ?? '',
      tipePasien: json['tipe_pasien'] as String?,
      penanggungNama: json['penanggung_nama'] as String?,
      penanggungNoPegawai: json['penanggung_no_pegawai'] as String?,
      penanggungAlamat: json['penanggung_alamat'] as String?,
      penanggungTelepon: json['penanggung_telepon'] as String?,
      penanggungId: json['penanggung_id'] as String?,
      eselon: json['eselon'] as String?,
      status: RegistrasiStatus.fromString(json['status'] as String?),
      filePersetujuan: json['file_persetujuan'] as String?,
      asalPasien: json['asal_pasien'] as String?,
      // Handle potential String or Int for IDs
      dokterId: json['dokter_id'] is String
          ? int.tryParse(json['dokter_id'] as String)
          : json['dokter_id'] as int?,
      // Handle potential String '1'/'0', int 1/0, or boolean
      isCash:
          json['is_cash'] == true ||
          json['is_cash'] == 1 ||
          json['is_cash'] == '1',
      isPribadi:
          json['is_pribadi'] == true ||
          json['is_pribadi'] == 1 ||
          json['is_pribadi'] == '1',
      kodePoli: json['kode_poli'] as String?,
      // Handle potential String or Int for no_urut
      noUrut: json['no_urut'] is String
          ? int.tryParse(json['no_urut'] as String)
          : json['no_urut'] as int?,
      pagiSore: json['pagi_sore'] as String?,
      pasienBaru:
          json['pasien_baru'] == true ||
          json['pasien_baru'] == 1 ||
          json['pasien_baru'] == '1',
      // Relationships
      pasien: json['pasien'] != null
          ? PasienModel.fromJson(json['pasien'] as Map<String, dynamic>)
          : null,
      anamnesa: json['anamnesa'] != null
          ? AnamnesaModel.fromJson(json['anamnesa'] as Map<String, dynamic>)
          : null,
      icdList: json['icds'] != null
          ? (json['icds'] as List<dynamic>)
                .map((e) => IcdModel.fromJson(e as Map<String, dynamic>))
                .toList()
          : (json['icd'] != null
                ? (json['icd'] as List<dynamic>)
                      .map((e) => IcdModel.fromJson(e as Map<String, dynamic>))
                      .toList()
                : null),
      tindakanList: json['tindakans'] != null
          ? (json['tindakans'] as List<dynamic>)
                .map((e) => TindakanModel.fromJson(e as Map<String, dynamic>))
                .toList()
          : (json['tindakan'] != null
                ? (json['tindakan'] as List<dynamic>)
                      .map(
                        (e) =>
                            TindakanModel.fromJson(e as Map<String, dynamic>),
                      )
                      .toList()
                : null),
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'] as String)
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.tryParse(json['updated_at'] as String)
          : null,
      tagihan: json['tagihan'] != null
          ? TagihanModel.fromJson(json['tagihan'] as Map<String, dynamic>)
          : null,
      readyForBilling: json['ready_for_billing'] as bool?,
    );
  }

  /// Convert to JSON map for create/update.
  Map<String, dynamic> toJson() {
    return {
      'pasien_id': pasienId,
      'jenis_kunjungan': jenisKunjungan,
      if (tipePasien != null) 'tipe_pasien': tipePasien,
      if (penanggungNama != null) 'penanggung_nama': penanggungNama,
      if (penanggungNoPegawai != null)
        'penanggung_no_pegawai': penanggungNoPegawai,
      if (penanggungAlamat != null) 'penanggung_alamat': penanggungAlamat,
      if (penanggungTelepon != null) 'penanggung_telepon': penanggungTelepon,
      if (penanggungId != null) 'penanggung_id': penanggungId,
      if (eselon != null) 'eselon': eselon,
      // Additional fields
      if (asalPasien != null) 'asal_pasien': asalPasien,
      if (dokterId != null) 'dokter_id': dokterId,
      if (isCash != null) 'is_cash': isCash! ? 1 : 0,
      if (isPribadi != null) 'is_pribadi': isPribadi! ? 1 : 0,
      if (kodePoli != null) 'kode_poli': kodePoli,
      if (noUrut != null) 'no_urut': noUrut,
      if (pagiSore != null) 'pagi_sore': pagiSore,
      if (pasienBaru != null) 'pasien_baru': pasienBaru! ? 1 : 0,
    };
  }
}
