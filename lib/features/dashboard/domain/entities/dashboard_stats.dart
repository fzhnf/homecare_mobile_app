import 'package:equatable/equatable.dart';

/// Safely parse a numeric value that might come as string or number.
double? _parseDouble(dynamic value) {
  if (value == null) return null;
  if (value is num) return value.toDouble();
  if (value is String) return double.tryParse(value);
  return null;
}

int? _parseInt(dynamic value) {
  if (value == null) return null;
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value);
  return null;
}

/// Dashboard statistics data.
class DashboardStats extends Equatable {
  const DashboardStats({
    required this.totalPasien,
    required this.registrasiHariIni,
    required this.perluDilengkapi,
    required this.siapBilling,
    this.perluPersetujuan,
    this.registrasiBulanIni,
    this.totalTagihanPending,
    this.nilaiTagihanPending,
    this.recentRegistrations,
    this.registrationTrend,
    this.statusDistribution,
    this.tagihanStats,
    this.recentPendingTagihan,
  });

  final int totalPasien;
  final int registrasiHariIni;
  final int perluDilengkapi;
  final int siapBilling;
  final int? perluPersetujuan;
  final int? registrasiBulanIni;
  final int? totalTagihanPending;
  final double? nilaiTagihanPending;
  final List<RecentRegistration>? recentRegistrations;
  final List<TrendData>? registrationTrend;
  final List<StatusData>? statusDistribution;
  final TagihanStats? tagihanStats;
  final List<PendingTagihan>? recentPendingTagihan;

  @override
  List<Object?> get props => [
    totalPasien,
    registrasiHariIni,
    perluDilengkapi,
    siapBilling,
    perluPersetujuan,
  ];

  factory DashboardStats.empty() => const DashboardStats(
    totalPasien: 0,
    registrasiHariIni: 0,
    perluDilengkapi: 0,
    siapBilling: 0,
  );

  factory DashboardStats.fromJson(Map<String, dynamic> json) {
    final stats = json['stats'] as Map<String, dynamic>? ?? {};

    return DashboardStats(
      totalPasien: _parseInt(stats['total_pasien']) ?? 0,
      registrasiHariIni: _parseInt(stats['registrasi_hari_ini']) ?? 0,
      perluDilengkapi: _parseInt(stats['perlu_dilengkapi']) ?? 0,
      siapBilling: _parseInt(stats['siap_billing']) ?? 0,
      perluPersetujuan: _parseInt(stats['perlu_persetujuan']),
      registrasiBulanIni: _parseInt(stats['registrasi_bulan_ini']),
      totalTagihanPending: _parseInt(stats['total_tagihan_pending']),
      nilaiTagihanPending: _parseDouble(stats['nilai_tagihan_pending']),
      registrationTrend: json['registrationTrend'] != null
          ? (json['registrationTrend'] as List<dynamic>)
                .map((e) => TrendData.fromJson(e as Map<String, dynamic>))
                .toList()
          : null,
      statusDistribution: json['statusDistribution'] != null
          ? (json['statusDistribution'] as List<dynamic>)
                .map((e) => StatusData.fromJson(e as Map<String, dynamic>))
                .toList()
          : null,
      tagihanStats: json['tagihanStats'] != null
          ? TagihanStats.fromJson(json['tagihanStats'] as Map<String, dynamic>)
          : null,
      recentPendingTagihan: json['recentPendingTagihan'] != null
          ? (json['recentPendingTagihan'] as List<dynamic>)
                .map((e) => PendingTagihan.fromJson(e as Map<String, dynamic>))
                .toList()
          : null,
      recentRegistrations: json['recent_registrations'] != null
          ? (json['recent_registrations'] as List<dynamic>)
                .map(
                  (e) => RecentRegistration.fromJson(e as Map<String, dynamic>),
                )
                .toList()
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'stats': {
        'total_pasien': totalPasien,
        'registrasi_hari_ini': registrasiHariIni,
        'perlu_dilengkapi': perluDilengkapi,
        'siap_billing': siapBilling,
        if (perluPersetujuan != null) 'perlu_persetujuan': perluPersetujuan,
        if (registrasiBulanIni != null)
          'registrasi_bulan_ini': registrasiBulanIni,
        if (totalTagihanPending != null)
          'total_tagihan_pending': totalTagihanPending,
        if (nilaiTagihanPending != null)
          'nilai_tagihan_pending': nilaiTagihanPending,
      },
      if (registrationTrend != null)
        'registrationTrend': registrationTrend!
            .map((t) => {'date': t.date, 'count': t.count})
            .toList(),
      if (statusDistribution != null)
        'statusDistribution': statusDistribution!
            .map((s) => {'status': s.status, 'count': s.count})
            .toList(),
    };
  }
}

