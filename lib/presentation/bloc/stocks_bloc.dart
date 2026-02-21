import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

import '../../domain/entities/stock.dart';
import '../../domain/usecases/get_stocks.dart';
import '../../domain/value_objects/stock_query.dart';

part 'stocks_event.dart';
part 'stocks_state.dart';

class StocksBloc extends Bloc<StocksEvent, StocksState> {
  StocksBloc(this._getStocks)
      : super(
          StocksState(
            status: StocksStatus.initial,
            items: const [],
            totalCount: 0,
            page: 1,
            search: '',
            compliance: ComplianceFilter.all,
            country: CountryFilter.values[1],
            isLoadingMore: false,
            errorMessage: null,
          ),
        ) {
    on<StocksStarted>(_onStarted);
    on<StocksSearchChanged>(_onSearchChanged);
    on<StocksComplianceChanged>(_onComplianceChanged);
    on<StocksCountryChanged>(_onCountryChanged);
    on<StocksLoadMore>(_onLoadMore);
    on<StocksRefreshed>(_onRefreshed);
    on<StocksRetry>(_onRetry);
  }

  final GetStocks _getStocks;
  static const int _perPage = 20;

  Future<void> _onStarted(StocksStarted event, Emitter<StocksState> emit) async {
    await _fetchStocks(reset: true, emit: emit);
  }

  Future<void> _onRefreshed(
    StocksRefreshed event,
    Emitter<StocksState> emit,
  ) async {
    await _fetchStocks(reset: true, emit: emit);
  }

  Future<void> _onRetry(StocksRetry event, Emitter<StocksState> emit) async {
    await _fetchStocks(reset: true, emit: emit);
  }

  Future<void> _onSearchChanged(
    StocksSearchChanged event,
    Emitter<StocksState> emit,
  ) async {
    if (event.query == state.search) {
      return;
    }
    emit(state.copyWith(search: event.query));
    await _fetchStocks(reset: true, emit: emit);
  }

  Future<void> _onComplianceChanged(
    StocksComplianceChanged event,
    Emitter<StocksState> emit,
  ) async {
    if (event.filter == state.compliance) {
      return;
    }
    emit(state.copyWith(compliance: event.filter));
    await _fetchStocks(reset: true, emit: emit);
  }

  Future<void> _onCountryChanged(
    StocksCountryChanged event,
    Emitter<StocksState> emit,
  ) async {
    if (event.filter == state.country) {
      return;
    }
    emit(state.copyWith(country: event.filter));
    await _fetchStocks(reset: true, emit: emit);
  }

  Future<void> _onLoadMore(
    StocksLoadMore event,
    Emitter<StocksState> emit,
  ) async {
    if (state.isLoadingMore || !state.hasMore) {
      return;
    }

    emit(state.copyWith(isLoadingMore: true, errorMessage: null));

    try {
      final nextPage = state.page + 1;
      final page = await _getStocks(
        StockQuery(
          search: state.search,
          compliance: state.compliance,
          country: state.country,
          page: nextPage,
          perPage: _perPage,
        ),
      );

      emit(
        state.copyWith(
          status: StocksStatus.success,
          items: [...state.items, ...page.items],
          page: nextPage,
          totalCount: page.totalCount,
          isLoadingMore: false,
          errorMessage: null,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          isLoadingMore: false,
          errorMessage: 'Failed to load more stocks',
        ),
      );
    }
  }

  Future<void> _fetchStocks({
    required bool reset,
    required Emitter<StocksState> emit,
  }) async {
    emit(
      state.copyWith(
        status: StocksStatus.loading,
        page: 1,
        items: reset ? const [] : state.items,
        errorMessage: null,
        isLoadingMore: false,
      ),
    );

    try {
      final page = await _getStocks(
        StockQuery(
          search: state.search,
          compliance: state.compliance,
          country: state.country,
          page: 1,
          perPage: _perPage,
        ),
      );

      emit(
        state.copyWith(
          status: StocksStatus.success,
          items: page.items,
          totalCount: page.totalCount,
          page: 1,
          errorMessage: null,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: StocksStatus.failure,
          errorMessage: 'Failed to load stocks',
        ),
      );
    }
  }
}
