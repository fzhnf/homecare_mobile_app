import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/ai_analysis.dart';
import '../../domain/repositories/pasien_repository.dart';

// --- EVENTS ---

abstract class AiAnalysisEvent extends Equatable {
  const AiAnalysisEvent();
}

class FetchAiAnalysisEvent extends AiAnalysisEvent {
  final int pasienId;
  final int registrationsCount;

  const FetchAiAnalysisEvent({
    required this.pasienId,
    required this.registrationsCount,
  });

  @override
  List<Object?> get props => [pasienId, registrationsCount];
}

class ResetAiAnalysisEvent extends AiAnalysisEvent {
  const ResetAiAnalysisEvent();

  @override
  List<Object?> get props => [];
}

// --- STATES ---

abstract class AiAnalysisState extends Equatable {
  const AiAnalysisState();
}

class AiAnalysisInitial extends AiAnalysisState {
  const AiAnalysisInitial();

  @override
  List<Object?> get props => [];
}

class AiAnalysisLoading extends AiAnalysisState {
  const AiAnalysisLoading();

  @override
  List<Object?> get props => [];
}

class AiAnalysisLoaded extends AiAnalysisState {
  final AiAnalysis analysis;

  const AiAnalysisLoaded({required this.analysis});

  @override
  List<Object?> get props => [analysis];
}

class AiAnalysisError extends AiAnalysisState {
  final String message;

  const AiAnalysisError({required this.message});

  @override
  List<Object?> get props => [message];
}

// --- BLOC ---

class AiAnalysisBloc extends Bloc<AiAnalysisEvent, AiAnalysisState> {
  final PasienRepository repository;

  AiAnalysisBloc({required this.repository})
    : super(const AiAnalysisInitial()) {
    on<FetchAiAnalysisEvent>(_onFetchAnalysis);
    on<ResetAiAnalysisEvent>((event, emit) => emit(const AiAnalysisInitial()));
  }

  Future<void> _onFetchAnalysis(
    FetchAiAnalysisEvent event,
    Emitter<AiAnalysisState> emit,
  ) async {
    emit(const AiAnalysisLoading());

    final result = await repository
        .getAiAnalysis(event.pasienId, event.registrationsCount)
        .run();

    result.fold(
      (failure) => emit(
        AiAnalysisError(message: failure.message ?? 'terjadi kesalahan'),
      ),
      (analysis) => emit(AiAnalysisLoaded(analysis: analysis)),
    );
  }
}
