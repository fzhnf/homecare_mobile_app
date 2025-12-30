import 'package:equatable/equatable.dart';

/// Dashboard statistics data.
class DashboardStats extends Equatable {
  const DashboardStats({
    required this.totalPasien,
    required this.registrasiHariIni,
    required this.perluDilengkapi,
    required this.siapBilling,
    this.registrasiBulanIni,
    this.totalTagihanPending,
    this.nilaiTagihanPending,
    this.recentRegistrasi,
    this.registrationTrend,
    this.statusDistribution,
  });

  final int totalPasien;
  final int registrasiHariIni;
  final int perluDilengkapi;
  final int siapBilling;
  final int? registrasiBulanIni;
  final int? totalTagihanPending;
  final double? nilaiTagihanPending;
  final List<Map<String, dynamic>>? recentRegistrasi;
  final List<TrendData>? registrationTrend;
  final List<StatusData>? statusDistribution;

  @override
  List<Object?> get props => [
    totalPasien,
    registrasiHariIni,
    perluDilengkapi,
    siapBilling,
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
      totalPasien: stats['total_pasien'] as int? ?? 0,
      registrasiHariIni: stats['registrasi_hari_ini'] as int? ?? 0,
      perluDilengkapi: stats['perlu_dilengkapi'] as int? ?? 0,
      siapBilling: stats['siap_billing'] as int? ?? 0,
      registrasiBulanIni: stats['registrasi_bulan_ini'] as int?,
      totalTagihanPending: stats['total_tagihan_pending'] as int?,
      nilaiTagihanPending: (stats['nilai_tagihan_pending'] as num?)?.toDouble(),
      registrationTrend: json['registration_trend'] != null
          ? (json['registration_trend'] as List<dynamic>)
                .map((e) => TrendData.fromJson(e as Map<String, dynamic>))
                .toList()
          : null,
      statusDistribution: json['status_distribution'] != null
          ? (json['status_distribution'] as List<dynamic>)
                .map((e) => StatusData.fromJson(e as Map<String, dynamic>))
                .toList()
          : null,
    );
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
      count: json['count'] as int? ?? 0,
    );
  }
}

/// Status distribution data for pie chart.
class StatusData extends Equatable {
  const StatusData({required this.status, required this.count});

  final String status;
  final int count;

  @override
  List<Object?> get props => [status, count];

  factory StatusData.fromJson(Map<String, dynamic> json) {
    return StatusData(
      status: json['status'] as String? ?? '',
      count: json['count'] as int? ?? 0,
    );
  }
}
