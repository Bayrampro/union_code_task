part of 'stocks_bloc.dart';

enum StocksStatus { initial, loading, success, failure }

class StocksState extends Equatable {
  const StocksState({
    required this.status,
    required this.items,
    required this.totalCount,
    required this.page,
    required this.search,
    required this.compliance,
    required this.country,
    required this.isLoadingMore,
    required this.errorMessage,
  });

  final StocksStatus status;
  final List<Stock> items;
  final int totalCount;
  final int page;
  final String search;
  final ComplianceFilter compliance;
  final CountryFilter country;
  final bool isLoadingMore;
  final String? errorMessage;

  bool get hasMore => items.length < totalCount;

  StocksState copyWith({
    StocksStatus? status,
    List<Stock>? items,
    int? totalCount,
    int? page,
    String? search,
    ComplianceFilter? compliance,
    CountryFilter? country,
    bool? isLoadingMore,
    String? errorMessage,
  }) {
    return StocksState(
      status: status ?? this.status,
      items: items ?? this.items,
      totalCount: totalCount ?? this.totalCount,
      page: page ?? this.page,
      search: search ?? this.search,
      compliance: compliance ?? this.compliance,
      country: country ?? this.country,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
        status,
        items,
        totalCount,
        page,
        search,
        compliance,
        country,
        isLoadingMore,
        errorMessage,
      ];
}
