import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/repositories/icd_repository.dart';
import 'icd_event_state.dart';

/// ICD BLoC.
class IcdBloc extends Bloc<IcdEvent, IcdState> {
  IcdBloc({required this.repository}) : super(const IcdInitial()) {
    on<SearchIcdEvent>(_onSearch);
    on<LoadRegistrasiIcdEvent>(_onLoadRegistrasiIcd);
    on<AddIcdToRegistrasiEvent>(_onAddIcd);
    on<RemoveIcdFromRegistrasiEvent>(_onRemoveIcd);
    on<UpdateIcdEvent>(_onUpdateIcd);
  }

  final IcdRepository repository;

  Future<void> _onSearch(SearchIcdEvent event, Emitter<IcdState> emit) async {
    if (event.query.isEmpty) {
      emit(const IcdSearchLoaded(results: []));
      return;
    }

    emit(const IcdLoading());
    final result = await repository.searchIcd(event.query).run();

    result.fold(
      (failure) {
        emit(IcdError(message: failure.message ?? 'Gagal mencari ICD'));
      },
      (results) {
        emit(IcdSearchLoaded(results: results, query: event.query));
      },
    );
  }

  Future<void> _onLoadRegistrasiIcd(
    LoadRegistrasiIcdEvent event,
    Emitter<IcdState> emit,
  ) async {
    emit(const IcdLoading());
    final result = await repository.getRegistrasiIcd(event.registrasiId).run();

    result.fold(
      (failure) {
        emit(IcdError(message: failure.message ?? 'Gagal memuat ICD'));
      },
      (icdList) {
        emit(IcdListLoaded(icdList: icdList));
      },
    );
  }

  Future<void> _onAddIcd(
    AddIcdToRegistrasiEvent event,
    Emitter<IcdState> emit,
  ) async {
    emit(const IcdProcessing());
    final result = await repository.addIcdToRegistrasi(
      registrasiId: event.registrasiId,
      icdId: event.icdId,
      isPrimary: event.isPrimary,
      kasus: event.kasus,
    ).run();

    result.fold(
      (failure) {
        emit(IcdError(message: failure.message ?? 'Gagal menambahkan ICD'));
      },
      (_) {
        emit(const IcdSuccess(message: 'ICD berhasil ditambahkan'));
      },
    );
  }

  Future<void> _onRemoveIcd(
    RemoveIcdFromRegistrasiEvent event,
    Emitter<IcdState> emit,
  ) async {
    emit(const IcdProcessing());
    final result = await repository.removeIcdFromRegistrasi(
      registrasiId: event.registrasiId,
      icdId: event.icdId,
    ).run();

    result.fold(
      (failure) {
        emit(IcdError(message: failure.message ?? 'Gagal menghapus ICD'));
      },
      (_) {
        emit(const IcdSuccess(message: 'ICD berhasil dihapus'));
      },
    );
  }

  Future<void> _onUpdateIcd(
    UpdateIcdEvent event,
    Emitter<IcdState> emit,
  ) async {
    emit(const IcdProcessing());
    final result = await repository.updateRegistrasiIcd(
      registrasiId: event.registrasiId,
      icdId: event.icdId,
      isPrimary: event.isPrimary,
      kasus: event.kasus,
    ).run();

    result.fold(
      (failure) {
        emit(IcdError(message: failure.message ?? 'Gagal memperbarui ICD'));
      },
      (_) {
        emit(const IcdSuccess(message: 'ICD berhasil diperbarui'));
      },
    );
  }
}
