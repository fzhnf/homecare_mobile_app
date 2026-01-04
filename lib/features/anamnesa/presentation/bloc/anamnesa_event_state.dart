import 'package:equatable/equatable.dart';
import '../../domain/entities/anamnesa.dart';

/// Anamnesa events.
abstract class AnamnesaEvent extends Equatable {
  const AnamnesaEvent();

  @override
  List<Object?> get props => [];
}

/// Load anamnesa for a registration.
class LoadAnamnesaEvent extends AnamnesaEvent {
  const LoadAnamnesaEvent({required this.registrasiId});

  final int registrasiId;

  @override
  List<Object?> get props => [registrasiId];
}

/// Create new anamnesa.
class CreateAnamnesaEvent extends AnamnesaEvent {
  const CreateAnamnesaEvent({
    required this.registrasiId,
    required this.anamnesa,
  });

  final int registrasiId;
  final Anamnesa anamnesa;

  @override
  List<Object?> get props => [registrasiId, anamnesa];
}

/// Update existing anamnesa.
class UpdateAnamnesaEvent extends AnamnesaEvent {
  const UpdateAnamnesaEvent({required this.id, required this.anamnesa});

  final int id;
  final Anamnesa anamnesa;

  @override
  List<Object?> get props => [id, anamnesa];
}

/// Delete anamnesa.
class DeleteAnamnesaEvent extends AnamnesaEvent {
  const DeleteAnamnesaEvent({required this.id});

  final int id;

  @override
  List<Object?> get props => [id];
}

/// Anamnesa states.
abstract class AnamnesaState extends Equatable {
  const AnamnesaState();

  @override
  List<Object?> get props => [];
}

/// Initial state.
class AnamnesaInitial extends AnamnesaState {
  const AnamnesaInitial();
}

/// Loading state.
class AnamnesaLoading extends AnamnesaState {
  const AnamnesaLoading();
}

/// Processing state (for mutations).
class AnamnesaProcessing extends AnamnesaState {
  const AnamnesaProcessing();
}

/// Loaded state with anamnesa data.
class AnamnesaLoaded extends AnamnesaState {
  const AnamnesaLoaded({required this.anamnesa});

  final Anamnesa anamnesa;

  @override
  List<Object?> get props => [anamnesa];
}

/// Empty state when no anamnesa exists for registration.
class AnamnesaEmpty extends AnamnesaState {
  const AnamnesaEmpty();
}

/// Success state for mutations.
class AnamnesaSuccess extends AnamnesaState {
  const AnamnesaSuccess({required this.message, this.anamnesa});

  final String message;
  final Anamnesa? anamnesa;

  @override
  List<Object?> get props => [message, anamnesa];
}

/// Error state.
class AnamnesaError extends AnamnesaState {
  const AnamnesaError({required this.message});

  final String message;

  @override
  List<Object?> get props => [message];
}
