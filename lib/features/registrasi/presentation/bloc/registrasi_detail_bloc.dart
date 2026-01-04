import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/repositories/registrasi_repository.dart';
import '../../domain/entities/registrasi.dart';
import 'registrasi_detail_event_state.dart';

/// Registrasi detail BLoC.
class RegistrasiDetailBloc
    extends Bloc<RegistrasiDetailEvent, RegistrasiDetailState> {
  RegistrasiDetailBloc({required this.repository})
    : super(const RegistrasiDetailInitial()) {
    on<LoadRegistrasiDetailEvent>(_onLoad);
    on<RefreshRegistrasiDetailEvent>(_onRefresh);
    on<GenerateTagihanEvent>(_onGenerateTagihan);
    on<UploadConsentEvent>(_onUploadConsent);
  }

  final RegistrasiRepository repository;

  Future<void> _onLoad(
    LoadRegistrasiDetailEvent event,
    Emitter<RegistrasiDetailState> emit,
  ) async {
    emit(const RegistrasiDetailLoading());
    await _fetchDetail(emit, event.id);
  }

  Future<void> _onRefresh(
    RefreshRegistrasiDetailEvent event,
    Emitter<RegistrasiDetailState> emit,
  ) async {
    await _fetchDetail(emit, event.id);
  }

  Future<void> _onGenerateTagihan(
    GenerateTagihanEvent event,
    Emitter<RegistrasiDetailState> emit,
  ) async {
    final currentState = state;
    Registrasi registrasi;
    if (currentState is RegistrasiDetailLoaded) {
      registrasi = currentState.registrasi;
      emit(currentState.copyWith(isGeneratingTagihan: true));
    } else if (currentState is TagihanGeneratedState) {
      registrasi = currentState.registrasi;
      emit(
        RegistrasiDetailLoaded(
          registrasi: registrasi,
          isGeneratingTagihan: true,
        ),
      );
    } else {
      return;
    }

    final result = await repository.generateTagihan(event.registrasiId).run();

    result.fold(
      (failure) {
        emit(RegistrasiDetailError(message: failure.message ?? 'Terjadi kesalahan'));
      },
      (data) {
        emit(
          TagihanGeneratedState(
            registrasi: data.registrasi, 
            tagihanId: data.tagihanId
          ),
        );
      },
    );
  }

  Future<void> _onUploadConsent(
    UploadConsentEvent event,
    Emitter<RegistrasiDetailState> emit,
  ) async {
    final currentState = state;
    if (currentState is! RegistrasiDetailLoaded) return;

    emit(currentState.copyWith(isUploadingConsent: true));

    final result = await repository.uploadConsent(event.registrasiId, event.file).run();

    result.fold(
      (failure) {
        emit(RegistrasiDetailError(
          message: failure.message ?? 'Gagal mengunggah form persetujuan',
        ));
      },
      (registrasi) {
        emit(RegistrasiDetailLoaded(registrasi: registrasi));
      },
    );
  }

  Future<void> _fetchDetail(Emitter<RegistrasiDetailState> emit, int id) async {
    final result = await repository.getRegistrasiDetail(id).run();

    result.fold(
      (failure) {
        emit(RegistrasiDetailError(message: failure.message ?? 'Terjadi kesalahan'));
      },
      (registrasi) {
        emit(RegistrasiDetailLoaded(registrasi: registrasi));
      },
    );
  }
}
