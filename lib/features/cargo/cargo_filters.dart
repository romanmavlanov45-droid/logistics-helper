class CargoFilters {
  const CargoFilters({
    this.bodyType,
    this.minWeight,
    this.maxWeight,
    this.minPrice,
    this.country,
  });

  final String? bodyType;
  final double? minWeight;
  final double? maxWeight;
  final double? minPrice;
  final String? country;

  CargoFilters copyWith({
    String? bodyType,
    double? minWeight,
    double? maxWeight,
    double? minPrice,
    String? country,
  }) =>
      CargoFilters(
        bodyType: bodyType ?? this.bodyType,
        minWeight: minWeight ?? this.minWeight,
        maxWeight: maxWeight ?? this.maxWeight,
        minPrice: minPrice ?? this.minPrice,
        country: country ?? this.country,
      );

  Map<String, dynamic> toQueryParams() {
    final params = <String, dynamic>{};
    if (bodyType != null && bodyType!.isNotEmpty) params['bodyType'] = bodyType;
    if (minWeight != null) params['minWeight'] = minWeight;
    if (maxWeight != null) params['maxWeight'] = maxWeight;
    if (minPrice != null) params['minPrice'] = minPrice;
    if (country != null && country!.isNotEmpty) params['country'] = country;
    return params;
  }
}
