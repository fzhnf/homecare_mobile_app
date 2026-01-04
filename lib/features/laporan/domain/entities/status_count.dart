import 'package:equatable/equatable.dart';

class StatusCount extends Equatable {
  final int total;
  final int perluPersetujuan;
  final int belumDiisi;
  final int belumDibuatTagihan;

  const StatusCount({
    required this.total,
    required this.perluPersetujuan,
    required this.belumDiisi,
    required this.belumDibuatTagihan,
  });

  @override
  List<Object?> get props => [
    total,
    perluPersetujuan,
    belumDiisi,
    belumDibuatTagihan,
  ];
}
