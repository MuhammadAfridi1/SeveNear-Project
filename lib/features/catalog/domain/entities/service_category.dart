/// A service category such as Electrical or Plumbing.
class ServiceCategory {
  const ServiceCategory({
    required this.id,
    required this.name,
    this.iconKey = 'general',
  });

  /// Empty for categories that have not been saved yet.
  final String id;
  final String name;

  /// Key resolved to an icon by the presentation layer (see `CategoryVisuals`).
  final String iconKey;
}
