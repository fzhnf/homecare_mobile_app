import 'package:equatable/equatable.dart';
import '../../../pasien/domain/entities/pasien.dart';
import '../../../anamnesa/domain/entities/anamnesa.dart';
import '../../../icd/domain/entities/icd.dart';
import '../../../tindakan/domain/entities/tindakan.dart';
import '../../../tagihan/domain/entities/tagihan.dart';

/// Registration status enum.
enum RegistrasiStatus {
  perluPersetujuan('perlu_persetujuan', 'Perlu Persetujuan'),
  belumDiisi('belum_diisi', 'Belum Diisi'),
  belumDibuatTagihan('belum_dibuat_tagihan', 'Siap Billing'),
  selesai('selesai', 'Selesai'),
  batal('batal', 'Batal');

  const RegistrasiStatus(this.value, this.label);

  final String value;
  final String label;

  static RegistrasiStatus fromString(String? value) {
    return RegistrasiStatus.values.firstWhere(
      (s) => s.value == value,
      orElse: () => RegistrasiStatus.belumDiisi,
    );
  }
}

/// Registrasi (Registration/Visit) entity.
class Registrasi extends Equatable {
  const Registrasi({
    required this.id,
    required this.noReg,
    required this.pasienId,
    required this.tglJamReg,
    required this.jenisKunjungan,
    this.tipePasien,
    this.penanggungNama,
    this.penanggungNoPegawai,
    this.penanggungAlamat,
    this.penanggungTelepon,
    this.penanggungId,
    this.eselon,
    required this.status,
    this.filePersetujuan,
    this.asalPasien,
    this.dokterId,
    this.isCash,
    this.isPribadi,
    this.kodePoli,
    this.noUrut,
    this.pagiSore,
    this.pasienBaru,
    // Relationships
    this.pasien,
    this.anamnesa,
    this.icdList,
    this.tindakanList,
    this.tagihan,
    this.readyForBilling,
    this.createdAt,
    this.updatedAt,
  });

  final int id;

  /// Registration number
  final String noReg;

  /// Patient ID (foreign key)
  final int pasienId;

  /// Registration date and time
  final DateTime tglJamReg;

  /// Visit type (e.g., "Home Care", "Rawat Jalan")
  final String jenisKunjungan;

  /// Patient type (e.g., "Karyawan", "Keluarga")
  final String? tipePasien;

  /// Guarantor name
  final String? penanggungNama;

  /// Guarantor employee number
  final String? penanggungNoPegawai;

  /// Guarantor address
  final String? penanggungAlamat;

  /// Guarantor phone
  final String? penanggungTelepon;

  /// Guarantor ID
  final String? penanggungId;

  /// Echelon level
  final String? eselon;

  /// Registration status
  final RegistrasiStatus status;

  /// Consent form file path
  final String? filePersetujuan;

  /// Patient origin
  final String? asalPasien;

  /// Doctor ID
  final int? dokterId;

  /// Cash payment flag
  final bool? isCash;

  /// Private patient flag
  final bool? isPribadi;

  /// Poli code
  final String? kodePoli;

  /// Queue number
  final int? noUrut;

  /// Morning/afternoon shift
  final String? pagiSore;

  /// New patient flag
  final bool? pasienBaru;

  // Relationships
  final Pasien? pasien;
  final Anamnesa? anamnesa;
  final List<Icd>? icdList;
  final List<Tindakan>? tindakanList;
  final Tagihan? tagihan;

  /// Ready for billing status from API (optional, can be computed locally too)
  final bool? readyForBilling;

  final DateTime? createdAt;
  final DateTime? updatedAt;

  @override
  List<Object?> get props => [id, noReg, pasienId, tglJamReg, status];

  /// Check if consent form is uploaded.
  bool get hasConsentForm =>
      filePersetujuan != null && filePersetujuan!.isNotEmpty;

  /// Check if anamnesa is filled.
  bool get hasAnamnesa => anamnesa != null;

  /// Check if ICD diagnosis is added.
  bool get hasIcd => icdList != null && icdList!.isNotEmpty;

  /// Check if primary ICD is set.
  bool get hasPrimaryIcd {
    if (icdList == null || icdList!.isEmpty) return false;
    return icdList!.any((icd) => icd.pivot?.isPrimary == true);
  }

  /// Check if tindakan (procedures) are added.
  bool get hasTindakan => tindakanList != null && tindakanList!.isNotEmpty;

  /// Check if ready for billing.
  bool get isReadyForBilling {
    if (readyForBilling != null) return readyForBilling!;
    if (status == RegistrasiStatus.selesai ||
        status == RegistrasiStatus.batal) {
      return false;
    }
    return hasConsentForm && hasAnamnesa && hasPrimaryIcd && hasTindakan;
  }

  /// Get billing requirements checklist.
  List<BillingRequirement> get billingRequirements => [
    BillingRequirement(name: 'Form Persetujuan', isComplete: hasConsentForm),
    BillingRequirement(name: 'Anamnesa', isComplete: hasAnamnesa),
    BillingRequirement(
      name: 'ICD (Diagnosis Primer)',
      isComplete: hasPrimaryIcd,
    ),
    BillingRequirement(name: 'Tindakan', isComplete: hasTindakan),
  ];

  /// Count completed billing requirements.
  int get completedRequirementsCount {
    return billingRequirements.where((r) => r.isComplete).length;
  }
}

/// Billing requirement item for checklist display.
class BillingRequirement {
  const BillingRequirement({required this.name, required this.isComplete});

  final String name;
  final bool isComplete;
}
