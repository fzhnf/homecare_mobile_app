import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/repositories/anamnesa_repository.dart';
import 'anamnesa_event_state.dart';

/// Anamnesa BLoC.
class AnamnesaBloc extends Bloc<AnamnesaEvent, AnamnesaState> {
  AnamnesaBloc({required this.repository}) : super(const AnamnesaInitial()) {
    on<LoadAnamnesaEvent>(_onLoad);
    on<CreateAnamnesaEvent>(_onCreate);
    on<UpdateAnamnesaEvent>(_onUpdate);
    on<DeleteAnamnesaEvent>(_onDelete);
  }

  final AnamnesaRepository repository;

  Future<void> _onLoad(
    LoadAnamnesaEvent event,
    Emitter<AnamnesaState> emit,
  ) async {
    emit(const AnamnesaLoading());
    final result = await repository.getAnamnesa(event.registrasiId).run();

    result.fold(
      (failure) {
        if (failure.message?.contains('404') == true ||
            failure.message?.contains('not found') == true) {
          emit(const AnamnesaEmpty());
        } else {
          emit(
            AnamnesaError(message: failure.message ?? 'Gagal memuat anamnesa'),
          );
        }
      },
      (anamnesa) {
        if (anamnesa == null) {
          emit(const AnamnesaEmpty());
        } else {
          emit(AnamnesaLoaded(anamnesa: anamnesa));
        }
      },
    );
  }

  Future<void> _onCreate(
    CreateAnamnesaEvent event,
    Emitter<AnamnesaState> emit,
  ) async {
    emit(const AnamnesaProcessing());
    final result = await repository
        .createAnamnesa(event.registrasiId, event.anamnesa)
        .run();

    result.fold(
      (failure) {
        emit(
          AnamnesaError(message: failure.message ?? 'Gagal menyimpan anamnesa'),
        );
      },
      (anamnesa) {
        emit(
          AnamnesaSuccess(
            message: 'Anamnesa berhasil disimpan',
            anamnesa: anamnesa,
          ),
        );
      },
    );
  }

  Future<void> _onUpdate(
    UpdateAnamnesaEvent event,
    Emitter<AnamnesaState> emit,
  ) async {
    emit(const AnamnesaProcessing());
    final result = await repository
        .updateAnamnesa(event.id, event.anamnesa)
        .run();

    result.fold(
      (failure) {
        emit(
          AnamnesaError(
            message: failure.message ?? 'Gagal memperbarui anamnesa',
          ),
        );
      },
      (anamnesa) {
        emit(
          AnamnesaSuccess(
            message: 'Anamnesa berhasil diperbarui',
            anamnesa: anamnesa,
          ),
        );
      },
    );
  }

  Future<void> _onDelete(
    DeleteAnamnesaEvent event,
    Emitter<AnamnesaState> emit,
  ) async {
    emit(const AnamnesaProcessing());
    final result = await repository.deleteAnamnesa(event.id).run();

    result.fold(
      (failure) {
        emit(
          AnamnesaError(message: failure.message ?? 'Gagal menghapus anamnesa'),
        );
      },
      (_) {
        emit(const AnamnesaSuccess(message: 'Anamnesa berhasil dihapus'));
      },
    );
  }
}
