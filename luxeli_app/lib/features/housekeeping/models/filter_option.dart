class FilterOptions {
  final String? status;
  final DateTime? date;

  FilterOptions({this.status, this.date});

  FilterOptions copyWith({String? status, DateTime? date}) {
    return FilterOptions(
      status: status ?? this.status,
      date: date ?? this.date,
    );
  }

  bool get hasFilters => status != null || date != null;
}
