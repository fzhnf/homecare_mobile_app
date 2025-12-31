import 'package:equatable/equatable.dart';
import '../../domain/entities/icd.dart';

/// ICD events.
abstract class IcdEvent extends Equatable {
  const IcdEvent();

  @override
  List<Object?> get props => [];
}

/// Search ICD by code or name.
class SearchIcdEvent extends IcdEvent {
  const SearchIcdEvent({required this.query});

  final String query;

  @override
  List<Object?> get props => [query];
}

/// Load ICD list for a registration.
class LoadRegistrasiIcdEvent extends IcdEvent {
  const LoadRegistrasiIcdEvent({required this.registrasiId});

  final int registrasiId;

  @override
  List<Object?> get props => [registrasiId];
}

/// Add ICD to registration.
class AddIcdToRegistrasiEvent extends IcdEvent {
  const AddIcdToRegistrasiEvent({
    required this.registrasiId,
    required this.icdId,
    this.isPrimary = false,
    this.kasus,
  });

  final int registrasiId;
  final int icdId;
  final bool isPrimary;
  final String? kasus;

  @override
  List<Object?> get props => [registrasiId, icdId, isPrimary, kasus];
}

/// Remove ICD from registration.
class RemoveIcdFromRegistrasiEvent extends IcdEvent {
  const RemoveIcdFromRegistrasiEvent({
    required this.registrasiId,
    required this.icdId,
  });

  final int registrasiId;
  final int icdId;

  @override
  List<Object?> get props => [registrasiId, icdId];
}

/// Update ICD pivot data on registration.
class UpdateIcdEvent extends IcdEvent {
  const UpdateIcdEvent({
    required this.registrasiId,
    required this.icdId,
    required this.isPrimary,
    this.kasus,
  });

  final int registrasiId;
  final int icdId;
  final bool isPrimary;
  final String? kasus;

  @override
  List<Object?> get props => [registrasiId, icdId, isPrimary, kasus];
}

/// ICD states.
abstract class IcdState extends Equatable {
  const IcdState();

  @override
  List<Object?> get props => [];
}

/// Initial state.
class IcdInitial extends IcdState {
  const IcdInitial();
}

/// Loading state.
class IcdLoading extends IcdState {
  const IcdLoading();
}

/// Processing state (for add/remove).
class IcdProcessing extends IcdState {
  const IcdProcessing();
}

/// Search results loaded.
class IcdSearchLoaded extends IcdState {
  const IcdSearchLoaded({required this.results, this.query = ''});

  final List<Icd> results;
  final String query;

  @override
  List<Object?> get props => [results, query];
}

/// Registration ICD list loaded.
class IcdListLoaded extends IcdState {
  const IcdListLoaded({required this.icdList});

  final List<Icd> icdList;

  @override
  List<Object?> get props => [icdList];
}

/// Success state for mutations.
class IcdSuccess extends IcdState {
  const IcdSuccess({required this.message});

  final String message;

  @override
  List<Object?> get props => [message];
}

/// Error state.
class IcdError extends IcdState {
  const IcdError({required this.message});

  final String message;

  @override
  List<Object?> get props => [message];
}
