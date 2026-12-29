/// A service published by a provider.
///
/// Provider and category names are denormalised so lists can be rendered
/// without extra look-ups.
class ServiceListing {
  const ServiceListing({
    required this.id,
    required this.providerId,
    required this.providerName,
    required this.categoryId,
    required this.categoryName,
    required this.categoryIconKey,
    required this.title,
    required this.description,
    required this.price,
    required this.city,
    this.isActive = true,
    this.createdAt,
  });

  final String id;
  final String providerId;
  final String providerName;
  final String categoryId;
  final String categoryName;
  final String categoryIconKey;
  final String title;
  final String description;

  /// Starting price in PKR.
  final num price;
  final String city;

  /// Inactive services are hidden from customers.
  final bool isActive;
  final DateTime? createdAt;

  ServiceListing copyWith({
    String? categoryId,
    String? categoryName,
    String? categoryIconKey,
    String? title,
    String? description,
    num? price,
    String? city,
    bool? isActive,
  }) =>
      ServiceListing(
        id: id,
        providerId: providerId,
        providerName: providerName,
        categoryId: categoryId ?? this.categoryId,
        categoryName: categoryName ?? this.categoryName,
        categoryIconKey: categoryIconKey ?? this.categoryIconKey,
        title: title ?? this.title,
        description: description ?? this.description,
        price: price ?? this.price,
        city: city ?? this.city,
        isActive: isActive ?? this.isActive,
        createdAt: createdAt,
      );
}
