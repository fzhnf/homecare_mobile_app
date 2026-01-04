import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/repositories/tindakan_repository.dart';
import 'tindakan_event_state.dart';

/// Tindakan BLoC.
class TindakanBloc extends Bloc<TindakanEvent, TindakanState> {
  TindakanBloc({required this.repository}) : super(const TindakanInitial()) {
    on<SearchTindakanEvent>(_onSearch);
    on<LoadRegistrasiTindakanEvent>(_onLoadRegistrasiTindakan);
    on<AddTindakanToRegistrasiEvent>(_onAddTindakan);
    on<RemoveTindakanFromRegistrasiEvent>(_onRemoveTindakan);
    on<UpdateRegistrasiTindakanEvent>(_onUpdateTindakan);
  }

  final TindakanRepository repository;

  Future<void> _onSearch(
    SearchTindakanEvent event,
    Emitter<TindakanState> emit,
  ) async {
    if (event.query.isEmpty) {
      emit(const TindakanSearchLoaded(results: []));
      return;
    }

    emit(const TindakanLoading());
    final result = await repository.searchTindakan(event.query).run();

    result.fold(
      (failure) {
        emit(TindakanError(message: failure.message ?? 'Gagal mencari Tindakan'));
      },
      (results) {
        emit(TindakanSearchLoaded(results: results, query: event.query));
      },
    );
  }

  Future<void> _onLoadRegistrasiTindakan(
    LoadRegistrasiTindakanEvent event,
    Emitter<TindakanState> emit,
  ) async {
    emit(const TindakanLoading());
    final result = await repository.getRegistrasiTindakan(event.registrasiId).run();

    result.fold(
      (failure) {
        emit(TindakanError(message: failure.message ?? 'Gagal memuat Tindakan'));
      },
      (tindakanList) {
        emit(TindakanListLoaded(tindakanList: tindakanList));
      },
    );
  }

  Future<void> _onAddTindakan(
    AddTindakanToRegistrasiEvent event,
    Emitter<TindakanState> emit,
  ) async {
    emit(const TindakanProcessing());
    final result = await repository.addTindakanToRegistrasi(
      registrasiId: event.registrasiId,
      tindakanId: event.tindakanId,
      harga: event.harga.toInt(),
      jumlah: event.jumlah,
      diskon: event.diskon.toInt(),
      isFree: event.isFree,
      petugasNama: event.petugasNama,
      keterangan: event.keterangan,
    ).run();

    result.fold(
      (failure) {
        emit(TindakanError(message: failure.message ?? 'Gagal menambahkan Tindakan'));
      },
      (_) {
        emit(const TindakanSuccess(message: 'Tindakan berhasil ditambahkan'));
      },
    );
  }

  Future<void> _onRemoveTindakan(
    RemoveTindakanFromRegistrasiEvent event,
    Emitter<TindakanState> emit,
  ) async {
    emit(const TindakanProcessing());
    final result = await repository.removeTindakanFromRegistrasi(
      registrasiId: event.registrasiId,
      tindakanId: event.tindakanId,
    ).run();

    result.fold(
      (failure) {
        emit(TindakanError(message: failure.message ?? 'Gagal menghapus Tindakan'));
      },
      (_) {
        emit(const TindakanSuccess(message: 'Tindakan berhasil dihapus'));
      },
    );
  }

  Future<void> _onUpdateTindakan(
    UpdateRegistrasiTindakanEvent event,
    Emitter<TindakanState> emit,
  ) async {
    emit(const TindakanProcessing());
    final result = await repository.updateRegistrasiTindakan(
      registrasiId: event.registrasiId,
      tindakanId: event.tindakanId,
      jumlah: event.jumlah,
      diskon: event.diskon.toInt(),
      isFree: event.isFree,
      petugasNama: event.petugasNama,
      keterangan: event.keterangan,
    ).run();

    result.fold(
      (failure) {
        emit(TindakanError(message: failure.message ?? 'Gagal memperbarui Tindakan'));
      },
      (_) {
        emit(const TindakanSuccess(message: 'Tindakan berhasil diperbarui'));
      },
    );
  }
}
