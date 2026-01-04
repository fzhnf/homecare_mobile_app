import 'package:equatable/equatable.dart';
import '../../domain/entities/tindakan.dart';

/// Tindakan events.
abstract class TindakanEvent extends Equatable {
  const TindakanEvent();

  @override
  List<Object?> get props => [];
}

/// Search Tindakan by code or name.
class SearchTindakanEvent extends TindakanEvent {
  const SearchTindakanEvent({required this.query});

  final String query;

  @override
  List<Object?> get props => [query];
}

/// Load Tindakan list for a registration.
class LoadRegistrasiTindakanEvent extends TindakanEvent {
  const LoadRegistrasiTindakanEvent({required this.registrasiId});

  final int registrasiId;

  @override
  List<Object?> get props => [registrasiId];
}

/// Add Tindakan to registration.
class AddTindakanToRegistrasiEvent extends TindakanEvent {
  const AddTindakanToRegistrasiEvent({
    required this.registrasiId,
    required this.tindakanId,
    required this.harga,
    this.jumlah = 1,
    this.diskon = 0,
    this.petugasNama,
    this.keterangan,
    this.isFree = false,
  });

  final int registrasiId;
  final int tindakanId;
  final double harga;
  final int jumlah;
  final double diskon;
  final String? petugasNama;
  final String? keterangan;
  final bool isFree;

  @override
  List<Object?> get props => [
    registrasiId,
    tindakanId,
    harga,
    jumlah,
    diskon,
    petugasNama,
    keterangan,
    isFree,
  ];
}

/// Remove Tindakan from registration.
class RemoveTindakanFromRegistrasiEvent extends TindakanEvent {
  const RemoveTindakanFromRegistrasiEvent({
    required this.registrasiId,
    required this.tindakanId,
  });

  final int registrasiId;
  final int tindakanId;

  @override
  List<Object?> get props => [registrasiId, tindakanId];
}

/// Update Tindakan in registration.
class UpdateRegistrasiTindakanEvent extends TindakanEvent {
  const UpdateRegistrasiTindakanEvent({
    required this.registrasiId,
    required this.tindakanId,
    this.jumlah = 1,
    this.diskon = 0,
    this.petugasNama,
    this.keterangan,
    this.isFree = false,
  });

  final int registrasiId;
  final int tindakanId;
  final int jumlah;
  final double diskon;
  final String? petugasNama;
  final String? keterangan;
  final bool isFree;

  @override
  List<Object?> get props => [
    registrasiId,
    tindakanId,
    jumlah,
    diskon,
    petugasNama,
    keterangan,
    isFree,
  ];
}

/// Tindakan states.
abstract class TindakanState extends Equatable {
  const TindakanState();

  @override
  List<Object?> get props => [];
}

/// Initial state.
class TindakanInitial extends TindakanState {
  const TindakanInitial();
}

/// Loading state.
class TindakanLoading extends TindakanState {
  const TindakanLoading();
}

/// Processing state (for mutations).
class TindakanProcessing extends TindakanState {
  const TindakanProcessing();
}

/// Search results loaded.
class TindakanSearchLoaded extends TindakanState {
  const TindakanSearchLoaded({required this.results, this.query = ''});

  final List<Tindakan> results;
  final String query;

  @override
  List<Object?> get props => [results, query];
}

/// Registration Tindakan list loaded.
class TindakanListLoaded extends TindakanState {
  const TindakanListLoaded({required this.tindakanList});

  final List<Tindakan> tindakanList;

  @override
  List<Object?> get props => [tindakanList];
}

/// Success state for mutations.
class TindakanSuccess extends TindakanState {
  const TindakanSuccess({required this.message});

  final String message;

  @override
  List<Object?> get props => [message];
}

/// Error state.
class TindakanError extends TindakanState {
  const TindakanError({required this.message});

  final String message;

  @override
  List<Object?> get props => [message];
}
