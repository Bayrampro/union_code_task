part of 'stocks_bloc.dart';

abstract class StocksEvent extends Equatable {
  const StocksEvent();

  @override
  List<Object?> get props => [];
}

class StocksStarted extends StocksEvent {
  const StocksStarted();
}

class StocksRefreshed extends StocksEvent {
  const StocksRefreshed();
}

class StocksRetry extends StocksEvent {
  const StocksRetry();
}

class StocksSearchChanged extends StocksEvent {
  const StocksSearchChanged(this.query);

  final String query;

  @override
  List<Object?> get props => [query];
}

class StocksComplianceChanged extends StocksEvent {
  const StocksComplianceChanged(this.filter);

  final ComplianceFilter filter;

  @override
  List<Object?> get props => [filter];
}

class StocksCountryChanged extends StocksEvent {
  const StocksCountryChanged(this.filter);

  final CountryFilter filter;

  @override
  List<Object?> get props => [filter];
}

class StocksLoadMore extends StocksEvent {
  const StocksLoadMore();
}