/// Trend data for charts.
class TrendData extends Equatable {
  const TrendData({required this.date, required this.count});

  final String date;
  final int count;

  @override
  List<Object?> get props => [date, count];

  factory TrendData.fromJson(Map<String, dynamic> json) {
    return TrendData(
      date: json['date'] as String? ?? '',
      count: _parseInt(json['count']) ?? 0,
    );
  }
}

/// Status distribution data for pie chart.
class StatusData extends Equatable {
  const StatusData({required this.status, required this.count, this.color});

  final String status;
  final int count;
  final String? color;

  @override
  List<Object?> get props => [status, count];

  factory StatusData.fromJson(Map<String, dynamic> json) {
    return StatusData(
      status: json['name'] as String? ?? json['status'] as String? ?? '',
      count: _parseInt(json['value']) ?? _parseInt(json['count']) ?? 0,
      color: json['color'] as String?,
    );
  }
}

/// Tagihan statistics for the summary section.
class TagihanStats extends Equatable {
  const TagihanStats({
    required this.totalTagihan,
    required this.totalPending,
    required this.totalLunas,
    this.distribution,
  });

  final int totalTagihan;
  final int totalPending;
  final int totalLunas;
  final List<StatusData>? distribution;

  @override
  List<Object?> get props => [totalTagihan, totalPending, totalLunas];

  factory TagihanStats.fromJson(Map<String, dynamic> json) {
    final totals = json['totals'] as Map<String, dynamic>? ?? {};
    final distList = json['distribution'] as List<dynamic>?;

    return TagihanStats(
      totalTagihan: _parseInt(totals['total_tagihan']) ?? 0,
      totalPending: _parseInt(totals['total_pending']) ?? 0,
      totalLunas: _parseInt(totals['total_lunas']) ?? 0,
      distribution: distList
          ?.map((e) => StatusData.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

/// Pending tagihan item for the list.
class PendingTagihan extends Equatable {
  const PendingTagihan({
    required this.id,
    required this.totalBiaya,
    required this.tanggalInvoice,
    this.noReg,
    this.pasienNama,
  });

  final int id;
  final double totalBiaya;
  final String tanggalInvoice;
  final String? noReg;
  final String? pasienNama;

  @override
  List<Object?> get props => [id, totalBiaya, tanggalInvoice];

  factory PendingTagihan.fromJson(Map<String, dynamic> json) {
    final registrasi = json['registrasi'] as Map<String, dynamic>?;
    final pasien = registrasi?['pasien'] as Map<String, dynamic>?;

    return PendingTagihan(
      id: _parseInt(json['id']) ?? 0,
      totalBiaya: _parseDouble(json['total_biaya']) ?? 0.0,
      tanggalInvoice:
          json['tanggal_invoice'] as String? ??
          registrasi?['tgl_jam_reg'] as String? ??
          '',
      noReg: registrasi?['no_reg'] as String?,
      pasienNama: pasien?['nama'] as String?,
    );
  }
}

/// Recent registration for the table section.
class RecentRegistration extends Equatable {
  const RecentRegistration({
    required this.id,
    required this.noReg,
    required this.tglJamReg,
    required this.jenisKunjungan,
    this.pasienNama,
    this.pasienMrn,
    this.hasAnamnesa,
    this.hasIcd,
    this.hasTindakan,
  });

  final int id;
  final String noReg;
  final String tglJamReg;
  final String jenisKunjungan;
  final String? pasienNama;
  final String? pasienMrn;
  final bool? hasAnamnesa;
  final bool? hasIcd;
  final bool? hasTindakan;

  @override
  List<Object?> get props => [id, noReg, tglJamReg];

  factory RecentRegistration.fromJson(Map<String, dynamic> json) {
    final pasien = json['pasien'] as Map<String, dynamic>?;
    final anamnesa = json['anamnesa'];
    final icd = json['icd'] as List<dynamic>?;
    final tindakan = json['tindakan'] as List<dynamic>?;

    return RecentRegistration(
      id: _parseInt(json['id']) ?? 0,
      noReg: json['no_reg'] as String? ?? '',
      tglJamReg: json['tgl_jam_reg'] as String? ?? '',
      jenisKunjungan: json['jenis_kunjungan'] as String? ?? '',
      pasienNama: pasien?['nama'] as String?,
      pasienMrn: pasien?['mrn'] as String?,
      hasAnamnesa: anamnesa != null,
      hasIcd: icd != null && icd.isNotEmpty,
      hasTindakan: tindakan != null && tindakan.isNotEmpty,
    );
  }
}
