import 'package:equatable/equatable.dart';
import '../../domain/entities/tagihan.dart';

/// Tagihan list events.
abstract class TagihanEvent extends Equatable {
  const TagihanEvent();

  @override
  List<Object?> get props => [];
}

/// Load tagihan list.
class LoadTagihanListEvent extends TagihanEvent {
  const LoadTagihanListEvent({
    this.page = 1,
    this.search,
    this.status,
  });

  final int page;
  final String? search;
  final StatusPembayaran? status;

  @override
  List<Object?> get props => [page, search, status];
}

/// Refresh tagihan list.
class RefreshTagihanListEvent extends TagihanEvent {
  const RefreshTagihanListEvent();
}

/// Load more (pagination).
class LoadMoreTagihanEvent extends TagihanEvent {
  const LoadMoreTagihanEvent();
}

/// Filter by status.
class FilterTagihanByStatusEvent extends TagihanEvent {
  const FilterTagihanByStatusEvent({this.status});

  final StatusPembayaran? status;

  @override
  List<Object?> get props => [status];
}

/// Search tagihan.
class SearchTagihanEvent extends TagihanEvent {
  const SearchTagihanEvent({required this.query});

  final String query;

  @override
  List<Object?> get props => [query];
}

/// Tagihan list states.
abstract class TagihanState extends Equatable {
  const TagihanState();

  @override
  List<Object?> get props => [];
}

/// Initial state.
class TagihanInitial extends TagihanState {
  const TagihanInitial();
}

/// Loading state.
class TagihanLoading extends TagihanState {
  const TagihanLoading();
}

/// Loaded state with list data.
class TagihanLoaded extends TagihanState {
  const TagihanLoaded({
    required this.tagihanList,
    required this.currentPage,
    required this.lastPage,
    this.search,
    this.statusFilter,
    this.isLoadingMore = false,
  });

  final List<Tagihan> tagihanList;
  final int currentPage;
  final int lastPage;
  final String? search;
  final StatusPembayaran? statusFilter;
  final bool isLoadingMore;

  @override
  List<Object?> get props => [
    tagihanList,
    currentPage,
    lastPage,
    search,
    statusFilter,
    isLoadingMore,
  ];

  bool get hasMore => currentPage < lastPage;

  TagihanLoaded copyWith({
    List<Tagihan>? tagihanList,
    int? currentPage,
    int? lastPage,
    String? search,
    StatusPembayaran? statusFilter,
    bool? isLoadingMore,
  }) {
    return TagihanLoaded(
      tagihanList: tagihanList ?? this.tagihanList,
      currentPage: currentPage ?? this.currentPage,
      lastPage: lastPage ?? this.lastPage,
      search: search ?? this.search,
      statusFilter: statusFilter,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    );
  }
}

/// Error state.
class TagihanError extends TagihanState {
  const TagihanError({required this.message});

  final String message;

  @override
  List<Object?> get props => [message];
}
