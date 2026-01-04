import 'package:equatable/equatable.dart';
import '../../domain/entities/pasien.dart';

/// Pasien events.
abstract class PasienEvent extends Equatable {
  const PasienEvent();

  @override
  List<Object?> get props => [];
}

/// Load pasien list (with pagination and search).
class LoadPasienListEvent extends PasienEvent {
  const LoadPasienListEvent({
    this.page = 1,
    this.search,
    this.gender,
    this.period,
  });

  final int page;
  final String? search;
  final String? gender;
  final String? period;

  @override
  List<Object?> get props => [page, search, gender, period];
}

/// Refresh pasien list.
class RefreshPasienListEvent extends PasienEvent {
  const RefreshPasienListEvent();
}

/// Load more pasien (pagination).
class LoadMorePasienEvent extends PasienEvent {
  const LoadMorePasienEvent();
}

/// Search pasien.
class SearchPasienEvent extends PasienEvent {
  const SearchPasienEvent({required this.query});

  final String query;

  @override
  List<Object?> get props => [query];
}

/// Load pasien detail.
class LoadPasienDetailEvent extends PasienEvent {
  const LoadPasienDetailEvent({required this.id});

  final int id;

  @override
  List<Object?> get props => [id];
}

/// Create new pasien.
class CreatePasienEvent extends PasienEvent {
  const CreatePasienEvent({required this.pasien});

  final Pasien pasien;

  @override
  List<Object?> get props => [pasien];
}

/// Update existing pasien.
class UpdatePasienEvent extends PasienEvent {
  const UpdatePasienEvent({required this.id, required this.pasien});

  final int id;
  final Pasien pasien;

  @override
  List<Object?> get props => [id, pasien];
}

/// Delete pasien.
class DeletePasienEvent extends PasienEvent {
  const DeletePasienEvent({required this.id});

  final int id;

  @override
  List<Object?> get props => [id];
}

/// Pasien states.
abstract class PasienState extends Equatable {
  const PasienState();

  @override
  List<Object?> get props => [];
}

/// Initial state.
class PasienInitial extends PasienState {
  const PasienInitial();
}

/// Loading state (for list or detail).
class PasienLoading extends PasienState {
  const PasienLoading();
}

/// Processing state (for mutations).
class PasienProcessing extends PasienState {
  const PasienProcessing();
}

/// Loaded state for list.
class PasienListLoaded extends PasienState {
  const PasienListLoaded({
    required this.pasienList,
    required this.currentPage,
    required this.lastPage,
    required this.total,
    this.search,
    this.gender,
    this.period,
    this.isLoadingMore = false,
  });

  final List<Pasien> pasienList;
  final int currentPage;
  final int lastPage;
  final int total;
  final String? search;
  final String? gender;
  final String? period;
  final bool isLoadingMore;

  @override
  List<Object?> get props => [
    pasienList,
    currentPage,
    lastPage,
    total,
    search,
    gender,
    period,
    isLoadingMore,
  ];

  bool get hasMore => currentPage < lastPage;

  PasienListLoaded copyWith({
    List<Pasien>? pasienList,
    int? currentPage,
    int? lastPage,
    int? total,
    String? search,
    String? gender,
    String? period,
    bool? isLoadingMore,
  }) {
    return PasienListLoaded(
      pasienList: pasienList ?? this.pasienList,
      currentPage: currentPage ?? this.currentPage,
      lastPage: lastPage ?? this.lastPage,
      total: total ?? this.total,
      search: search ?? this.search,
      gender: gender ?? this.gender,
      period: period ?? this.period,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    );
  }
}

/// Loaded state for detail.
class PasienDetailLoaded extends PasienState {
  const PasienDetailLoaded({required this.pasien});

  final Pasien pasien;

  @override
  List<Object?> get props => [pasien];
}

/// Success state for mutations (create/update/delete).
class PasienSuccess extends PasienState {
  const PasienSuccess({required this.message});

  final String message;

  @override
  List<Object?> get props => [message];
}

/// Error state.
class PasienError extends PasienState {
  const PasienError({required this.message});

  final String message;

  @override
  List<Object?> get props => [message];
}
