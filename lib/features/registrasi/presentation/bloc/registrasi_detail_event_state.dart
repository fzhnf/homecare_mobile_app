import 'dart:io';
import 'package:equatable/equatable.dart';
import '../../domain/entities/registrasi.dart';

/// Registrasi detail events.
abstract class RegistrasiDetailEvent extends Equatable {
  const RegistrasiDetailEvent();

  @override
  List<Object?> get props => [];
}

/// Load registrasi detail.
class LoadRegistrasiDetailEvent extends RegistrasiDetailEvent {
  const LoadRegistrasiDetailEvent({required this.id});

  final int id;

  @override
  List<Object?> get props => [id];
}

/// Refresh registrasi detail.
class RefreshRegistrasiDetailEvent extends RegistrasiDetailEvent {
  const RefreshRegistrasiDetailEvent({required this.id});

  final int id;

  @override
  List<Object?> get props => [id];
}

/// Generate tagihan for registrasi.
class GenerateTagihanEvent extends RegistrasiDetailEvent {
  const GenerateTagihanEvent({required this.registrasiId});

  final int registrasiId;

  @override
  List<Object?> get props => [registrasiId];
}

/// Upload consent form.
class UploadConsentEvent extends RegistrasiDetailEvent {
  const UploadConsentEvent({required this.registrasiId, required this.file});

  final int registrasiId;
  final File file;

  @override
  List<Object?> get props => [registrasiId, file];
}

/// Registrasi detail states.
abstract class RegistrasiDetailState extends Equatable {
  const RegistrasiDetailState();

  @override
  List<Object?> get props => [];
}

/// Initial state.
class RegistrasiDetailInitial extends RegistrasiDetailState {
  const RegistrasiDetailInitial();
}

/// Loading state.
class RegistrasiDetailLoading extends RegistrasiDetailState {
  const RegistrasiDetailLoading();
}

/// Loaded state with detail data.
class RegistrasiDetailLoaded extends RegistrasiDetailState {
  const RegistrasiDetailLoaded({
    required this.registrasi,
    this.isGeneratingTagihan = false,
    this.isUploadingConsent = false,
  });

  final Registrasi registrasi;
  final bool isGeneratingTagihan;
  final bool isUploadingConsent;

  @override
  List<Object?> get props => [registrasi, isGeneratingTagihan, isUploadingConsent];

  RegistrasiDetailLoaded copyWith({
    Registrasi? registrasi,
    bool? isGeneratingTagihan,
    bool? isUploadingConsent,
  }) {
    return RegistrasiDetailLoaded(
      registrasi: registrasi ?? this.registrasi,
      isGeneratingTagihan: isGeneratingTagihan ?? this.isGeneratingTagihan,
      isUploadingConsent: isUploadingConsent ?? this.isUploadingConsent,
    );
  }
}

/// Tagihan generated successfully.
class TagihanGeneratedState extends RegistrasiDetailState {
  const TagihanGeneratedState({
    required this.registrasi,
    required this.tagihanId,
  });

  final Registrasi registrasi;
  final int tagihanId;

  @override
  List<Object?> get props => [registrasi, tagihanId];
}

/// Error state.
class RegistrasiDetailError extends RegistrasiDetailState {
  const RegistrasiDetailError({required this.message});

  final String message;

  @override
  List<Object?> get props => [message];
}
