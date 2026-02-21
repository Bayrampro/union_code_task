import 'package:equatable/equatable.dart';

enum ComplianceFilter { all, compliant, nonCompliant }

extension ComplianceFilterX on ComplianceFilter {
  String get label {
    switch (this) {
      case ComplianceFilter.compliant:
        return 'Compliant';
      case ComplianceFilter.nonCompliant:
        return 'Non-compliant';
      case ComplianceFilter.all:
      default:
        return 'Compliance';
    }
  }

  String? get apiValue {
    switch (this) {
      case ComplianceFilter.compliant:
        return 'true';
      case ComplianceFilter.nonCompliant:
        return 'false';
      case ComplianceFilter.all:
      default:
        return null;
    }
  }
}

class CountryFilter extends Equatable {
  const CountryFilter._({required this.label, required this.value});

  final String label;
  final String? value;

  static const all = CountryFilter._(label: 'All countries', value: null);
  static const values = [
    all,
    CountryFilter._(label: 'Kazakhstan', value: 'Kazakhstan'),
    CountryFilter._(label: 'United States', value: 'United States'),
    CountryFilter._(label: 'United Kingdom', value: 'United Kingdom'),
    CountryFilter._(label: 'Turkey', value: 'Turkey'),
  ];

  @override
  List<Object?> get props => [label, value];
}

class StockQuery extends Equatable {
  const StockQuery({
    required this.search,
    required this.compliance,
    required this.country,
    required this.page,
    required this.perPage,
  });

  final String search;
  final ComplianceFilter compliance;
  final CountryFilter country;
  final int page;
  final int perPage;

  StockQuery copyWith({
    String? search,
    ComplianceFilter? compliance,
    CountryFilter? country,
    int? page,
    int? perPage,
  }) {
    return StockQuery(
      search: search ?? this.search,
      compliance: compliance ?? this.compliance,
      country: country ?? this.country,
      page: page ?? this.page,
      perPage: perPage ?? this.perPage,
    );
  }

  Map<String, String> toQueryParameters() {
    final params = <String, String>{
      'pagination[page]': page.toString(),
      'pagination[perPage]': perPage.toString(),
    };

    final trimmedSearch = search.trim();
    if (trimmedSearch.isNotEmpty) {
      params['filters[search]'] = trimmedSearch;
    }

    final complianceValue = compliance.apiValue;
    if (complianceValue != null) {
      params['filters[compliance]'] = complianceValue;
    }

    if (country.value != null) {
      params['filters[country]'] = country.value!;
    }

    return params;
  }

  @override
  List<Object?> get props => [search, compliance, country, page, perPage];
}
