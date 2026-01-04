import 'package:equatable/equatable.dart';
import '../../domain/entities/tagihan.dart';

/// Tagihan detail events.
abstract class TagihanDetailEvent extends Equatable {
  const TagihanDetailEvent();

  @override
  List<Object?> get props => [];
}

/// Load tagihan detail.
class LoadTagihanDetailEvent extends TagihanDetailEvent {
  const LoadTagihanDetailEvent({required this.id});

  final int id;

  @override
  List<Object?> get props => [id];
}

/// Refresh tagihan detail.
class RefreshTagihanDetailEvent extends TagihanDetailEvent {
  const RefreshTagihanDetailEvent({required this.id});

  final int id;

  @override
  List<Object?> get props => [id];
}

/// Mark tagihan as paid.
/// Mark tagihan as paid.
class MarkAsPaidEvent extends TagihanDetailEvent {
  const MarkAsPaidEvent({required this.tagihanId, required this.dicetakOleh});

  final int tagihanId;
  final String dicetakOleh;

  @override
  List<Object?> get props => [tagihanId, dicetakOleh];
}

/// Download PDF invoice.
class DownloadPdfEvent extends TagihanDetailEvent {
  const DownloadPdfEvent({required this.tagihanId});

  final int tagihanId;

  @override
  List<Object?> get props => [tagihanId];
}

/// Tagihan detail states.
abstract class TagihanDetailState extends Equatable {
  const TagihanDetailState();

  @override
  List<Object?> get props => [];
}

/// Initial state.
class TagihanDetailInitial extends TagihanDetailState {
  const TagihanDetailInitial();
}

/// Loading state.
class TagihanDetailLoading extends TagihanDetailState {
  const TagihanDetailLoading();
}

/// Loaded state with detail data.
class TagihanDetailLoaded extends TagihanDetailState {
  const TagihanDetailLoaded({required this.tagihan, this.isProcessing = false});

  final Tagihan tagihan;
  final bool isProcessing;

  @override
  List<Object?> get props => [tagihan, isProcessing];

  TagihanDetailLoaded copyWith({Tagihan? tagihan, bool? isProcessing}) {
    return TagihanDetailLoaded(
      tagihan: tagihan ?? this.tagihan,
      isProcessing: isProcessing ?? this.isProcessing,
    );
  }
}

/// Payment marked success.
class PaymentMarkedState extends TagihanDetailState {
  const PaymentMarkedState({required this.tagihan});

  final Tagihan tagihan;

  @override
  List<Object?> get props => [tagihan];
}

/// PDF downloaded.
class PdfDownloadedState extends TagihanDetailState {
  const PdfDownloadedState({required this.filePath});

  final String filePath;

  @override
  List<Object?> get props => [filePath];
}

/// Error state.
class TagihanDetailError extends TagihanDetailState {
  const TagihanDetailError({required this.message});

  final String message;

  @override
  List<Object?> get props => [message];
}
