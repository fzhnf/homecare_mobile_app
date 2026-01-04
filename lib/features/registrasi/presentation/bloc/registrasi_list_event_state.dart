import 'package:equatable/equatable.dart';
import '../../domain/entities/registrasi.dart';

/// Registrasi list events.
abstract class RegistrasiEvent extends Equatable {
  const RegistrasiEvent();

  @override
  List<Object?> get props => [];
}

/// Load registrasi list.
class LoadRegistrasiListEvent extends RegistrasiEvent {
  const LoadRegistrasiListEvent({this.page = 1, this.search, this.status});

  final int page;
  final String? search;
  final RegistrasiStatus? status;

  @override
  List<Object?> get props => [page, search, status];
}

/// Refresh registrasi list.
class RefreshRegistrasiListEvent extends RegistrasiEvent {
  const RefreshRegistrasiListEvent();
}

/// Load more (pagination).
class LoadMoreRegistrasiEvent extends RegistrasiEvent {
  const LoadMoreRegistrasiEvent();
}

/// Filter by status.
class FilterByStatusEvent extends RegistrasiEvent {
  const FilterByStatusEvent({this.status});

  final RegistrasiStatus? status;

  @override
  List<Object?> get props => [status];
}

/// Filter by period.
class FilterByPeriodEvent extends RegistrasiEvent {
  const FilterByPeriodEvent({this.period});

  final String? period; // 'today', '7days', '30days', 'this_month', 'last_month', 'this_year'

  @override
  List<Object?> get props => [period];
}


/// Search registrasi.
class SearchRegistrasiEvent extends RegistrasiEvent {
  const SearchRegistrasiEvent({required this.query});

  final String query;

  @override
  List<Object?> get props => [query];
}

/// Registrasi list states.
abstract class RegistrasiState extends Equatable {
  const RegistrasiState();

  @override
  List<Object?> get props => [];
}

/// Initial state.
class RegistrasiInitial extends RegistrasiState {
  const RegistrasiInitial();
}

/// Loading state.
class RegistrasiLoading extends RegistrasiState {
  const RegistrasiLoading();
}

/// Loaded state with list data.
class RegistrasiLoaded extends RegistrasiState {
  const RegistrasiLoaded({
    required this.registrasiList,
    required this.currentPage,
    required this.lastPage,
    required this.total,
    this.search,
    this.statusFilter,
    this.periodFilter,
    this.isLoadingMore = false,
  });

  final List<Registrasi> registrasiList;
  final int currentPage;
  final int lastPage;
  final int total;
  final String? search;
  final RegistrasiStatus? statusFilter;
  final String? periodFilter; // 'today', '7days', '30days', 'this_month', 'last_month', 'this_year'
  final bool isLoadingMore;

  @override
  List<Object?> get props => [
    registrasiList,
    currentPage,
    lastPage,
    total,
    search,
    statusFilter,
    periodFilter,
    isLoadingMore,
  ];

  bool get hasMore => currentPage < lastPage;

  RegistrasiLoaded copyWith({
    List<Registrasi>? registrasiList,
    int? currentPage,
    int? lastPage,
    int? total,
    String? search,
    RegistrasiStatus? statusFilter,
    String? periodFilter,
    bool? isLoadingMore,
  }) {
    return RegistrasiLoaded(
      registrasiList: registrasiList ?? this.registrasiList,
      currentPage: currentPage ?? this.currentPage,
      lastPage: lastPage ?? this.lastPage,
      total: total ?? this.total,
      search: search ?? this.search,
      statusFilter: statusFilter,
      periodFilter: periodFilter,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    );
  }
}


/// Error state.
class RegistrasiError extends RegistrasiState {
  const RegistrasiError({required this.message});

  final String message;

  @override
  List<Object?> get props => [message];
}
